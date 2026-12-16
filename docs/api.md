# API contract (draft v0.1)

REST/JSON interface between the frontend and the backend. The backend is the only component that talks to PostgreSQL. The final availability and price decision is always made by the backend.

## Conventions
- Base URL: `http://localhost:8000/api` (configurable in the frontend)
- JSON, UTF-8. Dates `YYYY-MM-DD`, timestamps ISO 8601.
- `stop_order` is 1-based. A journey occupies the half-open interval `[from_stop, to_stop)`, i.e. the legs `from_stop … to_stop-1`. A passenger alighting at stop k and a passenger boarding at stop k do not conflict.
- Money is `price_tl` (Turkish lira, 2 decimals). Only the backend calculates prices.
- Error body:
  ```json
  { "error": { "code": "SEAT_TAKEN", "message": "Seat is no longer available for this journey." } }
  ```

| HTTP | code | Meaning |
|---|---|---|
| 400 | `VALIDATION_ERROR` | Missing or invalid field |
| 404 | `NOT_FOUND` | Trip, seat or booking does not exist |
| 409 | `SEAT_TAKEN` | The seat overlaps an existing booking |
| 409 | `PRICE_CHANGED` | `expected_price_tl` differs from the current price |
| 409 | `ALREADY_CANCELLED` | Booking was already cancelled |
| 422 | `TRIP_DEPARTED` | The trip has already departed |

## Endpoints

### `GET /health`
`200` `{ "status": "ok" }`

### `GET /stations`
```json
[ { "station_id": 1, "name": "Gaziantep" } ]
```

### `GET /trips?from_station=1&to_station=4&date=2026-12-20`
Trips whose route visits `from_station` before `to_station`, departing on `date`.
```json
[
  {
    "trip_id": 12,
    "train_name": "Train 1",
    "departure_time": "2026-12-20T08:00:00",
    "arrival_time": null,
    "from_stop": 1,
    "to_stop": 4,
    "distance_km": 400.0,
    "classes": [
      { "seat_class_id": 1, "class_name": "Economy", "price_tl": 840.00, "available_seats": 100 }
    ]
  }
]
```
`arrival_time` stays `null` until the schema stores stop times.

### `GET /trips/{trip_id}/seats?from_stop=1&to_stop=4`
Seat states for the requested interval. Informational only, it does not reserve anything.
```json
{
  "trip_id": 12, "from_stop": 1, "to_stop": 4,
  "wagons": [
    {
      "wagon_id": 1, "wagon_number": 1, "seat_class_id": 2, "class_name": "Business",
      "seats": [ { "seat_id": 1, "seat_number": "1A", "status": "available" } ]
    }
  ]
}
```
`status` is `available` or `occupied`.

### `POST /bookings`
Request:
```json
{
  "trip_id": 12, "seat_id": 57, "from_stop": 1, "to_stop": 4,
  "passenger_name": "Ada Lovelace",
  "expected_price_tl": 840.00
}
```
`201` response:
```json
{
  "booking_id": 101, "trip_id": 12, "seat_id": 57, "from_stop": 1, "to_stop": 4,
  "passenger_name": "Ada Lovelace", "price_tl": 840.00,
  "status": "booked", "created_at": "2026-12-16T15:00:00"
}
```
Server steps, in one transaction:
1. Validate input, reject departed trips (`422`).
2. Recompute the fare with `price_quote`. If `expected_price_tl` is given and differs, return `409 PRICE_CHANGED` with the current price.
3. Insert the `tickets` row and one `ticket_segments` row per leg of `[from_stop, to_stop)`.
4. A primary key violation on `(trip_id, seat_id, segment_no)` means an overlap: roll back and return `409 SEAT_TAKEN`.

### `GET /bookings/{booking_id}`
`200` same body as the `POST` response, or `404`.

### `DELETE /bookings/{booking_id}`
Sets `status` to `cancelled` and deletes the booking's `ticket_segments` rows so the seat becomes free again. `200` returns the booking with `"status": "cancelled"`. `409 ALREADY_CANCELLED` if repeated.

## Open items
- Email and phone are collected by the UI but the schema only stores `passenger_name`.
- Fare formula: currently the SQL function `price_quote`. A single source of truth is still to be agreed.
- Authentication and payment are out of scope.
- CORS allowed origins are configured through an environment variable.