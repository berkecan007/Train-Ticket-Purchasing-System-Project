"""Reservation business logic, segment conflict control, and dynamic pricing.

Owner: Serkan Yilmaz (2024555455) - CEN317 Engineering Design Project.

Architectural alignment with PostgreSQL 18 (train_db):
- Network: 12 sequential stations along the 1,175 km Gaziantep-Mugla corridor
  with two directional routes (Route 1: Gaziantep -> Mugla; Route 2: Mugla -> Gaziantep).
- Segments: 1-based stop_order; a journey occupies the half-open interval
  [from_stop, to_stop), expanding into discrete segment indices
  from_stop .. to_stop - 1 stored in ticket_segments.
- Pricing Split (Single Source of Truth):
  * Layer 1 (PostgreSQL price_quote parity):
      F_distance = base_fare + distance_km * price_per_km
      occ_pct    = round(max_k(taken_k * 100.0 / class_capacity), 2)
      F_db       = round(F_distance * class_mult * occupancy_mult, 2)
  * Layer 2 (Backend dynamic pricing extensions):
      f_time     = 1 + BETA * max(0, 1 - days_to_departure / HORIZON_DAYS)
      f_dem      = 1 + GAMMA * min(1, N_recent / max(1, N_baseline))
      F_floor    = F_distance * class_mult
      F_cap      = FARE_CAP * F_floor
      F_final    = clamp(round(F_db * f_time * f_dem, 2), F_floor, F_cap)
"""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime, timedelta
from threading import Lock
import secrets
from typing import Dict, Iterable, List, Optional, Protocol, Sequence, Set, Tuple


# ---------------------------------------------------------------------------
# Pricing constants (backend dynamic pricing layer)
# ---------------------------------------------------------------------------

BETA_TIME: float = 0.40       # Proximity-to-departure sensitivity added to 1.0
HORIZON_DAYS: int = 30        # Horizon beyond which f_time stays at 1.0
GAMMA_DEMAND: float = 0.30    # Historical demand surge sensitivity added to 1.0
FARE_CAP_MULTIPLIER: float = 2.50  # Maximum multiple of class-adjusted distance fare


# ---------------------------------------------------------------------------
# Reference seed topology (mirrors database/seeds/001_seed_data.sql)
# ---------------------------------------------------------------------------

STATIONS: Tuple[Tuple[int, str, str, str], ...] = (
    (1, "Gaziantep", "Gaziantep", "province"),
    (2, "İslahiye", "Gaziantep", "district"),
    (3, "Osmaniye", "Osmaniye", "province"),
    (4, "Adana", "Adana", "province"),
    (5, "Tarsus", "Mersin", "district"),
    (6, "Mersin", "Mersin", "province"),
    (7, "Tece", "Mersin", "district"),
    (8, "Alanya", "Antalya", "district"),
    (9, "Antalya", "Antalya", "province"),
    (10, "Döşemealtı", "Antalya", "district"),
    (11, "Kaş", "Antalya", "district"),
    (12, "Muğla", "Muğla", "province"),
)

# Cumulative km from Gaziantep along Route 1 (matches route_stops.km_from_start)
STATION_KM_FORWARD: Tuple[float, ...] = (
    0.0, 60.0, 130.0, 220.0, 260.0, 285.0,
    305.0, 630.0, 755.0, 775.0, 960.0, 1175.0,
)

# Matches occupancy_tiers table: (min_pct_inclusive, max_pct_exclusive, multiplier)
OCCUPANCY_TIERS: Tuple[Tuple[int, int, float], ...] = (
    (0, 50, 1.00),
    (50, 75, 1.20),
    (75, 90, 1.50),
    (90, 101, 1.80),
)


# ---------------------------------------------------------------------------
# Domain exceptions (mapped cleanly to HTTP error codes in api.py)
# ---------------------------------------------------------------------------

class ReservationError(Exception):
    """Base error for reservation and pricing operations."""

    code: str = "RESERVATION_ERROR"
    http_status: int = 400


class ValidationError(ReservationError):
    code = "VALIDATION_ERROR"
    http_status = 400


class NotFoundError(ReservationError):
    code = "NOT_FOUND"
    http_status = 404


class SeatConflictError(ReservationError):
    code = "SEAT_TAKEN"
    http_status = 409


class PriceChangedError(ReservationError):
    code = "PRICE_CHANGED"
    http_status = 409

    def __init__(self, message: str, current_price_tl: float) -> None:
        super().__init__(message)
        self.current_price_tl = current_price_tl


class AlreadyCancelledError(ReservationError):
    code = "ALREADY_CANCELLED"
    http_status = 409


class TripDepartedError(ReservationError):
    code = "TRIP_DEPARTED"
    http_status = 422


# ---------------------------------------------------------------------------
# Domain models
# ---------------------------------------------------------------------------

@dataclass(frozen=True)
class TrainType:
    train_type_id: int
    name: str
    base_fare: float
    price_per_km: float
    avg_speed_kmh: int


@dataclass(frozen=True)
class SeatClass:
    seat_class_id: int
    name: str
    price_multiplier: float
    seat_area_factor: float
    has_minibar: bool


@dataclass(frozen=True)
class Wagon:
    wagon_id: int
    train_id: int
    wagon_no: int
    seat_class_id: int
    rows: int
    cols: Tuple[str, ...]


@dataclass(frozen=True)
class Trip:
    trip_id: int
    train_id: int
    train_code: str
    train_type: TrainType
    route_id: int  # 1 = Gaziantep->Mugla, 2 = Mugla->Gaziantep
    departure_time: datetime


@dataclass(frozen=True)
class DemandHistory:
    recent_bookings: int
    baseline_median: int


@dataclass(frozen=True)
class FareQuote:
    """Complete dynamic pricing breakdown combining PostgreSQL and backend layers."""

    trip_id: int
    seat_class_id: int
    seat_class_name: str
    from_stop: int
    to_stop: int
    distance_km: float
    base_fare_tl: float
    per_km_tl: float
    distance_fare_tl: float
    class_mult: float
    occupancy_pct: float
    occupancy_mult: float
    db_price_tl: float
    days_to_departure: int
    time_factor: float
    demand_factor: float
    floor_tl: float
    cap_tl: float
    final_price_tl: float


@dataclass
class Ticket:
    ticket_id: int
    reference: str
    trip_id: int
    wagon_no: int
    seat_label: str
    seat_class_id: int
    from_stop_order: int
    to_stop_order: int
    passenger_name: str
    price_tl: float
    status: str = "booked"  # 'booked' | 'cancelled'
    created_at: datetime = field(default_factory=datetime.now)
    booking_token: Optional[str] = None

# ---------------------------------------------------------------------------
# Core pure functions: interval geometry, validation, and pricing math
# ---------------------------------------------------------------------------

def clamp(value: float, lower: float, upper: float) -> float:
    """Bound value inside the closed interval [lower, upper]."""
    return min(max(value, lower), upper)


def segments_overlap(i1: int, j1: int, i2: int, j2: int) -> bool:
    """Return True iff half-open intervals [i1, j1) and [i2, j2) share any leg.

    Touching at a shared boundary station (j1 == i2 or j2 == i1) is NOT a
    conflict: the alighting passenger frees the seat for the boarding passenger.
    """
    return not (j1 <= i2 or j2 <= i1)


def interval_segments(from_stop: int, to_stop: int) -> Tuple[int, ...]:
    """Expand a half-open interval [from_stop, to_stop) into segment numbers."""
    validate_stop_interval(from_stop, to_stop)
    return tuple(range(from_stop, to_stop))


def validate_stop_interval(from_stop: int, to_stop: int, max_stop: int = 12) -> None:
    """Validate 1-based stop-order bounds matching PostgreSQL price_quote."""
    if not isinstance(from_stop, int) or not isinstance(to_stop, int):
        raise ValidationError("Stop orders must be integers.")
    if from_stop < 1 or to_stop > max_stop or from_stop >= to_stop:
        raise ValidationError(
            f"Invalid stop range: {from_stop} -> {to_stop} (route has stops 1..{max_stop})."
        )


def resolve_route_and_stops(from_station_id: int, to_station_id: int) -> Tuple[int, int, int]:
    """Convert 1-based station IDs (1..12) to (route_id, from_stop, to_stop)."""
    max_station = len(STATIONS)
    if (
        not isinstance(from_station_id, int)
        or not isinstance(to_station_id, int)
        or not (1 <= from_station_id <= max_station)
        or not (1 <= to_station_id <= max_station)
    ):
        raise ValidationError(f"Station IDs must be between 1 and {max_station}.")
    if from_station_id == to_station_id:
        raise ValidationError("Departure and arrival stations must be different.")

    if from_station_id < to_station_id:
        # Route 1: Gaziantep (1) -> Mugla (12)
        return 1, from_station_id, to_station_id
    # Route 2: Mugla (1) -> Gaziantep (12)
    return 2, (max_station + 1) - from_station_id, (max_station + 1) - to_station_id


def route_distance_km(route_id: int, from_stop: int, to_stop: int) -> float:
    """Compute segment distance in km from route_stops cumulative distances."""
    validate_stop_interval(from_stop, to_stop, len(STATION_KM_FORWARD))
    total_km = STATION_KM_FORWARD[-1]
    if route_id == 1:
        km_start = STATION_KM_FORWARD[from_stop - 1]
        km_end = STATION_KM_FORWARD[to_stop - 1]
    elif route_id == 2:
        # Reverse route: stop s corresponds to station_id = 13 - s
        km_start = total_km - STATION_KM_FORWARD[len(STATION_KM_FORWARD) - from_stop]
        km_end = total_km - STATION_KM_FORWARD[len(STATION_KM_FORWARD) - to_stop]
    else:
        raise ValidationError(f"Unknown route_id: {route_id}")
    return round(km_end - km_start, 1)


def lookup_occupancy_multiplier(occupancy_pct: float) -> float:
    """Look up tiered occupancy multiplier matching public.occupancy_tiers."""
    for min_pct, max_pct, mult in OCCUPANCY_TIERS:
        if min_pct <= occupancy_pct < max_pct:
            return mult
    raise ValidationError(f"Occupancy percentage out of range: {occupancy_pct}")


def compute_time_factor(days_to_departure: int) -> float:
    """Compute proximity-to-departure multiplier f_time over a 30-day horizon."""
    clamped_days = max(0, days_to_departure)
    return 1.0 + BETA_TIME * max(0.0, 1.0 - clamped_days / HORIZON_DAYS)


def compute_demand_factor(demand_history: Optional[DemandHistory]) -> float:
    """Compute demand surge multiplier f_dem; defaults to 1.0 without history."""
    if demand_history is None:
        return 1.0
    baseline = max(1, demand_history.baseline_median)
    ratio = max(0.0, demand_history.recent_bookings / baseline)
    return 1.0 + GAMMA_DEMAND * min(1.0, ratio)


def apply_dynamic_pricing(
    *,
    trip_id: int,
    seat_class: SeatClass,
    from_stop: int,
    to_stop: int,
    distance_km: float,
    base_fare_tl: float,
    per_km_tl: float,
    occupancy_pct: float,
    departure_time: datetime,
    now: datetime,
    demand_history: Optional[DemandHistory] = None,
    enable_time_factor: bool = True,
    enable_demand_factor: bool = True,
) -> FareQuote:
    """Combine PostgreSQL price_quote output with backend dynamic pricing rules.

    When enable_time_factor=False and enable_demand_factor=False, final_price_tl
    matches PostgreSQL's price_quote(trip_id, seat_class_id, from_stop, to_stop)
    exactly. When enabled, f_time and f_dem scale the DB quote within explicit
    floor (F_floor) and cap (2.50 * F_floor) guardrails.
    """
    validate_stop_interval(from_stop, to_stop)
    if now >= departure_time:
        raise TripDepartedError("Cannot quote fare for a trip that has already departed.")

    # Layer 1: Exact PostgreSQL price_quote calculation
    distance_fare_tl = round(base_fare_tl + distance_km * per_km_tl, 2)
    occupancy_mult = lookup_occupancy_multiplier(occupancy_pct)
    db_price_tl = round(distance_fare_tl * seat_class.price_multiplier * occupancy_mult, 2)

    # Layer 2: Backend dynamic pricing extensions (time-to-departure, demand, bounds)
    days_to_departure = (departure_time - now).days
    time_factor = compute_time_factor(days_to_departure) if enable_time_factor else 1.0
    demand_factor = compute_demand_factor(demand_history) if enable_demand_factor else 1.0

    floor_tl = round(distance_fare_tl * seat_class.price_multiplier, 2)
    cap_tl = round(FARE_CAP_MULTIPLIER * floor_tl, 2)
    raw_final = round(db_price_tl * time_factor * demand_factor, 2)
    final_price_tl = round(clamp(raw_final, floor_tl, cap_tl), 2)

    return FareQuote(
        trip_id=trip_id,
        seat_class_id=seat_class.seat_class_id,
        seat_class_name=seat_class.name,
        from_stop=from_stop,
        to_stop=to_stop,
        distance_km=distance_km,
        base_fare_tl=base_fare_tl,
        per_km_tl=per_km_tl,
        distance_fare_tl=distance_fare_tl,
        class_mult=seat_class.price_multiplier,
        occupancy_pct=round(occupancy_pct, 2),
        occupancy_mult=occupancy_mult,
        db_price_tl=db_price_tl,
        days_to_departure=days_to_departure,
        time_factor=round(time_factor, 6),
        demand_factor=round(demand_factor, 6),
        floor_tl=floor_tl,
        cap_tl=cap_tl,
        final_price_tl=final_price_tl,
    )


# ---------------------------------------------------------------------------
# Repository protocol & deterministic in-memory store (mirrors train_db)
# ---------------------------------------------------------------------------

class ReservationRepository(Protocol):
    """Storage abstraction so business logic runs over PostgreSQL or in-memory."""

    def get_stations(self) -> List[Dict[str, object]]: ...
    def get_trip(self, trip_id: int) -> Trip: ...
    def list_trips(self, route_id: int, travel_date: str) -> List[Trip]: ...
    def get_seat_class(self, seat_class_id: int) -> SeatClass: ...
    def get_wagon(self, train_id: int, wagon_no: int) -> Wagon: ...
    def class_occupancy_pct(
        self, trip_id: int, seat_class_id: int, from_stop: int, to_stop: int
    ) -> float: ...
    def get_occupied_seats(
        self, trip_id: int, wagon_no: int, from_stop: int, to_stop: int
    ) -> List[str]: ...
    def get_ticket(self, ticket_id: int) -> Ticket: ...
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
    ) -> Ticket: ...
    def cancel_ticket_atomic(self, ticket_id: int) -> Ticket: ...


class InMemoryTrainRepository:
    """Thread-safe in-memory mirror of PostgreSQL train_db for unit/API testing.

    Enforces the exact composite primary key invariant
    PRIMARY KEY (trip_id, seat_id, segment_no) via a dedicated lock and segment
    set so concurrent overlapping reservations behave identically to PostgreSQL.
    """

    def __init__(self, base_date: Optional[datetime] = None) -> None:
        self._lock = Lock()
        self._next_ticket_id = 1
        self.train_types: Dict[int, TrainType] = {
            1: TrainType(1, "Fast", 40.00, 2.00, 120),
            2: TrainType(2, "Normal", 25.00, 1.00, 70),
        }
        self.seat_classes: Dict[int, SeatClass] = {
            1: SeatClass(1, "Economy", 1.00, 1.0, False),
            2: SeatClass(2, "Business", 1.80, 3.0, True),
        }
        self.wagons: Dict[Tuple[int, int], Wagon] = {}
        self.trips: Dict[int, Trip] = {}
        self.tickets: Dict[int, Ticket] = {}
        # Deterministic seat_id <-> (train_id, wagon_no, seat_label) mapping
        self._seat_id_by_key: Dict[Tuple[int, int, str], int] = {}
        self._seat_key_by_id: Dict[int, Tuple[int, int, str]] = {}
        # Composite PK mirror: (trip_id, wagon_no, seat_label, segment_no) -> ticket_id
        self._ticket_segments: Dict[Tuple[int, int, str, int], int] = {}
        self._seed_fleet_and_trips(base_date or datetime(2026, 12, 19, 0, 0, 0))

    def _seed_fleet_and_trips(self, start_date: datetime) -> None:
        """Seed 8 trains, 32 wagons (1,040 seats), and 56 trips matching train_db dump."""
        fleet_spec = [
            # (train_id, code, train_type_id, route_id, depart_hour)
            (1, "F-202", 1, 2, 16),
            (2, "F-201", 1, 2, 8),
            (3, "F-102", 1, 1, 16),
            (4, "F-101", 1, 1, 8),
            (5, "N-204", 2, 2, 19),
            (6, "N-203", 2, 2, 7),
            (7, "N-104", 2, 1, 19),
            (8, "N-103", 2, 1, 7),
        ]

        # 1) Wagons: per train, wagon_no 4, 3, 2 (Economy) then 1 (Business)
        wagon_id = 1
        for train_id, _, _, _, _ in fleet_spec:
            for w_no in (4, 3, 2):
                self.wagons[(train_id, w_no)] = Wagon(
                    wagon_id=wagon_id, train_id=train_id, wagon_no=w_no,
                    seat_class_id=1, rows=10, cols=("A", "B", "C", "D"),
                )
                wagon_id += 1
            self.wagons[(train_id, 1)] = Wagon(
                wagon_id=wagon_id, train_id=train_id, wagon_no=1,
                seat_class_id=2, rows=5, cols=("A", "B"),
            )
            wagon_id += 1

        # 2) Business seats (seat_id 1..80): row -> train -> col
        seat_id = 1
        for r in range(1, 6):
            for train_id, _, _, _, _ in fleet_spec:
                for c in ("A", "B"):
                    label = f"{r}{c}"
                    self._seat_id_by_key[(train_id, 1, label)] = seat_id
                    self._seat_key_by_id[seat_id] = (train_id, 1, label)
                    seat_id += 1

        # 3) Economy seats (seat_id 81..1040): row -> col -> train -> wagon_no (4, 3, 2)
        for r in range(1, 11):
            for c in ("A", "B", "C", "D"):
                for train_id, _, _, _, _ in fleet_spec:
                    for w_no in (4, 3, 2):
                        label = f"{r}{c}"
                        self._seat_id_by_key[(train_id, w_no, label)] = seat_id
                        self._seat_key_by_id[seat_id] = (train_id, w_no, label)
                        seat_id += 1

        # 4) Trips: 7 days x 8 trains = 56 trips
        trip_id = 1
        for day_offset in range(7):
            day = start_date + timedelta(days=day_offset)
            for train_id, code, type_id, route_id, depart_hour in fleet_spec:
                self.trips[trip_id] = Trip(
                    trip_id=trip_id,
                    train_id=train_id,
                    train_code=code,
                    train_type=self.train_types[type_id],
                    route_id=route_id,
                    departure_time=day.replace(hour=depart_hour, minute=0, second=0, microsecond=0),
                )
                trip_id += 1

    def get_stations(self) -> List[Dict[str, object]]:
        return [{"id": sid, "station_id": sid, "name": name} for sid, name, _, _ in STATIONS]

    def get_seat_id(self, train_id: int, wagon_no: int, seat_label: str) -> int:
        sid = self._seat_id_by_key.get((train_id, wagon_no, seat_label))
        if sid is None:
            raise NotFoundError(f"Seat {seat_label} not found in wagon {wagon_no} of train {train_id}.")
        return sid

    def resolve_seat_by_id(self, seat_id: int) -> Tuple[int, int, str]:
        info = self._seat_key_by_id.get(seat_id)
        if info is None:
            raise NotFoundError(f"Seat not found: {seat_id}")
        return info

    def list_wagons_for_train(self, train_id: int) -> List[Wagon]:
        ws = [w for (tid, _), w in self.wagons.items() if tid == train_id]
        ws.sort(key=lambda w: w.wagon_no)
        return ws

    def count_available_seats_for_class(
        self, trip_id: int, seat_class_id: int, from_stop: int, to_stop: int
    ) -> int:
        trip = self.get_trip(trip_id)
        validate_stop_interval(from_stop, to_stop)
        requested = set(range(from_stop, to_stop))
        total = self._class_capacity(trip.train_id, seat_class_id)
        with self._lock:
            busy_seats: Set[Tuple[int, str]] = {
                (w_no, seat_label)
                for (t_id, w_no, seat_label, seg_no) in self._ticket_segments
                if t_id == trip_id
                and seg_no in requested
                and self.wagons[(trip.train_id, w_no)].seat_class_id == seat_class_id
            }
        return max(0, total - len(busy_seats))

    def get_trip(self, trip_id: int) -> Trip:
        trip = self.trips.get(trip_id)
        if trip is None:
            raise NotFoundError(f"Trip not found: {trip_id}")
        return trip

    def list_trips(self, route_id: int, travel_date: str) -> List[Trip]:
        matches = [
            trip for trip in self.trips.values()
            if trip.route_id == route_id
            and trip.departure_time.strftime("%Y-%m-%d") == travel_date
        ]
        matches.sort(key=lambda t: (t.departure_time, t.trip_id))
        return matches

    def get_seat_class(self, seat_class_id: int) -> SeatClass:
        sc = self.seat_classes.get(seat_class_id)
        if sc is None:
            raise NotFoundError(f"Seat class not found: {seat_class_id}")
        return sc

    def get_wagon(self, train_id: int, wagon_no: int) -> Wagon:
        wagon = self.wagons.get((train_id, wagon_no))
        if wagon is None:
            raise NotFoundError(f"Wagon {wagon_no} not found on train {train_id}.")
        return wagon

    def _validate_seat_on_wagon(self, wagon: Wagon, seat_label: str) -> None:
        valid_labels = {
            f"{r}{c}" for r in range(1, wagon.rows + 1) for c in wagon.cols
        }
        if seat_label not in valid_labels:
            raise ValidationError(
                f"Seat {seat_label} does not exist in wagon {wagon.wagon_no}."
            )

    def _class_capacity(self, train_id: int, seat_class_id: int) -> int:
        return sum(
            w.rows * len(w.cols)
            for (tid, _), w in self.wagons.items()
            if tid == train_id and w.seat_class_id == seat_class_id
        )

    def class_occupancy_pct(
        self, trip_id: int, seat_class_id: int, from_stop: int, to_stop: int
    ) -> float:
        """Mirror PostgreSQL class_occupancy_pct(trip_id, seat_class_id, from, to)."""
        trip = self.get_trip(trip_id)
        validate_stop_interval(from_stop, to_stop)
        total_capacity = self._class_capacity(trip.train_id, seat_class_id)
        if total_capacity == 0:
            raise ValidationError(
                f"No seats of class {seat_class_id} exist on trip {trip_id}."
            )

        with self._lock:
            counts: Dict[int, int] = {seg: 0 for seg in range(from_stop, to_stop)}
            for (t_id, w_no, _, seg_no) in self._ticket_segments:
                if t_id == trip_id and seg_no in counts:
                    wagon = self.wagons[(trip.train_id, w_no)]
                    if wagon.seat_class_id == seat_class_id:
                        counts[seg_no] += 1
        max_taken = max(counts.values()) if counts else 0
        return round((max_taken * 100.0) / total_capacity, 2)

    def get_occupied_seats(
        self, trip_id: int, wagon_no: int, from_stop: int, to_stop: int
    ) -> List[str]:
        """Return sorted seat labels that have any overlap with [from_stop, to_stop)."""
        trip = self.get_trip(trip_id)
        self.get_wagon(trip.train_id, wagon_no)
        validate_stop_interval(from_stop, to_stop)
        requested = set(range(from_stop, to_stop))

        with self._lock:
            occupied: Set[str] = {
                seat_label
                for (t_id, w_no, seat_label, seg_no) in self._ticket_segments
                if t_id == trip_id and w_no == wagon_no and seg_no in requested
            }
        return sorted(occupied, key=lambda s: (int(s[:-1]), s[-1]))

    def get_ticket(self, ticket_id: int) -> Ticket:
        ticket = self.tickets.get(ticket_id)
        if ticket is None:
            raise NotFoundError(f"Booking not found: {ticket_id}")
        return ticket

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
        """Atomically re-verify segment overlap and commit ticket + segments."""
        trip = self.get_trip(trip_id)
        wagon = self.get_wagon(trip.train_id, wagon_no)
        self._validate_seat_on_wagon(wagon, seat_label)
        segs = interval_segments(from_stop, to_stop)

        with self._lock:
            # Step 1: Conflict re-check inside critical section (mirrors PK constraint)
            for seg_no in segs:
                if (trip_id, wagon_no, seat_label, seg_no) in self._ticket_segments:
                    raise SeatConflictError(
                        f"Seat {seat_label} in wagon {wagon_no} is already occupied "
                        f"on segment {seg_no} of trip {trip_id}."
                    )

            # Step 2: Double-check against active ticket intervals via segments_overlap
            for existing in self.tickets.values():
                if (
                    existing.status == "booked"
                    and existing.trip_id == trip_id
                    and existing.wagon_no == wagon_no
                    and existing.seat_label == seat_label
                    and segments_overlap(
                        existing.from_stop_order, existing.to_stop_order,
                        from_stop, to_stop,
                    )
                ):
                    raise SeatConflictError(
                        f"Seat {seat_label} overlaps existing booking {existing.reference}."
                    )

            # Step 3: Commit ticket and every leg segment atomically
            ticket_id = self._next_ticket_id
            self._next_ticket_id += 1
            ticket = Ticket(
                ticket_id=ticket_id,
                reference=f"RAIL-{ticket_id:06d}",
                trip_id=trip_id,
                wagon_no=wagon_no,
                seat_label=seat_label,
                seat_class_id=seat_class_id,
                from_stop_order=from_stop,
                to_stop_order=to_stop,
                passenger_name=passenger_name.strip(),
                price_tl=price_tl,
                status="booked",
                created_at=created_at,
                booking_token=secrets.token_urlsafe(24),
            )
            self.tickets[ticket_id] = ticket
            for seg_no in segs:
                self._ticket_segments[(trip_id, wagon_no, seat_label, seg_no)] = ticket_id
            return ticket

    def cancel_ticket_atomic(self, ticket_id: int) -> Ticket:
        """Mark ticket cancelled and delete its ticket_segments atomically."""
        with self._lock:
            ticket = self.tickets.get(ticket_id)
            if ticket is None:
                raise NotFoundError(f"Booking not found: {ticket_id}")
            if ticket.status == "cancelled":
                raise AlreadyCancelledError(f"Booking {ticket_id} is already cancelled.")

            ticket.status = "cancelled"
            keys_to_delete = [
                key for key, t_id in self._ticket_segments.items() if t_id == ticket_id
            ]
            for key in keys_to_delete:
                del self._ticket_segments[key]
            return ticket


# ---------------------------------------------------------------------------
# Reservation service orchestrating search, pricing, booking, and cancellation
# ---------------------------------------------------------------------------

class ReservationService:
    """High-level reservation and dynamic pricing service."""

    def __init__(
        self,
        repository: ReservationRepository,
        *,
        enable_time_factor: bool = True,
        enable_demand_factor: bool = True,
    ) -> None:
        self.repo = repository
        self.enable_time_factor = enable_time_factor
        self.enable_demand_factor = enable_demand_factor

    def quote_fare(
        self,
        trip_id: int,
        seat_class_id: int,
        from_stop: int,
        to_stop: int,
        now: Optional[datetime] = None,
        demand_history: Optional[DemandHistory] = None,
    ) -> FareQuote:
        """Compute an authoritative dynamic fare quote for a requested interval."""
        current_time = now or datetime.now()
        trip = self.repo.get_trip(trip_id)
        seat_class = self.repo.get_seat_class(seat_class_id)
        distance_km = route_distance_km(trip.route_id, from_stop, to_stop)
        occ_pct = self.repo.class_occupancy_pct(trip_id, seat_class_id, from_stop, to_stop)

        return apply_dynamic_pricing(
            trip_id=trip_id,
            seat_class=seat_class,
            from_stop=from_stop,
            to_stop=to_stop,
            distance_km=distance_km,
            base_fare_tl=trip.train_type.base_fare,
            per_km_tl=trip.train_type.price_per_km,
            occupancy_pct=occ_pct,
            departure_time=trip.departure_time,
            now=current_time,
            demand_history=demand_history,
            enable_time_factor=self.enable_time_factor,
            enable_demand_factor=self.enable_demand_factor,
        )

    def search_journeys(
        self,
        from_station_id: int,
        to_station_id: int,
        travel_date: str,
        now: Optional[datetime] = None,
    ) -> List[Dict[str, object]]:
        """Search journeys matching station pair and date with Economy & Business quotes."""
        current_time = now or datetime.now()
        route_id, from_stop, to_stop = resolve_route_and_stops(from_station_id, to_station_id)
        distance_km = route_distance_km(route_id, from_stop, to_stop)
        km_to_origin = route_distance_km(route_id, 1, from_stop) if from_stop > 1 else 0.0
        trips = self.repo.list_trips(route_id, travel_date)

        results: List[Dict[str, object]] = []
        for trip in trips:
            if current_time >= trip.departure_time:
                continue
            econ_quote = self.quote_fare(trip.trip_id, 1, from_stop, to_stop, now=current_time)
            bus_quote = self.quote_fare(trip.trip_id, 2, from_stop, to_stop, now=current_time)

            offset_minutes = round((km_to_origin / trip.train_type.avg_speed_kmh) * 60)
            travel_minutes = round((distance_km / trip.train_type.avg_speed_kmh) * 60)
            depart_dt = trip.departure_time + timedelta(minutes=offset_minutes)
            arrive_dt = depart_dt + timedelta(minutes=travel_minutes)
            next_day = arrive_dt.date() > depart_dt.date()

            results.append({
                "tripId": trip.trip_id,
                "name": f"{trip.train_code} · {trip.train_type.name}",
                "depart": depart_dt.strftime("%H:%M"),
                "arrive": arrive_dt.strftime("%H:%M"),
                "nextDay": next_day,
                "duration": f"{travel_minutes // 60}h {travel_minutes % 60:02d}m",
                "distanceKm": distance_km,
                "fromStop": from_stop,
                "toStop": to_stop,
                "prices": {
                    "Economy": econ_quote.final_price_tl,
                    "Business": bus_quote.final_price_tl,
                },
            })
        return results

    def search_trips(
        self,
        from_station_id: int,
        to_station_id: int,
        travel_date: str,
        now: Optional[datetime] = None,
    ) -> List[Dict[str, object]]:
        """Search trips matching docs/api.md contract with class prices and availability."""
        current_time = now or datetime.now()
        route_id, from_stop, to_stop = resolve_route_and_stops(from_station_id, to_station_id)
        distance_km = route_distance_km(route_id, from_stop, to_stop)
        km_to_origin = route_distance_km(route_id, 1, from_stop) if from_stop > 1 else 0.0
        matching_trips = self.repo.list_trips(route_id, travel_date)

        results: List[Dict[str, object]] = []
        for trip in matching_trips:
            if current_time >= trip.departure_time:
                continue
            offset_min = round((km_to_origin / trip.train_type.avg_speed_kmh) * 60)
            travel_min = round((distance_km / trip.train_type.avg_speed_kmh) * 60)
            depart_dt = trip.departure_time + timedelta(minutes=offset_min)
            arrive_dt = depart_dt + timedelta(minutes=travel_min)
            demand_history = (
                self.repo.get_demand_history(trip.trip_id)
                if hasattr(self.repo, "get_demand_history")
                else None
            )

            classes = []
            for sc_id in (1, 2):
                q = self.quote_fare(
                    trip.trip_id, sc_id, from_stop, to_stop,
                    now=current_time, demand_history=demand_history,
                )
                avail = self.repo.count_available_seats_for_class(
                    trip.trip_id, sc_id, from_stop, to_stop
                )
                classes.append({
                    "seat_class_id": sc_id,
                    "class_name": q.seat_class_name,
                    "price_tl": q.final_price_tl,
                    "available_seats": avail,
                })

            results.append({
                "trip_id": trip.trip_id,
                "train_name": f"{trip.train_code} · {trip.train_type.name}",
                "departure_time": depart_dt.isoformat(timespec="seconds"),
                "arrival_time": arrive_dt.isoformat(timespec="seconds"),
                "from_stop": from_stop,
                "to_stop": to_stop,
                "distance_km": distance_km,
                "classes": classes,
            })
        return results

    def get_occupied_seats(
        self, trip_id: int, wagon_no: int, from_station_id: int, to_station_id: int
    ) -> List[str]:
        """Return occupied seats for a wagon on the requested station pair."""
        route_id, from_stop, to_stop = resolve_route_and_stops(from_station_id, to_station_id)
        trip = self.repo.get_trip(trip_id)
        if trip.route_id != route_id:
            raise ValidationError(
                f"Trip {trip_id} operates on route {trip.route_id}, not route {route_id}."
            )
        return self.repo.get_occupied_seats(trip_id, wagon_no, from_stop, to_stop)

    def reserve(
        self,
        *,
        trip_id: int,
        wagon_no: int,
        seat_label: str,
        from_station_id: int,
        to_station_id: int,
        passenger_name: str,
        now: Optional[datetime] = None,
        expected_price_tl: Optional[float] = None,
        demand_history: Optional[DemandHistory] = None,
    ) -> Ticket:
        """Validate, re-quote, verify conflict inside lock, and commit a booking."""
        if not passenger_name or not passenger_name.strip():
            raise ValidationError("Passenger name is required.")

        current_time = now or datetime.now()
        route_id, from_stop, to_stop = resolve_route_and_stops(from_station_id, to_station_id)
        trip = self.repo.get_trip(trip_id)
        if trip.route_id != route_id:
            raise ValidationError(
                f"Trip {trip_id} operates on route {trip.route_id}, not route {route_id}."
            )
        if current_time >= trip.departure_time:
            raise TripDepartedError("Cannot book a seat on a trip that has already departed.")

        wagon = self.repo.get_wagon(trip.train_id, wagon_no)
        quote = self.quote_fare(
            trip_id, wagon.seat_class_id, from_stop, to_stop,
            now=current_time, demand_history=demand_history,
        )

        if expected_price_tl is not None and round(expected_price_tl, 2) != quote.final_price_tl:
            raise PriceChangedError(
                f"Fare changed from {expected_price_tl:.2f} TL to {quote.final_price_tl:.2f} TL.",
                current_price_tl=quote.final_price_tl,
            )

        return self.repo.insert_ticket_atomic(
            trip_id=trip_id,
            wagon_no=wagon_no,
            seat_label=seat_label,
            seat_class_id=wagon.seat_class_id,
            from_stop=from_stop,
            to_stop=to_stop,
            passenger_name=passenger_name,
            price_tl=quote.final_price_tl,
            created_at=current_time,
        )
    def reserve_by_seat_id(
        self,
        *,
        trip_id: int,
        seat_id: int,
        from_stop: int,
        to_stop: int,
        passenger_name: str,
        now: Optional[datetime] = None,
        expected_price_tl: Optional[float] = None,
    ) -> Ticket:
        """Validate, quote inside lock when supported, and commit a booking by seat_id."""
        validate_stop_interval(from_stop, to_stop)
        cleaned_name = (passenger_name or "").strip()
        if not cleaned_name:
            raise ValidationError("Passenger name is required.")

        current_time = now or datetime.now()
        trip = self.repo.get_trip(trip_id)
        if current_time >= trip.departure_time:
            raise TripDepartedError("Cannot book a seat on a trip that has already departed.")

        seat_train_id, wagon_no, seat_label = self.repo.resolve_seat_by_id(seat_id)
        if seat_train_id != trip.train_id:
            raise ValidationError(f"Seat {seat_id} does not belong to trip {trip_id}.")

        wagon = self.repo.get_wagon(trip.train_id, wagon_no)
        seat_class = self.repo.get_seat_class(wagon.seat_class_id)
        distance_km = route_distance_km(trip.route_id, from_stop, to_stop)
        demand_history = (
            self.repo.get_demand_history(trip_id)
            if hasattr(self.repo, "get_demand_history")
            else None
        )

        def _compute_price(occ_pct: float) -> float:
            q = apply_dynamic_pricing(
                trip_id=trip_id,
                seat_class=seat_class,
                from_stop=from_stop,
                to_stop=to_stop,
                distance_km=distance_km,
                base_fare_tl=trip.train_type.base_fare,
                per_km_tl=trip.train_type.price_per_km,
                occupancy_pct=occ_pct,
                departure_time=trip.departure_time,
                now=current_time,
                demand_history=demand_history,
                enable_time_factor=self.enable_time_factor,
                enable_demand_factor=self.enable_demand_factor,
            )
            if expected_price_tl is not None and round(expected_price_tl, 2) != q.final_price_tl:
                raise PriceChangedError(
                    f"Fare changed from {expected_price_tl:.2f} TL to {q.final_price_tl:.2f} TL.",
                    current_price_tl=q.final_price_tl,
                )
            return q.final_price_tl

        if hasattr(self.repo, "insert_ticket_locked"):
            return self.repo.insert_ticket_locked(
                trip_id=trip_id,
                wagon_no=wagon_no,
                seat_label=seat_label,
                seat_class_id=wagon.seat_class_id,
                from_stop=from_stop,
                to_stop=to_stop,
                passenger_name=cleaned_name,
                price_fn=_compute_price,
                created_at=current_time,
            )

        occ = self.repo.class_occupancy_pct(trip_id, wagon.seat_class_id, from_stop, to_stop)
        return self.repo.insert_ticket_atomic(
            trip_id=trip_id,
            wagon_no=wagon_no,
            seat_label=seat_label,
            seat_class_id=wagon.seat_class_id,
            from_stop=from_stop,
            to_stop=to_stop,
            passenger_name=cleaned_name,
            price_tl=_compute_price(occ),
            created_at=current_time,
        )

    def cancel(self, ticket_id: int) -> Ticket:
        """Cancel a booking and release all occupied segment rows."""
        return self.repo.cancel_ticket_atomic(ticket_id)
