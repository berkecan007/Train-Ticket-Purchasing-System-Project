"""Comprehensive pytest verification suite for reservation, pricing, and Flask API.

Owner: Serkan Yilmaz (2024555455) - CEN317 Engineering Design Project.
Covers:
  - Half-open segment overlap rules and boundary reuse (Gaziantep-Mugla corridor)
  - PostgreSQL price_quote parity across train types, classes, and occupancy tiers
  - Backend dynamic pricing extensions (f_time, f_dem, floor/cap clamping)
  - End-to-end booking workflow, cancellation segment release, and fare-drift guard
  - Multi-threaded concurrent booking conflict prevention
  - Flask REST API contract alignment with frontend/src/api.js
"""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timedelta

import pytest

from app.api import create_app
from app.reservation_pricing import (
    AlreadyCancelledError,
    DemandHistory,
    InMemoryTrainRepository,
    PriceChangedError,
    ReservationService,
    SeatConflictError,
    TripDepartedError,
    ValidationError,
    apply_dynamic_pricing,
    compute_demand_factor,
    compute_time_factor,
    lookup_occupancy_multiplier,
    resolve_route_and_stops,
    route_distance_km,
    segments_overlap,
)


BASE_DAY = datetime(2026, 12, 20, 0, 0, 0)
NOW_EARLY = datetime(2026, 11, 15, 10, 0, 0)  # > 30 days before BASE_DAY -> f_time = 1.0


@pytest.fixture
def repo() -> InMemoryTrainRepository:
    return InMemoryTrainRepository(base_date=BASE_DAY)


@pytest.fixture
def service(repo: InMemoryTrainRepository) -> ReservationService:
    return ReservationService(repo, enable_time_factor=True, enable_demand_factor=True)


# ---------------------------------------------------------------------------
# 1. Segment overlap & Gaziantep-Mugla topology tests
# ---------------------------------------------------------------------------

class TestSegmentOverlapAndTopology:
    """Verify half-open interval conflict logic on the 12-station network."""

    @pytest.mark.parametrize(
        "candidate,expected",
        [
            ((1, 2), True),   # Gaziantep-Islahiye inside [1, 4) -> conflict
            ((2, 4), True),   # Islahiye-Adana inside [1, 4) -> conflict
            ((2, 5), True),   # Islahiye-Tarsus overlaps [2, 4) -> conflict
            ((1, 6), True),   # Gaziantep-Mersin contains [1, 4) -> conflict
            ((1, 4), True),   # Exact duplicate Gaziantep-Adana -> conflict
            ((4, 6), False),  # Adana-Mersin meets at boundary 4 -> allowed
            ((4, 9), False),  # Adana-Antalya meets at boundary 4 -> allowed
            ((6, 12), False), # Mersin-Mugla completely disjoint -> allowed
        ],
    )
    def test_overlap_matrix_after_gaziantep_adana_booking(self, candidate, expected):
        # Existing booking: Gaziantep (1) -> Adana (4), interval [1, 4)
        assert segments_overlap(1, 4, candidate[0], candidate[1]) is expected
        # Symmetry check
        assert segments_overlap(candidate[0], candidate[1], 1, 4) is expected

    def test_forward_and_reverse_route_distances(self):
        # Forward: Gaziantep (1) -> Adana (4) = 220 km
        route_fwd, f_from, f_to = resolve_route_and_stops(1, 4)
        assert (route_fwd, f_from, f_to) == (1, 1, 4)
        assert route_distance_km(route_fwd, f_from, f_to) == 220.0

        # Reverse: Adana (4) -> Gaziantep (1) = 220 km on Route 2 (stops 9 -> 12)
        route_rev, r_from, r_to = resolve_route_and_stops(4, 1)
        assert (route_rev, r_from, r_to) == (2, 9, 12)
        assert route_distance_km(route_rev, r_from, r_to) == 220.0

        # Full corridor: Gaziantep (1) -> Mugla (12) = 1,175 km
        assert route_distance_km(1, 1, 12) == 1175.0
        assert route_distance_km(2, 1, 12) == 1175.0

    def test_invalid_station_inputs_raise_validation_error(self):
        with pytest.raises(ValidationError):
            resolve_route_and_stops(4, 4)
        with pytest.raises(ValidationError):
            resolve_route_and_stops(0, 4)
        with pytest.raises(ValidationError):
            resolve_route_and_stops(1, 13)


# ---------------------------------------------------------------------------
# 2. Dynamic pricing: PostgreSQL price_quote parity + backend extensions
# ---------------------------------------------------------------------------

class TestDynamicPricing:
    """Verify PostgreSQL price_quote parity, f_time, f_dem, and clamp bounds."""

    @pytest.mark.parametrize(
        "occ_pct,expected_mult",
        [
            (0.0, 1.00),
            (49.99, 1.00),
            (50.0, 1.20),
            (74.99, 1.20),
            (75.0, 1.50),
            (89.99, 1.50),
            (90.0, 1.80),
            (100.0, 1.80),
        ],
    )
    def test_occupancy_tier_boundaries_match_postgresql(self, occ_pct, expected_mult):
        assert lookup_occupancy_multiplier(occ_pct) == expected_mult

    def test_db_parity_mode_matches_price_quote_exactly(self, repo):
        # Fast train F-101 on Route 1 (trip_id=4), Gaziantep -> Adana (220 km)
        # Distance fare = 40 + 220 * 2.00 = 480.00 TL
        svc_db_only = ReservationService(
            repo, enable_time_factor=False, enable_demand_factor=False
        )
        econ = svc_db_only.quote_fare(4, 1, 1, 4, now=NOW_EARLY)
        bus = svc_db_only.quote_fare(4, 2, 1, 4, now=NOW_EARLY)

        assert econ.distance_km == 220.0
        assert econ.db_price_tl == 480.00
        assert econ.final_price_tl == 480.00
        assert bus.db_price_tl == 864.00
        assert bus.final_price_tl == 864.00

    def test_worked_gaziantep_adana_pricing_scenarios(self, repo):
        econ_class = repo.get_seat_class(1)
        bus_class = repo.get_seat_class(2)
        dep = datetime(2026, 12, 20, 8, 0, 0)

        # Case 1: Early (35 days), low occupancy (20%), no surge -> 480.00 TL
        q1 = apply_dynamic_pricing(
            trip_id=4, seat_class=econ_class, from_stop=1, to_stop=4,
            distance_km=220.0, base_fare_tl=40.0, per_km_tl=2.0,
            occupancy_pct=20.0, departure_time=dep, now=dep - timedelta(days=35),
        )
        assert q1.db_price_tl == 480.00
        assert q1.time_factor == 1.0
        assert q1.final_price_tl == 480.00

        # Case 2: Medium occupancy (60% -> 1.20x), 15 days out (f_time=1.20) -> 691.20 TL
        q2 = apply_dynamic_pricing(
            trip_id=4, seat_class=econ_class, from_stop=1, to_stop=4,
            distance_km=220.0, base_fare_tl=40.0, per_km_tl=2.0,
            occupancy_pct=60.0, departure_time=dep, now=dep - timedelta(days=15),
        )
        assert q2.db_price_tl == 576.00
        assert q2.final_price_tl == 691.20

        # Case 3: High occupancy (80% -> 1.50x), 5 days out (f_time=4/3) -> 960.00 TL
        q3 = apply_dynamic_pricing(
            trip_id=4, seat_class=econ_class, from_stop=1, to_stop=4,
            distance_km=220.0, base_fare_tl=40.0, per_km_tl=2.0,
            occupancy_pct=80.0, departure_time=dep, now=dep - timedelta(days=5),
        )
        assert q3.db_price_tl == 720.00
        assert q3.final_price_tl == 960.00

        # Case 4: Critical occupancy (95% -> 1.80x), departure day (f_time=1.40) -> clamped at 1200.00 TL
        q4 = apply_dynamic_pricing(
            trip_id=4, seat_class=econ_class, from_stop=1, to_stop=4,
            distance_km=220.0, base_fare_tl=40.0, per_km_tl=2.0,
            occupancy_pct=95.0, departure_time=dep, now=dep - timedelta(hours=2),
        )
        assert q4.db_price_tl == 864.00
        assert q4.cap_tl == 1200.00
        assert q4.final_price_tl == 1200.00

        # Case 5: High occupancy + departure day + demand surge (f_dem=1.30) -> clamped at 1200.00 TL
        q5 = apply_dynamic_pricing(
            trip_id=4, seat_class=econ_class, from_stop=1, to_stop=4,
            distance_km=220.0, base_fare_tl=40.0, per_km_tl=2.0,
            occupancy_pct=80.0, departure_time=dep, now=dep - timedelta(hours=1),
            demand_history=DemandHistory(recent_bookings=24, baseline_median=20),
        )
        assert q5.demand_factor == 1.30
        assert q5.final_price_tl == 1200.00

        # Case 6: Business class (1.80x), 80% occupancy, 5 days out -> 1728.00 TL (exact)
        q6 = apply_dynamic_pricing(
            trip_id=4, seat_class=bus_class, from_stop=1, to_stop=4,
            distance_km=220.0, base_fare_tl=40.0, per_km_tl=2.0,
            occupancy_pct=80.0, departure_time=dep, now=dep - timedelta(days=5),
        )
        assert q6.db_price_tl == 1296.00
        assert q6.floor_tl == 864.00
        assert q6.cap_tl == 2160.00
        assert q6.final_price_tl == 1728.00

    def test_bottleneck_occupancy_triggers_higher_tier(self, service):
        # Fill 5 of 10 Business seats (50% occupancy -> tier 2: 1.20x) on Osmaniye->Adana [3, 4)
        for label in ("1A", "1B", "2A", "2B", "3A"):
            service.reserve(
                trip_id=4, wagon_no=1, seat_label=label,
                from_station_id=3, to_station_id=4,
                passenger_name=f"Passenger {label}", now=NOW_EARLY,
            )

        # Gaziantep->Adana [1, 4) includes bottleneck segment 3 (50% occupied) -> 1.20x
        q_bottleneck = service.quote_fare(4, 2, 1, 4, now=NOW_EARLY)
        assert q_bottleneck.occupancy_pct == 50.0
        assert q_bottleneck.occupancy_mult == 1.20
        assert q_bottleneck.final_price_tl == round(480.0 * 1.80 * 1.20, 2)

        # Adana->Mersin [4, 6) has 0% occupancy -> remains at 1.00x
        q_clear = service.quote_fare(4, 2, 4, 6, now=NOW_EARLY)
        assert q_clear.occupancy_pct == 0.0
        assert q_clear.occupancy_mult == 1.00

    def test_departed_trip_is_rejected(self, service):
        after_departure = BASE_DAY.replace(hour=9, minute=0)
        with pytest.raises(TripDepartedError):
            service.quote_fare(4, 1, 1, 4, now=after_departure)


# ---------------------------------------------------------------------------
# 3. End-to-end reservation, cancellation & concurrency tests
# ---------------------------------------------------------------------------

class TestReservationAndConcurrency:
    """Verify transactional conflict control, cancellation release, and race safety."""

    def test_boundary_reuse_succeeds_and_overlap_fails(self, service):
        t1 = service.reserve(
            trip_id=4, wagon_no=2, seat_label="1A",
            from_station_id=1, to_station_id=4,
            passenger_name="Ali Demir", now=NOW_EARLY,
        )
        assert t1.status == "booked"

        # Overlapping booking Islahiye (2) -> Tarsus (5) on same seat must fail
        with pytest.raises(SeatConflictError):
            service.reserve(
                trip_id=4, wagon_no=2, seat_label="1A",
                from_station_id=2, to_station_id=5,
                passenger_name="Ayse Kaya", now=NOW_EARLY,
            )

        # Adjacent booking Adana (4) -> Mersin (6) on same seat must succeed
        t2 = service.reserve(
            trip_id=4, wagon_no=2, seat_label="1A",
            from_station_id=4, to_station_id=6,
            passenger_name="Veli Yilmaz", now=NOW_EARLY,
        )
        assert t2.status == "booked"
        assert t2.ticket_id != t1.ticket_id

    def test_cancellation_releases_segments_for_rebooking(self, service):
        ticket = service.reserve(
            trip_id=4, wagon_no=2, seat_label="3B",
            from_station_id=1, to_station_id=4,
            passenger_name="Deniz Arslan", now=NOW_EARLY,
        )
        assert "3B" in service.get_occupied_seats(4, 2, 1, 4)

        cancelled = service.cancel(ticket.ticket_id)
        assert cancelled.status == "cancelled"
        assert "3B" not in service.get_occupied_seats(4, 2, 1, 4)

        # Double cancellation raises AlreadyCancelledError
        with pytest.raises(AlreadyCancelledError):
            service.cancel(ticket.ticket_id)

        # Seat can now be booked again on the exact same interval
        rebooked = service.reserve(
            trip_id=4, wagon_no=2, seat_label="3B",
            from_station_id=1, to_station_id=4,
            passenger_name="Ece Aydin", now=NOW_EARLY,
        )
        assert rebooked.status == "booked"

    def test_expected_price_guard_detects_fare_change(self, service):
        with pytest.raises(PriceChangedError) as exc_info:
            service.reserve(
                trip_id=4, wagon_no=2, seat_label="4A",
                from_station_id=1, to_station_id=4,
                passenger_name="Mert Can", now=NOW_EARLY,
                expected_price_tl=300.00,  # Stale quote vs 480.00 TL
            )
        assert exc_info.value.current_price_tl == 480.00

    def test_concurrent_overlapping_bookings_allow_only_one_winner(self, service):
        def attempt(idx: int):
            try:
                t = service.reserve(
                    trip_id=4, wagon_no=2, seat_label="5A",
                    from_station_id=1 + (idx % 2),  # [1,4) and [2,5) overlap on 2,3
                    to_station_id=4 + (idx % 2),
                    passenger_name=f"Concurrent User {idx}",
                    now=NOW_EARLY,
                )
                return ("OK", t.ticket_id)
            except SeatConflictError:
                return ("CONFLICT", None)

        with ThreadPoolExecutor(max_workers=8) as pool:
            outcomes = list(pool.map(attempt, range(8)))

        successes = [o for o in outcomes if o[0] == "OK"]
        conflicts = [o for o in outcomes if o[0] == "CONFLICT"]
        assert len(successes) == 1
        assert len(conflicts) == 7

    def test_concurrent_non_overlapping_bookings_both_succeed(self, service):
        intervals = [(1, 4), (4, 6), (6, 9), (9, 12)]

        def book_slice(bounds):
            return service.reserve(
                trip_id=4, wagon_no=2, seat_label="6A",
                from_station_id=bounds[0], to_station_id=bounds[1],
                passenger_name=f"Leg {bounds[0]}-{bounds[1]}",
                now=NOW_EARLY,
            )

        with ThreadPoolExecutor(max_workers=4) as pool:
            tickets = list(pool.map(book_slice, intervals))

        assert len(tickets) == 4
        assert len({t.ticket_id for t in tickets}) == 4


# ---------------------------------------------------------------------------
# 4. Flask REST API contract tests (aligned with frontend/src/api.js)
# ---------------------------------------------------------------------------

class TestFlaskApiContract:
    """Verify every HTTP/JSON endpoint consumed by frontend/src/api.js."""

    @pytest.fixture
    def client(self, service):
        app = create_app(service=service, clock=lambda: NOW_EARLY)
        app.config["TESTING"] = True
        return app.test_client()

    def test_health_and_stations(self, client):
        assert client.get("/api/health").get_json() == {"status": "ok", "storage": "in_memory"}
        resp = client.get("/api/stations")
        assert resp.status_code == 200
        stations = resp.get_json()
        assert len(stations) == 12
        assert stations[0]["id"] == 1
        assert stations[0]["station_id"] == 1
        assert stations[0]["name"] == "Gaziantep"
        assert stations[-1]["station_id"] == 12
        assert stations[-1]["name"] == "Muğla"

    def test_search_journeys_and_seat_lifecycle(self, client):
        # 1. Search Gaziantep (1) -> Adana (4) on 2026-12-20
        r_search = client.get("/api/journeys?from=1&to=4&date=2026-12-20")
        assert r_search.status_code == 200
        journeys = r_search.get_json()
        assert len(journeys) == 4  # 2 Fast + 2 Normal forward trips
        first = journeys[0]
        assert first["name"] == "F-101 · Fast"
        assert first["prices"] == {"Economy": 480.0, "Business": 864.0}
        trip_id = first["tripId"]

        # 2. Check occupied seats before booking
        r_seats_before = client.get(f"/api/seats?tripId={trip_id}&wagon=2&from=1&to=4")
        assert r_seats_before.status_code == 200
        assert r_seats_before.get_json()["occupied"] == []

        # 3. Create booking (matches frontend/src/api.js POST /api/bookings payload)
        r_book = client.post("/api/bookings", json={
            "tripId": trip_id,
            "wagon": 2,
            "seat": "2A",
            "from": 1,
            "to": 4,
            "passenger": {"name": "Serkan Yilmaz", "email": "s@example.com", "phone": "+905551112233"},
        })
        assert r_book.status_code == 201
        created = r_book.get_json()
        assert created["price"] == 480.0
        assert created["segments"] == [1, 2, 3]
        assert created["reference"].startswith("RAIL-")

        # 4. Overlapping booking returns HTTP 409 SEAT_TAKEN
        r_conflict = client.post("/api/bookings", json={
            "tripId": trip_id,
            "wagon": 2,
            "seat": "2A",
            "from": 2,
            "to": 5,
            "passenger": {"name": "Conflict User"},
        })
        assert r_conflict.status_code == 409
        assert r_conflict.get_json()["code"] == "SEAT_TAKEN"

        # 5. Boundary seat query Adana (4) -> Mersin (6) shows 2A available
        r_seats_adj = client.get(f"/api/seats?tripId={trip_id}&wagon=2&from=4&to=6")
        assert "2A" not in r_seats_adj.get_json()["occupied"]

        # 6. Cancel booking releases segments
        r_del = client.delete(f"/api/bookings/{created['ticketId']}")
        assert r_del.status_code == 200
        assert r_del.get_json()["releasedSegments"] is True

        r_seats_after = client.get(f"/api/seats?tripId={trip_id}&wagon=2&from=1&to=4")
        assert r_seats_after.get_json()["occupied"] == []

    def test_quote_endpoint_and_validation_errors(self, client):
        r_quote = client.get("/api/quote?tripId=4&seatClass=2&from=1&to=4")
        assert r_quote.status_code == 200
        q = r_quote.get_json()
        assert q["distanceKm"] == 220.0
        assert q["classMult"] == 1.8
        assert q["price"] == 864.0

        # Identical stations -> 400 VALIDATION_ERROR
        r_bad = client.get("/api/journeys?from=4&to=4&date=2026-12-20")
        assert r_bad.status_code == 400
        assert r_bad.get_json()["code"] == "VALIDATION_ERROR"

    def test_price_changed_already_cancelled_and_not_found_api(self, client):
        # Stale expectedPrice -> 409 PRICE_CHANGED
        r_drift = client.post("/api/bookings", json={
            "tripId": 4, "wagon": 2, "seat": "7A", "from": 1, "to": 4,
            "passenger": {"name": "Caner Ozturk"}, "expectedPrice": 350.0,
        })
        assert r_drift.status_code == 409
        body = r_drift.get_json()
        assert body["code"] == "PRICE_CHANGED"
        assert body["currentPrice"] == 480.0

        # Valid booking, cancel once -> 200, cancel twice -> 409 ALREADY_CANCELLED
        r_ok = client.post("/api/bookings", json={
            "tripId": 4, "wagon": 2, "seat": "7A", "from": 1, "to": 4,
            "passenger": {"name": "Caner Ozturk"}, "expectedPrice": 480.0,
        })
        assert r_ok.status_code == 201
        tid = r_ok.get_json()["ticketId"]
        assert client.delete(f"/api/bookings/{tid}").status_code == 200
        r_twice = client.delete(f"/api/bookings/{tid}")
        assert r_twice.status_code == 409
        assert r_twice.get_json()["code"] == "ALREADY_CANCELLED"

        # Non-existent ticket -> 404 NOT_FOUND
        assert client.get("/api/bookings/99999").status_code == 404

    def test_reverse_direction_mugla_to_gaziantep_api(self, client):
        # Mugla (12) -> Adana (4) on Route 2 (distance = 1175 - 220 = 955 km)
        r_rev = client.get("/api/journeys?from=12&to=4&date=2026-12-20")
        assert r_rev.status_code == 200
        journeys = r_rev.get_json()
        assert len(journeys) == 4
        assert journeys[0]["distanceKm"] == 955.0
        assert journeys[0]["fromStop"] == 1
        assert journeys[0]["toStop"] == 9
        # Fast train F-201: 40 + 955 * 2 = 1950 TL Economy
        assert journeys[0]["prices"]["Economy"] == 1950.0

    def test_docs_api_and_frontend_v2_seat_id_contract(self, client):
        # Exercises the exact endpoints consumed by frontend/src/api.js (v2)
        r_trips = client.get("/api/trips?from_station=1&to_station=4&date=2026-12-20")
        assert r_trips.status_code == 200
        assert r_trips.headers.get("Access-Control-Allow-Origin") == "*"
        trips = r_trips.get_json()
        assert len(trips) == 4
        t0 = trips[0]
        assert t0["from_stop"] == 1 and t0["to_stop"] == 4
        assert t0["distance_km"] == 220.0
        econ_cls = next(c for c in t0["classes"] if c["class_name"] == "Economy")
        assert econ_cls["price_tl"] == 480.0
        assert econ_cls["available_seats"] == 120

        # Fetch full wagon/seat map with seat_id
        r_map = client.get(f"/api/trips/{t0['trip_id']}/seats?from_stop=1&to_stop=4")
        assert r_map.status_code == 200
        seat_map = r_map.get_json()
        assert len(seat_map["wagons"]) == 4
        econ_wagon = next(w for w in seat_map["wagons"] if w["wagon_number"] == 2)
        seat_1a = next(s for s in econ_wagon["seats"] if s["seat_number"] == "1A")
        assert seat_1a["status"] == "available"

        # Book via seat_id + expected_price_tl
        r_book = client.post("/api/bookings", json={
            "trip_id": t0["trip_id"],
            "seat_id": seat_1a["seat_id"],
            "from_stop": 1,
            "to_stop": 4,
            "passenger_name": "Ada Lovelace",
            "expected_price_tl": 480.0,
        })
        assert r_book.status_code == 201
        created = r_book.get_json()
        assert created["booking_id"] >= 1
        assert created["price_tl"] == 480.0
        assert created["status"] == "booked"

        # Overlapping booking on same seat_id -> 409 SEAT_TAKEN with nested error object
        r_conf = client.post("/api/bookings", json={
            "trip_id": t0["trip_id"],
            "seat_id": seat_1a["seat_id"],
            "from_stop": 2,
            "to_stop": 5,
            "passenger_name": "Grace Hopper",
        })
        assert r_conf.status_code == 409
        assert r_conf.get_json()["error"]["code"] == "SEAT_TAKEN"

        # Verify seat map now marks 1A occupied on [1, 4) and available on [4, 6)
        map_overlap = client.get(f"/api/trips/{t0['trip_id']}/seats?from_stop=1&to_stop=4").get_json()
        w2_ov = next(w for w in map_overlap["wagons"] if w["wagon_number"] == 2)
        assert next(s for s in w2_ov["seats"] if s["seat_number"] == "1A")["status"] == "occupied"

        map_adj = client.get(f"/api/trips/{t0['trip_id']}/seats?from_stop=4&to_stop=6").get_json()
        w2_adj = next(w for w in map_adj["wagons"] if w["wagon_number"] == 2)
        assert next(s for s in w2_adj["seats"] if s["seat_number"] == "1A")["status"] == "available"

    def test_cors_preflight_and_full_demo_walkthrough(self, client, tmp_path):
        # 1. Explicit OPTIONS preflight returns 204 with CORS headers
        r_opt = client.options("/api/bookings")
        assert r_opt.status_code == 204
        assert r_opt.headers.get("Access-Control-Allow-Origin") == "*"
        assert "POST" in (r_opt.headers.get("Access-Control-Allow-Methods") or "")

        # 2. Full demo walkthrough: book [1,4), block [2,5), reuse [4,6), cancel & rebook [1,4)
        trips = client.get("/api/trips?from_station=1&to_station=4&date=2026-12-20").get_json()
        tid = trips[0]["trip_id"]
        seat_map = client.get(f"/api/trips/{tid}/seats?from_stop=1&to_stop=4").get_json()
        w2 = next(w for w in seat_map["wagons"] if w["wagon_number"] == 2)
        seat_id = next(s["seat_id"] for s in w2["seats"] if s["seat_number"] == "3A")

        b1 = client.post("/api/bookings", json={
            "trip_id": tid, "seat_id": seat_id, "from_stop": 1, "to_stop": 4,
            "passenger_name": "Demo User 1", "expected_price_tl": 480.0,
        })
        assert b1.status_code == 201
        b1_id = b1.get_json()["booking_id"]

        b_conflict = client.post("/api/bookings", json={
            "trip_id": tid, "seat_id": seat_id, "from_stop": 2, "to_stop": 5,
            "passenger_name": "Demo Overlap",
        })
        assert b_conflict.status_code == 409
        assert b_conflict.get_json()["error"]["code"] == "SEAT_TAKEN"

        b2 = client.post("/api/bookings", json={
            "trip_id": tid, "seat_id": seat_id, "from_stop": 4, "to_stop": 6,
            "passenger_name": "Demo Boundary Reuse",
        })
        assert b2.status_code == 201

        assert client.delete(f"/api/bookings/{b1_id}").status_code == 200
        b3 = client.post("/api/bookings", json={
            "trip_id": tid, "seat_id": seat_id, "from_stop": 1, "to_stop": 4,
            "passenger_name": "Demo Rebook After Cancel",
        })
        assert b3.status_code == 201

        # 3. Static frontend serving from Flask root
        (tmp_path / "index.html").write_text("<html><body>Train Demo</body></html>", encoding="utf-8")
        (tmp_path / "app.js").write_text("console.log('ok');", encoding="utf-8")
        fe_app = create_app(frontend_dir=str(tmp_path))
        fe_client = fe_app.test_client()
        r_idx = fe_client.get("/")
        assert r_idx.status_code == 200
        assert b"Train Demo" in r_idx.data
        assert fe_client.get("/app.js").status_code == 200



