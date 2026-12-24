"""Flask REST API aligned with docs/api.md, frontend/src/api.js, and train_db.

Endpoints (docs/api.md + frontend/src/api.js primary contract):
  GET    /api/health
  GET    /api/stations
  GET    /api/trips?from_station=<id>&to_station=<id>&date=YYYY-MM-DD
  GET    /api/trips/<trip_id>/seats?from_stop=<n>&to_stop=<n>
  POST   /api/bookings
  GET    /api/bookings/<booking_id>
  DELETE /api/bookings/<booking_id>

Additional / compatibility endpoints:
  GET    /api/journeys?from=<id>&to=<id>&date=YYYY-MM-DD
  GET    /api/seats?tripId=<id>&wagon=<wagon_no>&from=<id>&to=<id>
  GET    /api/quote?tripId=<id>&seatClass=<1|2>&from=<id>&to=<id>
"""

from __future__ import annotations
import math
import os
from datetime import datetime, timedelta
import hmac
from typing import Callable, Optional

from flask import Flask, jsonify, request

from .reservation_pricing import (
    InMemoryTrainRepository,
    PriceChangedError,
    NotFoundError,
    ReservationError,
    ReservationService,
    TripDepartedError,
    ValidationError,
    interval_segments,
    resolve_route_and_stops,
    route_distance_km,
    validate_stop_interval,
)


def _parse_int(raw: object, field_name: str) -> int:
    if raw is None or raw == "":
        raise ValidationError(f"Missing required integer field: {field_name}.")
    if isinstance(raw, bool):
        raise ValidationError(f"Invalid integer for {field_name}: {raw!r}.")
    try:
        return int(raw)
    except (TypeError, ValueError) as exc:
        raise ValidationError(f"Invalid integer for {field_name}: {raw!r}.") from exc


def _parse_float(raw: object, field_name: str, *, allow_none: bool = False) -> Optional[float]:
    if raw is None or raw == "":
        if allow_none:
            return None
        raise ValidationError(f"Missing required number field: {field_name}.")
    if isinstance(raw, bool):
        raise ValidationError(f"Invalid number for {field_name}: {raw!r}.")
    try:
        value = float(raw)
    except (TypeError, ValueError) as exc:
        raise ValidationError(f"Invalid number for {field_name}: {raw!r}.") from exc
    if not math.isfinite(value) or value < 0:
        raise ValidationError(f"Invalid number for {field_name}: {raw!r}.")
    return value

def _validate_date(date_str: str) -> str:
    cleaned = (date_str or "").strip()
    if not cleaned:
        raise ValidationError("Missing required query parameter: date (YYYY-MM-DD).")
    try:
        datetime.strptime(cleaned, "%Y-%m-%d")
    except ValueError as exc:
        raise ValidationError("Invalid date format; expected YYYY-MM-DD.") from exc
    return cleaned


def create_app(
    service: Optional[ReservationService] = None,
    clock: Optional[Callable[[], datetime]] = None,
) -> Flask:
    """Create and configure the Flask application instance."""
    app = Flask(__name__)
    svc = service or ReservationService(InMemoryTrainRepository())
    now_fn = clock or datetime.now
    cors_origin = os.environ.get("CORS_ALLOW_ORIGIN", "*")
    def _verify_booking_token(ticket) -> None:
        supplied = (
            request.headers.get("X-Booking-Token")
            or request.args.get("token")
            or ""
        ).strip()
        expected = getattr(ticket, "booking_token", None) or ""
        if not expected or not supplied or not hmac.compare_digest(supplied, expected):
            raise NotFoundError("Booking not found.")

    @app.after_request
    def add_cors_headers(response):
        response.headers["Access-Control-Allow-Origin"] = cors_origin
        response.headers["Access-Control-Allow-Headers"] = "Content-Type, X-Booking-Token"
        response.headers["Access-Control-Allow-Methods"] = "GET, POST, DELETE, OPTIONS"
        return response

    @app.errorhandler(ReservationError)
    def handle_domain_error(err: ReservationError):
        err_obj = {"code": err.code, "message": str(err)}
        if isinstance(err, PriceChangedError):
            err_obj["current_price_tl"] = err.current_price_tl
        payload = {"error": err_obj, "code": err.code}
        if isinstance(err, PriceChangedError):
            payload["currentPrice"] = err.current_price_tl
        return jsonify(payload), err.http_status

    @app.get("/api/health")
    def health():
        return jsonify({"status": "ok"}), 200

    @app.get("/api/stations")
    def stations():
        return jsonify(svc.repo.get_stations()), 200

    # --- Primary docs/api.md & frontend/src/api.js endpoints ---

    @app.get("/api/trips")
    def trips():
        from_id = _parse_int(request.args.get("from_station"), "from_station")
        to_id = _parse_int(request.args.get("to_station"), "to_station")
        travel_date = _validate_date(request.args.get("date") or "")
        results = svc.search_trips(from_id, to_id, travel_date, now=now_fn())
        return jsonify(results), 200

    @app.get("/api/trips/<int:trip_id>/seats")
    def trip_seats(trip_id: int):
        from_stop = _parse_int(request.args.get("from_stop"), "from_stop")
        to_stop = _parse_int(request.args.get("to_stop"), "to_stop")
        validate_stop_interval(from_stop, to_stop)
        trip = svc.repo.get_trip(trip_id)

        wagons_payload = []
        for wagon in svc.repo.list_wagons_for_train(trip.train_id):
            sc = svc.repo.get_seat_class(wagon.seat_class_id)
            occupied = set(svc.repo.get_occupied_seats(trip_id, wagon.wagon_no, from_stop, to_stop))
            seats_list = []
            for r in range(1, wagon.rows + 1):
                for c in wagon.cols:
                    label = f"{r}{c}"
                    seats_list.append({
                        "seat_id": svc.repo.get_seat_id(trip.train_id, wagon.wagon_no, label),
                        "seat_number": label,
                        "status": "occupied" if label in occupied else "available",
                    })
            wagons_payload.append({
                "wagon_id": wagon.wagon_id,
                "wagon_number": wagon.wagon_no,
                "seat_class_id": wagon.seat_class_id,
                "class_name": sc.name,
                "seats": seats_list,
            })
        return jsonify({
            "trip_id": trip_id,
            "from_stop": from_stop,
            "to_stop": to_stop,
            "wagons": wagons_payload,
        }), 200

    # --- Additional / compatibility endpoints ---

    @app.get("/api/journeys")
    def journeys():
        from_id = _parse_int(request.args.get("from"), "from")
        to_id = _parse_int(request.args.get("to"), "to")
        travel_date = _validate_date(request.args.get("date") or "")
        data = svc.search_journeys(from_id, to_id, travel_date, now=now_fn())
        return jsonify(data), 200

    @app.get("/api/seats")
    def seats():
        trip_id = _parse_int(request.args.get("tripId"), "tripId")
        wagon_no = _parse_int(request.args.get("wagon"), "wagon")
        from_id = _parse_int(request.args.get("from"), "from")
        to_id = _parse_int(request.args.get("to"), "to")
        occupied = svc.get_occupied_seats(trip_id, wagon_no, from_id, to_id)
        return jsonify({"occupied": occupied}), 200

    @app.get("/api/quote")
    def quote():
        trip_id = _parse_int(request.args.get("tripId"), "tripId")
        seat_class_id = _parse_int(request.args.get("seatClass"), "seatClass")
        from_id = _parse_int(request.args.get("from"), "from")
        to_id = _parse_int(request.args.get("to"), "to")
        route_id, from_stop, to_stop = resolve_route_and_stops(from_id, to_id)
        trip = svc.repo.get_trip(trip_id)
        if trip.route_id != route_id:
            raise ValidationError(
                f"Trip {trip_id} operates on route {trip.route_id}, not route {route_id}."
            )
        q = svc.quote_fare(trip_id, seat_class_id, from_stop, to_stop, now=now_fn())
        return jsonify({
            "tripId": q.trip_id,
            "seatClassId": q.seat_class_id,
            "seatClassName": q.seat_class_name,
            "fromStop": q.from_stop,
            "toStop": q.to_stop,
            "distanceKm": q.distance_km,
            "baseFareTl": q.base_fare_tl,
            "perKmTl": q.per_km_tl,
            "classMult": q.class_mult,
            "occupancyPct": q.occupancy_pct,
            "occupancyMult": q.occupancy_mult,
            "dbPriceTl": q.db_price_tl,
            "timeFactor": q.time_factor,
            "demandFactor": q.demand_factor,
            "floorTl": q.floor_tl,
            "capTl": q.cap_tl,
            "price": q.final_price_tl,
        }), 200

    # --- Booking lifecycle endpoints (supports both docs/api.md & camelCase payloads) ---

    @app.post("/api/bookings")
    def create_booking():
        body = request.get_json(silent=True)
        if not isinstance(body, dict):
            raise ValidationError("Request body must be a JSON object.")

        current_time = now_fn()

        if "seat_id" in body or "trip_id" in body:
            # Primary docs/api.md + frontend/src/api.js payload
            trip_id = _parse_int(body.get("trip_id"), "trip_id")
            seat_id = _parse_int(body.get("seat_id"), "seat_id")
            from_stop = _parse_int(body.get("from_stop"), "from_stop")
            to_stop = _parse_int(body.get("to_stop"), "to_stop")
            passenger_name = str(body.get("passenger_name") or "").strip()
            expected_price_tl = _parse_float(
                body.get("expected_price_tl"),
                "expected_price_tl",
                allow_none=True,
            )
            ticket = svc.reserve_by_seat_id(
                trip_id=trip_id,
                seat_id=seat_id,
                from_stop=from_stop,
                to_stop=to_stop,
                passenger_name=passenger_name,
                now=current_time,
                expected_price_tl=expected_price_tl,
            )
            resolved_seat_id = seat_id
        else:
            # Compatibility camelCase payload

            trip_id = _parse_int(body.get("tripId"), "tripId")
            wagon_no = _parse_int(body.get("wagon"), "wagon")
            from_id = _parse_int(body.get("from"), "from")
            to_id = _parse_int(body.get("to"), "to")
            seat_label = str(body.get("seat") or "").strip().upper()
            if not seat_label:
                raise ValidationError("Missing required field: seat.")

            passenger = body.get("passenger")
            if isinstance(passenger, dict):
                passenger_name = str(passenger.get("name") or "").strip()
            else:
                passenger_name = str(body.get("passengerName") or "").strip()

            expected_price_val = _parse_float(
                body.get("expectedPrice"),
                "expectedPrice",
                allow_none=True,
            )
            ticket = svc.reserve(
                trip_id=trip_id,
                wagon_no=wagon_no,
                seat_label=seat_label,
                from_station_id=from_id,
                to_station_id=to_id,
                passenger_name=passenger_name,
                now=current_time,
                expected_price_tl=expected_price_val,
            )
            trip = svc.repo.get_trip(ticket.trip_id)
            resolved_seat_id = svc.repo.get_seat_id(trip.train_id, ticket.wagon_no, ticket.seat_label)

        return jsonify({
            "booking_id": ticket.ticket_id,
            "ticketId": ticket.ticket_id,
            "reference": ticket.reference,
            "trip_id": ticket.trip_id,
            "tripId": ticket.trip_id,
            "seat_id": resolved_seat_id,
            "wagon": ticket.wagon_no,
            "seat": ticket.seat_label,
            "from_stop": ticket.from_stop_order,
            "to_stop": ticket.to_stop_order,
            "fromStop": ticket.from_stop_order,
            "toStop": ticket.to_stop_order,
            "segments": list(interval_segments(ticket.from_stop_order, ticket.to_stop_order)),
            "passenger_name": ticket.passenger_name,
            "passengerName": ticket.passenger_name,
            "price_tl": ticket.price_tl,
            "price": ticket.price_tl,
            "status": ticket.status,
            "created_at": ticket.created_at.isoformat(timespec="seconds"),
            "createdAt": ticket.created_at.isoformat(timespec="seconds"),
            "booking_token": ticket.booking_token,
            "bookingToken": ticket.booking_token,
        }), 201

    @app.get("/api/bookings/<int:ticket_id>")
    def get_booking(ticket_id: int):
        ticket = svc.repo.get_ticket(ticket_id)
        _verify_booking_token(ticket)
        trip = svc.repo.get_trip(ticket.trip_id)
        seat_id = svc.repo.get_seat_id(trip.train_id, ticket.wagon_no, ticket.seat_label)
        return jsonify({
            "booking_id": ticket.ticket_id,
            "ticketId": ticket.ticket_id,
            "reference": ticket.reference,
            "trip_id": ticket.trip_id,
            "seat_id": seat_id,
            "wagon": ticket.wagon_no,
            "seat": ticket.seat_label,
            "from_stop": ticket.from_stop_order,
            "to_stop": ticket.to_stop_order,
            "passenger_name": ticket.passenger_name,
            "price_tl": ticket.price_tl,
            "price": ticket.price_tl,
            "status": ticket.status,
            "created_at": ticket.created_at.isoformat(timespec="seconds"),
        }), 200

    @app.delete("/api/bookings/<int:ticket_id>")
    def delete_booking(ticket_id: int):
        ticket = svc.repo.get_ticket(ticket_id)
        _verify_booking_token(ticket)
        ticket = svc.cancel(ticket_id)
        return jsonify({
            "booking_id": ticket.ticket_id,
            "ticketId": ticket.ticket_id,
            "reference": ticket.reference,
            "status": ticket.status,
            "released_segments": True,
            "releasedSegments": True,
        }), 200

    return app


app = create_app()


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8000"))
    app.run(host="127.0.0.1", port=port, debug=True)
