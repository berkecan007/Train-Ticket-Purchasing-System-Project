"""Unit & optional live tests for PostgresTrainRepository (train_db adapter).

Owner: Serkan Yilmaz (2024555455) - CEN317 Engineering Design Project.
Uses a lightweight fake psycopg connection/cursor so PostgreSQL SQL statements,
transaction boundaries, price_quote delegation, and SQLSTATE 23505 conflict
mapping are verified deterministically even when PostgreSQL is not installed
locally. When DATABASE_URL is set, an additional live integration test runs.
"""

from __future__ import annotations

import os
from datetime import datetime
from typing import Any, List, Optional, Tuple

import pytest

from app.postgres_repo import PostgresTrainRepository
from app.reservation_pricing import (
    AlreadyCancelledError,
    ReservationService,
    SeatConflictError,
)


class FakeUniqueViolation(Exception):
    sqlstate = "23505"


class FakeCursor:
    def __init__(self, responses: List[Any], raise_on_substring: Optional[str] = None) -> None:
        self._responses = list(responses)
        self._raise_on = raise_on_substring
        self.executed: List[Tuple[str, Any]] = []

    def __enter__(self):
        return self

    def __exit__(self, *args):
        return False

    def execute(self, sql: str, params: Any = None) -> None:
        self.executed.append((sql, params))
        if self._raise_on and self._raise_on in sql:
            raise FakeUniqueViolation("duplicate key violates ticket_segments_pkey")

    def fetchone(self):
        return self._responses.pop(0) if self._responses else None

    def fetchall(self):
        return self._responses.pop(0) if self._responses else []


class FakeTransaction:
    def __init__(self, conn: "FakeConnection") -> None:
        self.conn = conn

    def __enter__(self):
        self.conn.transactions_started += 1
        return self

    def __exit__(self, exc_type, exc, tb):
        if exc_type is not None:
            self.conn.rollbacks += 1
        else:
            self.conn.commits += 1
        return False


class FakeConnection:
    def __init__(self, cursor: FakeCursor) -> None:
        self._cursor = cursor
        self.transactions_started = 0
        self.commits = 0
        self.rollbacks = 0

    def __enter__(self):
        return self

    def __exit__(self, *args):
        return False

    def cursor(self) -> FakeCursor:
        return self._cursor

    def transaction(self) -> FakeTransaction:
        return FakeTransaction(self)


class TestPostgresTrainRepositoryMocked:
    """Verify SQL semantics, price_quote delegation, and 23505 conflict mapping."""

    def test_get_stations_and_price_quote_delegation(self):
        dep = datetime(2026, 12, 25, 8, 0, 0)
        now = datetime(2026, 12, 20, 8, 0, 0)  # 5 days before departure -> f_time = 4/3
        cur = FakeCursor(responses=[
            [(1, "Gaziantep"), (4, "Adana")],
            (4, 4, "F-101", 1, "Fast", 40.0, 2.0, 120, 1, dep),  # get_trip
            (1, "Economy", 1.0, 1.0, False),                      # get_seat_class
            (220.0, 40.0, 2.0, 1.0, 80.0, 1.5, 720.0),            # public.price_quote()
        ])
        conn = FakeConnection(cur)
        repo = PostgresTrainRepository("postgresql://fake/train_db", connect_fn=lambda _: conn)

        stations = repo.get_stations()
        assert stations == [
            {"id": 1, "station_id": 1, "name": "Gaziantep"},
            {"id": 4, "station_id": 4, "name": "Adana"},
        ]

        svc = ReservationService(repo, enable_time_factor=True, enable_demand_factor=False)
        quote = svc.quote_fare(4, 1, 1, 4, now=now)
        assert quote.db_price_tl == 720.00
        assert quote.final_price_tl == 960.00  # 720 * 4/3 exact
        assert any("public.price_quote" in sql for sql, _ in cur.executed)

    def test_insert_ticket_atomic_commits_all_segments(self):
        dep = datetime(2026, 12, 25, 8, 0, 0)
        created = datetime(2026, 12, 23, 10, 0, 0)
        cur = FakeCursor(responses=[
            (4, 4, "F-101", 1, "Fast", 40.0, 2.0, 120, 1, dep),  # get_trip
            (401,),                                               # get_seat_id
            (101, created),                                       # INSERT tickets RETURNING
        ])
        conn = FakeConnection(cur)
        repo = PostgresTrainRepository("postgresql://fake/train_db", connect_fn=lambda _: conn)

        ticket = repo.insert_ticket_atomic(
            trip_id=4, wagon_no=2, seat_label="1A", seat_class_id=1,
            from_stop=1, to_stop=4, passenger_name="Serkan Yilmaz",
            price_tl=480.0, created_at=created,
        )
        assert ticket.ticket_id == 101
        assert ticket.reference == "RAIL-000101"
        assert conn.commits == 1
        assert conn.rollbacks == 0
        seg_inserts = [p for sql, p in cur.executed if "INSERT INTO public.ticket_segments" in sql]
        assert seg_inserts == [(4, 401, 1, 101), (4, 401, 2, 101), (4, 401, 3, 101)]

    def test_unique_violation_23505_maps_to_seat_conflict_and_rolls_back(self):
        dep = datetime(2026, 12, 25, 8, 0, 0)
        created = datetime(2026, 12, 23, 10, 0, 0)
        cur = FakeCursor(
            responses=[
                (4, 4, "F-101", 1, "Fast", 40.0, 2.0, 120, 1, dep),  # get_trip
                (401,),                                               # get_seat_id
                (102, created),                                       # INSERT tickets RETURNING
            ],
            raise_on_substring="INSERT INTO public.ticket_segments",
        )
        conn = FakeConnection(cur)
        repo = PostgresTrainRepository("postgresql://fake/train_db", connect_fn=lambda _: conn)

        with pytest.raises(SeatConflictError):
            repo.insert_ticket_atomic(
                trip_id=4, wagon_no=2, seat_label="1A", seat_class_id=1,
                from_stop=2, to_stop=5, passenger_name="Conflict User",
                price_tl=480.0, created_at=created,
            )
        assert conn.rollbacks == 1
        assert conn.commits == 0

    def test_cancel_ticket_deletes_segments_and_blocks_double_cancel(self):
        created = datetime(2026, 12, 23, 10, 0, 0)
        cur = FakeCursor(responses=[
            ("booked",),  # SELECT status FOR UPDATE
            (101, 4, 2, 1, "A", 1, 1, 4, "Serkan Yilmaz", 480.0, "cancelled", created),  # get_ticket
        ])
        conn = FakeConnection(cur)
        repo = PostgresTrainRepository("postgresql://fake/train_db", connect_fn=lambda _: conn)

        cancelled = repo.cancel_ticket_atomic(101)
        assert cancelled.status == "cancelled"
        assert conn.commits == 1
        assert any("DELETE FROM public.ticket_segments" in sql for sql, _ in cur.executed)

        # Double cancel raises AlreadyCancelledError
        cur2 = FakeCursor(responses=[("cancelled",)])
        conn2 = FakeConnection(cur2)
        repo2 = PostgresTrainRepository("postgresql://fake/train_db", connect_fn=lambda _: conn2)
        with pytest.raises(AlreadyCancelledError):
            repo2.cancel_ticket_atomic(101)


@pytest.mark.skipif(
    not os.environ.get("DATABASE_URL"),
    reason="Set DATABASE_URL to run live PostgreSQL 18 train_db integration tests.",
)
def test_live_postgresql_stations_smoke():
    repo = PostgresTrainRepository(os.environ["DATABASE_URL"])
    stations = repo.get_stations()
    assert len(stations) == 12
    assert stations[0]["name"] == "Gaziantep"
    assert stations[-1]["name"] == "Muğla"
