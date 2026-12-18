# Backend — Reservation Logic, Dynamic Pricing & Flask REST API

Owner: **Serkan Yılmaz (2024555455)** — CEN317 Engineering Design Project.

## Structure
- `app/reservation_pricing.py`: Reservation business logic (`ReservationService`), half-open segment overlap control (`segments_overlap`), dynamic pricing layer aligned with PostgreSQL `price_quote` (`apply_dynamic_pricing`), and thread-safe in-memory repository mirror (`InMemoryTrainRepository`) of `train_db`.
- `app/api.py`: Flask HTTP/JSON API aligned with `frontend/src/api.js` (`/api/health`, `/api/stations`, `/api/journeys`, `/api/seats`, `/api/quote`, `POST /api/bookings`, `GET /api/bookings/<id>`, `DELETE /api/bookings/<id>`).
- `tests/test_reservation_pricing.py`: Automated `pytest` suite covering segment overlap, Gaziantep–Muğla distances, PostgreSQL `price_quote` parity, `f_time`/`f_dem`/clamp dynamic pricing, cancellation release, multi-threaded concurrency, and Flask API endpoints.

## Running Tests
```bash
cd backend
pytest -v
```
