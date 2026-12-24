"""PostgreSQL implementation of the repository interface used by api.py."""

from __future__ import annotations

from datetime import date, datetime, timedelta
import secrets
from psycopg import errors
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

from .reservation_pricing import (
    AlreadyCancelledError, DemandHistory, NotFoundError, SeatClass, SeatConflictError,
    Ticket, TrainType, Trip, ValidationError, Wagon, interval_segments,
)

_TRIP_SQL = """
SELECT t.trip_id, t.train_id, t.route_id, t.departure_time, tr.code,
       tt.train_type_id, tt.name, tt.base_fare, tt.price_per_km, tt.avg_speed_kmh
FROM trips t
JOIN trains tr USING (train_id)
JOIN train_types tt USING (train_type_id)
"""

_TICKET_SQL = """
SELECT k.*, w.wagon_no, w.seat_class_id, s.row_no || s.col_letter::text AS seat_label
FROM tickets k
JOIN seats s USING (seat_id)
JOIN wagons w USING (wagon_id)
WHERE k.ticket_id = %s
"""


def _to_trip(r: dict) -> Trip:
    train_type = TrainType(r["train_type_id"], r["name"], float(r["base_fare"]),
                           float(r["price_per_km"]), r["avg_speed_kmh"])
    return Trip(r["trip_id"], r["train_id"], r["code"], train_type,
                r["route_id"], r["departure_time"])


def _to_ticket(r: dict) -> Ticket:
    return Ticket(
        ticket_id=r["ticket_id"], reference=f"RAIL-{r['ticket_id']:06d}",
        trip_id=r["trip_id"], wagon_no=r["wagon_no"], seat_label=r["seat_label"],
        seat_class_id=r["seat_class_id"], from_stop_order=r["from_stop_order"],
        to_stop_order=r["to_stop_order"], passenger_name=r["passenger_name"],
        price_tl=float(r["price"]), status=r["status"], created_at=r["created_at"],
        booking_token=r.get("booking_token"),
    )


class PostgresTrainRepository:
    def __init__(self, pool: ConnectionPool) -> None:
        self.pool = pool

    def _all(self, sql: str, params: tuple = ()) -> list[dict]:
        with self.pool.connection() as conn, conn.cursor(row_factory=dict_row) as cur:
            return cur.execute(sql, params).fetchall()

    def _one(self, sql: str, params: tuple, missing: str) -> dict:
        rows = self._all(sql, params)
        if not rows:
            raise NotFoundError(missing)
        return rows[0]

    # --- reference data ---
    def get_stations(self) -> list[dict]:
        return self._all("SELECT station_id AS id, station_id, name "
                         "FROM stations ORDER BY station_id")

    def get_trip(self, trip_id: int) -> Trip:
        return _to_trip(self._one(_TRIP_SQL + "WHERE t.trip_id = %s", (trip_id,),
                                  f"Trip not found: {trip_id}"))

    def list_trips(self, route_id: int, travel_date: str) -> list[Trip]:
        day = date.fromisoformat(travel_date)
        rows = self._all(
            _TRIP_SQL + "WHERE t.route_id = %s AND t.departure_time >= %s "
            "AND t.departure_time < %s ORDER BY t.departure_time, t.trip_id",
            (route_id, day, day + timedelta(days=1)))  # sargable: index kullanılır
        return [_to_trip(r) for r in rows]

    def get_seat_class(self, seat_class_id: int) -> SeatClass:
        r = self._one("SELECT * FROM seat_classes WHERE seat_class_id = %s",
                      (seat_class_id,), f"Seat class not found: {seat_class_id}")
        return SeatClass(r["seat_class_id"], r["name"], float(r["price_multiplier"]),
                         float(r["seat_area_factor"]), r["has_minibar"])

    # --- wagons and seats ---
    def _wagons(self, train_id: int, wagon_no: int | None = None) -> list[Wagon]:
        rows = self._all(
            """SELECT w.wagon_id, w.train_id, w.wagon_no, w.seat_class_id,
                      max(s.row_no) AS rows,
                      array_agg(DISTINCT s.col_letter::text ORDER BY s.col_letter::text) AS cols
               FROM wagons w JOIN seats s USING (wagon_id)
               WHERE w.train_id = %s AND (%s::int IS NULL OR w.wagon_no = %s::int)
               GROUP BY w.wagon_id ORDER BY w.wagon_no""",
            (train_id, wagon_no, wagon_no))
        return [Wagon(**{**r, "cols": tuple(r["cols"])}) for r in rows]

    def list_wagons_for_train(self, train_id: int) -> list[Wagon]:
        return self._wagons(train_id)

    def get_wagon(self, train_id: int, wagon_no: int) -> Wagon:
        wagons = self._wagons(train_id, wagon_no)
        if not wagons:
            raise NotFoundError(f"Wagon {wagon_no} not found on train {train_id}.")
        return wagons[0]

    def get_seat_id(self, train_id: int, wagon_no: int, seat_label: str) -> int:
        return self._one(
            """SELECT s.seat_id FROM seats s JOIN wagons w USING (wagon_id)
               WHERE w.train_id = %s AND w.wagon_no = %s
                 AND s.row_no || s.col_letter::text = %s""",
            (train_id, wagon_no, seat_label),
            f"Seat {seat_label} not found in wagon {wagon_no} of train {train_id}.")["seat_id"]

    def resolve_seat_by_id(self, seat_id: int) -> tuple[int, int, str]:
        r = self._one(
            """SELECT w.train_id, w.wagon_no, s.row_no || s.col_letter::text AS label
               FROM seats s JOIN wagons w USING (wagon_id) WHERE s.seat_id = %s""",
            (seat_id,), f"Seat not found: {seat_id}")
        return r["train_id"], r["wagon_no"], r["label"]

    # --- occupancy ---
    def class_occupancy_pct(self, trip_id: int, seat_class_id: int,
                            from_stop: int, to_stop: int) -> float:
        pct = self._all("SELECT class_occupancy_pct(%s, %s, %s, %s) AS pct",
                        (trip_id, seat_class_id, from_stop, to_stop))[0]["pct"]
        if pct is None:
            raise ValidationError(f"No seats of class {seat_class_id} on trip {trip_id}.")
        return float(pct)

    def count_available_seats_for_class(self, trip_id: int, seat_class_id: int,
                                        from_stop: int, to_stop: int) -> int:
        return self._all(
            """SELECT count(*) AS n
               FROM trips t
               JOIN wagons w ON w.train_id = t.train_id AND w.seat_class_id = %s
               JOIN seats s ON s.wagon_id = w.wagon_id
               WHERE t.trip_id = %s AND NOT EXISTS (
                   SELECT 1 FROM ticket_segments ts
                   WHERE ts.trip_id = t.trip_id AND ts.seat_id = s.seat_id
                     AND ts.segment_no >= %s AND ts.segment_no < %s)""",
            (seat_class_id, trip_id, from_stop, to_stop))[0]["n"]

    def get_occupied_seats(self, trip_id: int, wagon_no: int,
                           from_stop: int, to_stop: int) -> list[str]:
        rows = self._all(
            """SELECT DISTINCT s.row_no, s.col_letter::text AS col
               FROM ticket_segments ts
               JOIN seats s USING (seat_id)
               JOIN wagons w USING (wagon_id)
               WHERE ts.trip_id = %s AND w.wagon_no = %s
                 AND ts.segment_no >= %s AND ts.segment_no < %s
               ORDER BY s.row_no, col""",
            (trip_id, wagon_no, from_stop, to_stop))
        return [f"{r['row_no']}{r['col']}" for r in rows]

    # --- ticket lifecycle ---
    def get_ticket(self, ticket_id: int) -> Ticket:
        return _to_ticket(self._one(_TICKET_SQL, (ticket_id,),
                                    f"Booking not found: {ticket_id}"))

    def insert_ticket_atomic(self, trip_id: int, wagon_no: int, seat_label: str,
                             seat_class_id: int, from_stop: int, to_stop: int,
                             passenger_name: str, price_tl: float,
                             created_at: datetime) -> Ticket:
        train_id = self.get_trip(trip_id).train_id
        seat_id = self.get_seat_id(train_id, wagon_no, seat_label)
        segments = list(interval_segments(from_stop, to_stop))
        token = secrets.token_urlsafe(24)
        try:
            # pool.connection(): hata yoksa COMMIT, exception varsa ROLLBACK
            with self.pool.connection() as conn:
                ticket_id = conn.execute(
                    """INSERT INTO tickets (trip_id, seat_id, from_stop_order,
                           to_stop_order, passenger_name, price, created_at, booking_token)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s) RETURNING ticket_id""",
                    (trip_id, seat_id, from_stop, to_stop,
                     passenger_name.strip(), price_tl, created_at, token)).fetchone()[0]
                # Çakışmayı PK (trip_id, seat_id, segment_no) engeller
                conn.execute(
                    """INSERT INTO ticket_segments (trip_id, seat_id, segment_no, ticket_id)
                       SELECT %s, %s, seg, %s FROM unnest(%s::int[]) AS seg""",
                    (trip_id, seat_id, ticket_id, segments))
        except errors.UniqueViolation as exc:
            raise SeatConflictError(
                f"Seat {seat_label} in wagon {wagon_no} is already occupied "
                f"on this segment of trip {trip_id}.") from exc
        return self.get_ticket(ticket_id)

    def cancel_ticket_atomic(self, ticket_id: int) -> Ticket:
        with self.pool.connection() as conn:
            updated = conn.execute(
                "UPDATE tickets SET status = 'cancelled' "
                "WHERE ticket_id = %s AND status = 'booked'", (ticket_id,)).rowcount
            if updated:
                conn.execute("DELETE FROM ticket_segments WHERE ticket_id = %s", (ticket_id,))
        ticket = self.get_ticket(ticket_id)  # yoksa 404
        if not updated:
            raise AlreadyCancelledError(f"Booking {ticket_id} is already cancelled.")
        return ticket

    def insert_ticket_locked(
        self,
        trip_id: int,
        wagon_no: int,
        seat_label: str,
        seat_class_id: int,
        from_stop: int,
        to_stop: int,
        passenger_name: str,
        price_fn,
        created_at: datetime,
    ) -> Ticket:
        """Sefer bazlı pg_advisory_xact_lock altında fiyat hesaplayıp ekler."""
        train_id = self.get_trip(trip_id).train_id
        seat_id = self.get_seat_id(train_id, wagon_no, seat_label)
        segments = list(interval_segments(from_stop, to_stop))
        token = secrets.token_urlsafe(24)
        try:
            with self.pool.connection() as conn:
                # Aynı seferdeki eşzamanlı alımları transaction boyunca sıraya sok
                conn.execute("SELECT pg_advisory_xact_lock(%s)", (trip_id,))
                # Güncel doluluğu aynı transaction/kilit altında oku
                pct = conn.execute(
                    "SELECT class_occupancy_pct(%s, %s, %s, %s)",
                    (trip_id, seat_class_id, from_stop, to_stop),
                ).fetchone()[0]
                if pct is None:
                    raise ValidationError(
                        f"No seats of class {seat_class_id} on trip {trip_id}."
                    )
                price_tl = price_fn(float(pct))

                ticket_id = conn.execute(
                    """INSERT INTO tickets (trip_id, seat_id, from_stop_order,
                           to_stop_order, passenger_name, price, created_at, booking_token)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s) RETURNING ticket_id""",
                    (trip_id, seat_id, from_stop, to_stop,
                     passenger_name.strip(), price_tl, created_at, token),
                ).fetchone()[0]
                conn.execute(
                    """INSERT INTO ticket_segments (trip_id, seat_id, segment_no, ticket_id)
                       SELECT %s, %s, seg, %s FROM unnest(%s::int[]) AS seg""",
                    (trip_id, seat_id, ticket_id, segments),
                )
        except errors.UniqueViolation as exc:
            raise SeatConflictError(
                f"Seat {seat_label} in wagon {wagon_no} is already occupied "
                f"on this segment of trip {trip_id}."
            ) from exc
        return self.get_ticket(ticket_id)
        
    def get_demand_history(self, trip_id: int) -> DemandHistory:
        """Son 24 saatteki aktif bilet sayısı ve sefer başı medyan talebi döndürür."""
        row = self._all(
            """SELECT
                   count(*) FILTER (
                       WHERE k.trip_id = %s
                         AND k.status = 'booked'
                         AND k.created_at >= now() - interval '24 hours'
                   ) AS recent_bookings,
                   COALESCE(
                       (SELECT percentile_cont(0.5) WITHIN GROUP (ORDER BY cnt)
                        FROM (
                            SELECT count(*) AS cnt
                            FROM tickets
                            WHERE status = 'booked'
                            GROUP BY trip_id
                        ) sub),
                       1
                   ) AS baseline_median
               FROM tickets k""",
            (trip_id,),
        )[0]
        return DemandHistory(
            recent_bookings=int(row["recent_bookings"]),
            baseline_median=max(1, int(round(float(row["baseline_median"])))),
        )