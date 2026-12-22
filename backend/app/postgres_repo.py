"""Live PostgreSQL 18 repository adapter for train_db.

Owner: Serkan Yilmaz (2024555455) - CEN317 Engineering Design Project.

Connects ReservationService directly to Berke Can Kaya's train_db schema:
- Invokes public.price_quote(trip_id, seat_class_id, from_stop, to_stop) as the
  Layer 1 Single Source of Truth for distance, class, and occupancy multipliers.
- Persists tickets and discrete ticket_segments rows inside a single ACID
  transaction, mapping PostgreSQL UniqueViolation (SQLSTATE 23505 on
  ticket_segments_pkey) directly to SeatConflictError (HTTP 409 SEAT_TAKEN).
- Cancels bookings atomically by updating tickets.status and deleting the
  associated ticket_segments rows so the physical seat is immediately freed.
"""

from __future__ import annotations

from datetime import datetime
from typing import Callable, Dict, List, Optional, Tuple

from .reservation_pricing import (
    AlreadyCancelledError,
    NotFoundError,
    SeatClass,
    SeatConflictError,
    Ticket,
    TrainType,
    Trip,
    ValidationError,
    Wagon,
    interval_segments,
    validate_stop_interval,
)


def _is_unique_violation(exc: Exception) -> bool:
    """Detect PostgreSQL SQLSTATE 23505 across psycopg v3 and mock exceptions."""
    sqlstate = getattr(exc, "sqlstate", None) or getattr(exc, "pgcode", None)
    return sqlstate == "23505" or exc.__class__.__name__ == "UniqueViolation"


def _default_connect(dsn: str):
    try:
        import psycopg  # type: ignore
    except ImportError as exc:
        raise RuntimeError(
            "psycopg is required for PostgreSQL mode. Install with: pip install 'psycopg[binary]'"
        ) from exc
    return psycopg.connect(dsn)


class PostgresTrainRepository:
    """PostgreSQL 18 implementation of ReservationRepository against train_db."""

    storage_name: str = "postgresql"

    def __init__(
        self,
        dsn: str,
        *,
        connect_fn: Optional[Callable[[str], object]] = None,
    ) -> None:
        if not dsn or not dsn.strip():
            raise ValidationError("DATABASE_URL must be a non-empty PostgreSQL DSN.")
        self._dsn = dsn.strip()
        self._connect = connect_fn or _default_connect

    def _open(self):
        return self._connect(self._dsn)

    def get_stations(self) -> List[Dict[str, object]]:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT station_id, name FROM public.stations ORDER BY station_id"
                )
                return [
                    {"id": int(sid), "station_id": int(sid), "name": str(name)}
                    for sid, name in cur.fetchall()
                ]

    def get_trip(self, trip_id: int) -> Trip:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT t.trip_id, t.train_id, tr.code,
                           tt.train_type_id, tt.name, tt.base_fare,
                           tt.price_per_km, tt.avg_speed_kmh,
                           t.route_id, t.departure_time
                    FROM public.trips t
                    JOIN public.trains tr ON tr.train_id = t.train_id
                    JOIN public.train_types tt ON tt.train_type_id = tr.train_type_id
                    WHERE t.trip_id = %s
                    """,
                    (trip_id,),
                )
                row = cur.fetchone()
        if row is None:
            raise NotFoundError(f"Trip not found: {trip_id}")
        return Trip(
            trip_id=int(row[0]),
            train_id=int(row[1]),
            train_code=str(row[2]),
            train_type=TrainType(
                train_type_id=int(row[3]),
                name=str(row[4]),
                base_fare=float(row[5]),
                price_per_km=float(row[6]),
                avg_speed_kmh=int(row[7]),
            ),
            route_id=int(row[8]),
            departure_time=row[9],
        )

    def list_trips(self, route_id: int, travel_date: str) -> List[Trip]:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT t.trip_id, t.train_id, tr.code,
                           tt.train_type_id, tt.name, tt.base_fare,
                           tt.price_per_km, tt.avg_speed_kmh,
                           t.route_id, t.departure_time
                    FROM public.trips t
                    JOIN public.trains tr ON tr.train_id = t.train_id
                    JOIN public.train_types tt ON tt.train_type_id = tr.train_type_id
                    WHERE t.route_id = %s
                      AND t.departure_time::date = %s::date
                    ORDER BY t.departure_time, t.trip_id
                    """,
                    (route_id, travel_date),
                )
                rows = cur.fetchall()
        return [
            Trip(
                trip_id=int(r[0]),
                train_id=int(r[1]),
                train_code=str(r[2]),
                train_type=TrainType(
                    train_type_id=int(r[3]),
                    name=str(r[4]),
                    base_fare=float(r[5]),
                    price_per_km=float(r[6]),
                    avg_speed_kmh=int(r[7]),
                ),
                route_id=int(r[8]),
                departure_time=r[9],
            )
            for r in rows
        ]

    def get_seat_class(self, seat_class_id: int) -> SeatClass:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT seat_class_id, name, price_multiplier,
                           seat_area_factor, has_minibar
                    FROM public.seat_classes
                    WHERE seat_class_id = %s
                    """,
                    (seat_class_id,),
                )
                row = cur.fetchone()
        if row is None:
            raise NotFoundError(f"Seat class not found: {seat_class_id}")
        return SeatClass(
            seat_class_id=int(row[0]),
            name=str(row[1]),
            price_multiplier=float(row[2]),
            seat_area_factor=float(row[3]),
            has_minibar=bool(row[4]),
        )

    def get_wagon(self, train_id: int, wagon_no: int) -> Wagon:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT w.wagon_id, w.train_id, w.wagon_no, w.seat_class_id,
                           COALESCE(max(s.row_no), 0) AS max_row,
                           array_agg(DISTINCT trim(s.col_letter) ORDER BY trim(s.col_letter))
                    FROM public.wagons w
                    LEFT JOIN public.seats s ON s.wagon_id = w.wagon_id
                    WHERE w.train_id = %s AND w.wagon_no = %s
                    GROUP BY w.wagon_id, w.train_id, w.wagon_no, w.seat_class_id
                    """,
                    (train_id, wagon_no),
                )
                row = cur.fetchone()
        if row is None:
            raise NotFoundError(f"Wagon {wagon_no} not found on train {train_id}.")
        cols = tuple(c for c in (row[5] or ()) if c)
        return Wagon(
            wagon_id=int(row[0]),
            train_id=int(row[1]),
            wagon_no=int(row[2]),
            seat_class_id=int(row[3]),
            rows=int(row[4]),
            cols=cols,
        )

    def list_wagons_for_train(self, train_id: int) -> List[Wagon]:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT w.wagon_id, w.train_id, w.wagon_no, w.seat_class_id,
                           COALESCE(max(s.row_no), 0) AS max_row,
                           array_agg(DISTINCT trim(s.col_letter) ORDER BY trim(s.col_letter))
                    FROM public.wagons w
                    LEFT JOIN public.seats s ON s.wagon_id = w.wagon_id
                    WHERE w.train_id = %s
                    GROUP BY w.wagon_id, w.train_id, w.wagon_no, w.seat_class_id
                    ORDER BY w.wagon_no
                    """,
                    (train_id,),
                )
                rows = cur.fetchall()
        return [
            Wagon(
                wagon_id=int(r[0]),
                train_id=int(r[1]),
                wagon_no=int(r[2]),
                seat_class_id=int(r[3]),
                rows=int(r[4]),
                cols=tuple(c for c in (r[5] or ()) if c),
            )
            for r in rows
        ]

    def get_seat_id(self, train_id: int, wagon_no: int, seat_label: str) -> int:
        row_no = int(seat_label[:-1])
        col_letter = seat_label[-1].upper()
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT s.seat_id
                    FROM public.seats s
                    JOIN public.wagons w ON w.wagon_id = s.wagon_id
                    WHERE w.train_id = %s AND w.wagon_no = %s
                      AND s.row_no = %s AND trim(s.col_letter) = %s
                    """,
                    (train_id, wagon_no, row_no, col_letter),
                )
                row = cur.fetchone()
        if row is None:
            raise NotFoundError(
                f"Seat {seat_label} not found in wagon {wagon_no} of train {train_id}."
            )
        return int(row[0])

    def resolve_seat_by_id(self, seat_id: int) -> Tuple[int, int, str]:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT w.train_id, w.wagon_no, s.row_no, trim(s.col_letter)
                    FROM public.seats s
                    JOIN public.wagons w ON w.wagon_id = s.wagon_id
                    WHERE s.seat_id = %s
                    """,
                    (seat_id,),
                )
                row = cur.fetchone()
        if row is None:
            raise NotFoundError(f"Seat not found: {seat_id}")
        return int(row[0]), int(row[1]), f"{int(row[2])}{str(row[3]).strip()}"

    def get_db_price_quote(
        self, trip_id: int, seat_class_id: int, from_stop: int, to_stop: int
    ) -> Dict[str, float]:
        """Invoke PostgreSQL public.price_quote() directly as Layer 1 source of truth."""
        validate_stop_interval(from_stop, to_stop)
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT distance_km, base_fare_tl, per_km_tl, class_mult,
                           occupancy_pct, occupancy_mult, price_tl
                    FROM public.price_quote(%s, %s, %s, %s)
                    """,
                    (trip_id, seat_class_id, from_stop, to_stop),
                )
                row = cur.fetchone()
        if row is None:
            raise ValidationError("PostgreSQL price_quote returned no row.")
        return {
            "distance_km": float(row[0]),
            "base_fare_tl": float(row[1]),
            "per_km_tl": float(row[2]),
            "class_mult": float(row[3]),
            "occupancy_pct": float(row[4]),
            "occupancy_mult": float(row[5]),
            "price_tl": float(row[6]),
        }

    def class_occupancy_pct(
        self, trip_id: int, seat_class_id: int, from_stop: int, to_stop: int
    ) -> float:
        validate_stop_interval(from_stop, to_stop)
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    "SELECT public.class_occupancy_pct(%s, %s, %s, %s)",
                    (trip_id, seat_class_id, from_stop, to_stop),
                )
                row = cur.fetchone()
        if row is None or row[0] is None:
            raise ValidationError(
                f"No seats of class {seat_class_id} exist on trip {trip_id}."
            )
        return float(row[0])

    def count_available_seats_for_class(
        self, trip_id: int, seat_class_id: int, from_stop: int, to_stop: int
    ) -> int:
        validate_stop_interval(from_stop, to_stop)
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT count(*)
                    FROM public.trips t
                    JOIN public.wagons w ON w.train_id = t.train_id
                    JOIN public.seats s ON s.wagon_id = w.wagon_id
                    WHERE t.trip_id = %s
                      AND w.seat_class_id = %s
                      AND NOT EXISTS (
                          SELECT 1
                          FROM public.ticket_segments ts
                          WHERE ts.trip_id = t.trip_id
                            AND ts.seat_id = s.seat_id
                            AND ts.segment_no BETWEEN %s AND %s
                      )
                    """,
                    (trip_id, seat_class_id, from_stop, to_stop - 1),
                )
                row = cur.fetchone()
        return int(row[0]) if row else 0

    def get_occupied_seats(
        self, trip_id: int, wagon_no: int, from_stop: int, to_stop: int
    ) -> List[str]:
        validate_stop_interval(from_stop, to_stop)
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT DISTINCT s.row_no, trim(s.col_letter)
                    FROM public.ticket_segments ts
                    JOIN public.seats s ON s.seat_id = ts.seat_id
                    JOIN public.wagons w ON w.wagon_id = s.wagon_id
                    WHERE ts.trip_id = %s
                      AND w.wagon_no = %s
                      AND ts.segment_no BETWEEN %s AND %s
                    ORDER BY s.row_no, trim(s.col_letter)
                    """,
                    (trip_id, wagon_no, from_stop, to_stop - 1),
                )
                return [f"{int(r)}{str(c).strip()}" for r, c in cur.fetchall()]

    def get_ticket(self, ticket_id: int) -> Ticket:
        with self._open() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT tk.ticket_id, tk.trip_id, w.wagon_no,
                           s.row_no, trim(s.col_letter), w.seat_class_id,
                           tk.from_stop_order, tk.to_stop_order,
                           tk.passenger_name, tk.price, tk.status, tk.created_at
                    FROM public.tickets tk
                    JOIN public.seats s ON s.seat_id = tk.seat_id
                    JOIN public.wagons w ON w.wagon_id = s.wagon_id
                    WHERE tk.ticket_id = %s
                    """,
                    (ticket_id,),
                )
                row = cur.fetchone()
        if row is None:
            raise NotFoundError(f"Booking not found: {ticket_id}")
        tid = int(row[0])
        return Ticket(
            ticket_id=tid,
            reference=f"RAIL-{tid:06d}",
            trip_id=int(row[1]),
            wagon_no=int(row[2]),
            seat_label=f"{int(row[3])}{str(row[4]).strip()}",
            seat_class_id=int(row[5]),
            from_stop_order=int(row[6]),
            to_stop_order=int(row[7]),
            passenger_name=str(row[8]),
            price_tl=float(row[9]),
            status=str(row[10]),
            created_at=row[11],
        )

    def insert_ticket_atomic(
        self,
        trip_id: int,
        wagon_no: int,
        seat_label: str,
        seat_class_id: int,
        from_stop: int,
        to_stop: int,
        passenger_name: str,
        price_tl: float,
        created_at: datetime,
    ) -> Ticket:
        """Atomically insert tickets + ticket_segments; map PK 23505 to SeatConflictError."""
        trip = self.get_trip(trip_id)
        seat_id = self.get_seat_id(trip.train_id, wagon_no, seat_label)
        segs = interval_segments(from_stop, to_stop)

        try:
            with self._open() as conn:
                with conn.transaction():
                    with conn.cursor() as cur:
                        cur.execute(
                            """
                            INSERT INTO public.tickets
                                (trip_id, seat_id, from_stop_order, to_stop_order,
                                 passenger_name, price, status)
                            VALUES (%s, %s, %s, %s, %s, %s, 'booked')
                            RETURNING ticket_id, created_at
                            """,
                            (
                                trip_id,
                                seat_id,
                                from_stop,
                                to_stop,
                                passenger_name.strip(),
                                price_tl,
                            ),
                        )
                        ticket_id, db_created_at = cur.fetchone()
                        for seg_no in segs:
                            cur.execute(
                                """
                                INSERT INTO public.ticket_segments
                                    (trip_id, seat_id, segment_no, ticket_id)
                                VALUES (%s, %s, %s, %s)
                                """,
                                (trip_id, seat_id, seg_no, ticket_id),
                            )
        except Exception as exc:
            if _is_unique_violation(exc):
                raise SeatConflictError(
                    f"Seat {seat_label} in wagon {wagon_no} overlaps an existing booking "
                    f"on trip {trip_id}."
                ) from exc
            raise

        tid = int(ticket_id)
        return Ticket(
            ticket_id=tid,
            reference=f"RAIL-{tid:06d}",
            trip_id=trip_id,
            wagon_no=wagon_no,
            seat_label=seat_label,
            seat_class_id=seat_class_id,
            from_stop_order=from_stop,
            to_stop_order=to_stop,
            passenger_name=passenger_name.strip(),
            price_tl=price_tl,
            status="booked",
            created_at=db_created_at or created_at,
        )

    def cancel_ticket_atomic(self, ticket_id: int) -> Ticket:
        """Atomically cancel ticket and delete ticket_segments rows to free the seat."""
        with self._open() as conn:
            with conn.transaction():
                with conn.cursor() as cur:
                    cur.execute(
                        "SELECT status FROM public.tickets WHERE ticket_id = %s FOR UPDATE",
                        (ticket_id,),
                    )
                    row = cur.fetchone()
                    if row is None:
                        raise NotFoundError(f"Booking not found: {ticket_id}")
                    if str(row[0]) == "cancelled":
                        raise AlreadyCancelledError(
                            f"Booking {ticket_id} is already cancelled."
                        )
                    cur.execute(
                        "UPDATE public.tickets SET status = 'cancelled' WHERE ticket_id = %s",
                        (ticket_id,),
                    )
                    cur.execute(
                        "DELETE FROM public.ticket_segments WHERE ticket_id = %s",
                        (ticket_id,),
                    )
        return self.get_ticket(ticket_id)
