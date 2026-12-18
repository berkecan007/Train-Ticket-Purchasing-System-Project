# API Contract (v1.0 — Flask Implementation)

REST/JSON interface between the frontend (`frontend/src/api.js`) and the Flask backend (`backend/app/api.py`, owner: Serkan Yılmaz). The backend is the authoritative component for dynamic fare quoting, segment conflict validation, and reservation persistence.

## Conventions
- **Framework:** Python Flask (`backend/app/api.py`)
- **Base URL:** `http://localhost:8000/api` (configurable via `PORT` environment variable; CORS controlled by `CORS_ALLOW_ORIGIN`, defaulting to `*`)
- **Format:** JSON, UTF-8. Dates `YYYY-MM-DD`, timestamps ISO 8601.
- **Half-open intervals:** `stop_order` is 1-based (`1..12`). A journey occupies `[from_stop, to_stop)`, i.e., leg segments `from_stop … to_stop - 1`. Two bookings overlap iff `not (j1 <= i2 or j2 <= i1)`. A passenger alighting at stop `k` and another boarding at stop `k` do not conflict.
- **Two-layer dynamic pricing:**
  - Layer 1 (PostgreSQL `price_quote` parity): `F_db = round((base_fare + distance_km * price_per_km) * class_mult * occupancy_mult, 2)` using bottleneck class occupancy tiers `[0,50)→1.00`, `[50,75)→1.20`, `[75,90)→1.50`, `[90,101)→1.80`.
  - Layer 2 (Backend extensions): `f_time = 1 + 0.40 * max(0, 1 - days/30)`, `f_dem = 1 + 0.30 * min(1, N_recent / max(1, N_baseline))`, bounded inside `[F_floor, 2.50 * F_floor]` where `F_floor = (base_fare + distance_km * price_per_km) * class_mult`.
- **Error body:**
  ```json
  {
    "error": { "code": "SEAT_TAKEN", "message": "Seat 1A in wagon 2 is already occupied on segment 2 of trip 4." },
    "code": "SEAT_TAKEN"
  }
  ```

| HTTP | `code` | Meaning |
|---|---|---|
| 400 | `VALIDATION_ERROR` | Missing or invalid parameter/body field |
| 404 | `NOT_FOUND` | Trip, wagon, seat, or booking does not exist |
| 409 | `SEAT_TAKEN` | Seat overlaps an existing active booking |
| 409 | `PRICE_CHANGED` | `expected_price_tl` differs from the current fare (includes `current_price_tl`) |
| 409 | `ALREADY_CANCELLED` | Booking was already cancelled |
| 422 | `TRIP_DEPARTED` | Trip has already departed |

## Primary Endpoints (Consumed by `frontend/src/api.js`)

### `GET /api/health`
`200 OK`: `{ "status": "ok" }`

### `GET /api/stations`
Returns the 12 ordered corridor stations (Gaziantep → Muğla):
```json
[ { "id": 1, "station_id": 1, "name": "Gaziantep" } ]
```

### `GET /api/trips?from_station=1&to_station=4&date=2026-12-20`
Lists active trips operating in the requested direction (`Route 1` if `from_station < to_station`, `Route 2` if `from_station > to_station`) departing on `date`, with Economy and Business dynamic fares and non-overlapping available seat counts:
```json
[
  {
    "trip_id": 4,
    "train_name": "F-101 · Fast",
    "departure_time": "2026-12-20T08:00:00",
    "arrival_time": "2026-12-20T09:50:00",
    "from_stop": 1,
    "to_stop": 4,
    "distance_km": 220.0,
    "classes": [
      { "seat_class_id": 1, "class_name": "Economy", "price_tl": 480.0, "available_seats": 120 },
      { "seat_class_id": 2, "class_name": "Business", "price_tl": 864.0, "available_seats": 10 }
    ]
  }
]
```

### `GET /api/trips/{trip_id}/seats?from_stop=1&to_stop=4`
Informational wagon and seat map for `[from_stop, to_stop)`. Does not lock any seat:
```json
{
  "trip_id": 4, "from_stop": 1, "to_stop": 4,
  "wagons": [
    {
      "wagon_id": 13, "wagon_number": 1, "seat_class_id": 2, "class_name": "Business",
      "seats": [ { "seat_id": 391, "seat_number": "1A", "status": "available" } ]
    }
  ]
}
```
`status` is `"available"` or `"occupied"`.

### `POST /api/bookings`
Request body:
```json
{
  "trip_id": 4,
  "seat_id": 401,
  "from_stop": 1,
  "to_stop": 4,
  "passenger_name": "Ada Lovelace",
  "expected_price_tl": 480.0
}
```
`201 Created`:
```json
{
  "booking_id": 1,
  "reference": "RAIL-000001",
  "trip_id": 4,
  "seat_id": 401,
  "from_stop": 1,
  "to_stop": 4,
  "segments": [1, 2, 3],
  "passenger_name": "Ada Lovelace",
  "price_tl": 480.0,
  "status": "booked",
  "created_at": "2026-12-18T19:30:00"
}
```
Server steps executed atomically:
1. Validate fields and reject departed trips (`422 TRIP_DEPARTED`).
2. Recompute authoritative dynamic fare; if `expected_price_tl` is provided and differs, return `409 PRICE_CHANGED` with `current_price_tl`.
3. Acquire lock/transaction, re-verify segment overlap and composite `(trip_id, seat_id, segment_no)` uniqueness; on conflict, roll back and return `409 SEAT_TAKEN`.
4. Commit the ticket and one segment record per leg in `[from_stop, to_stop)`.

### `GET /api/bookings/{booking_id}`
`200 OK` returns the stored booking record, or `404 NOT_FOUND`.

### `DELETE /api/bookings/{booking_id}`
Atomically marks `status = "cancelled"` and deletes all segment rows so the physical seat becomes available again. Returns `200 OK` (`{ "booking_id": 1, "status": "cancelled", "released_segments": true }`), `404 NOT_FOUND`, or `409 ALREADY_CANCELLED`.

## Additional Helper Endpoints
- `GET /api/quote?tripId=4&seatClass=2&from=1&to=4`: Returns full two-layer pricing breakdown (`distanceKm`, `occupancyPct`, `occupancyMult`, `dbPriceTl`, `timeFactor`, `demandFactor`, `floorTl`, `capTl`, `price`).
- `GET /api/journeys?from=1&to=4&date=2026-12-20` and `GET /api/seats?tripId=4&wagon=2&from=1&to=4`: Compact camelCase views for lightweight clients and unit tests.

## Notes & Scope
- `backend/app/reservation_pricing.py` currently uses `InMemoryTrainRepository` (mirroring `train_db` tables, seed data, and `(trip_id, seat_id, segment_no)` PK constraints) for fast offline verification via `pytest`. Wiring a live PostgreSQL `psycopg` adapter is the next integration step.
- Email and phone are validated in the frontend UI; `tickets` currently stores `passenger_name`.
- Authentication and payment processing are out of scope.
