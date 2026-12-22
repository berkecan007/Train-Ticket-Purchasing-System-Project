# Backend — Reservation Logic, Dynamic Pricing & Flask REST API

Owner: **Serkan Yılmaz (2024555455)** — CEN317 Engineering Design Project.

## Structure
- `app/reservation_pricing.py`: Reservation business logic (`ReservationService`), half-open segment overlap control (`segments_overlap`), two-layer dynamic pricing (`apply_dynamic_pricing`), and thread-safe `InMemoryTrainRepository` mirror of `train_db` (rolling 14-day schedule).
- `app/postgres_repo.py`: Live PostgreSQL 18 repository (`PostgresTrainRepository`) invoking `public.price_quote(...)`, inserting `tickets` + `ticket_segments` atomically, mapping SQLSTATE `23505` (`ticket_segments_pkey`) to `409 SEAT_TAKEN`, and releasing segments on cancellation.
- `app/api.py`: Flask HTTP/JSON API (port `8000`, CORS + `OPTIONS` preflight) aligned with `docs/api.md` and `frontend/src/api.js`. Automatically serves `../frontend/src/index.html` at `http://localhost:8000/` for single-command full-stack demos.
- `tests/test_reservation_pricing.py`: Unit, concurrency, CORS, static UI serving, and Flask API contract tests.
- `tests/test_postgres_repo.py`: Unit tests for `PostgresTrainRepository` SQL/transaction behavior + optional live PostgreSQL verification when `DATABASE_URL` is set.

## Quickstart

### 1. Install Dependencies
```bash
cd backend
pip install -r requirements.txt
```

### 2. Run Full Stack with Live PostgreSQL 18 (`train_db`)
> **Note for Demo Day:** `database/seeds/001_seed_data.sql` seeds trips in November 2026. Before running a live demo on December 25+, make sure `train_db.trips` contains upcoming dates for `CURRENT_DATE` onward.

```powershell
$env:DATABASE_URL = "postgresql://postgres:YOUR_PASSWORD@localhost:5432/train_db"
python -m app.api
```
Then open **`http://localhost:8000`** in your browser (`GET /api/health` returns `{"status": "ok", "storage": "postgresql"}`).

### 3. Run Standalone Demo Mode (No PostgreSQL Required)
```powershell
python -m app.api
```
Then open **`http://localhost:8000`** (`GET /api/health` returns `{"status": "ok", "storage": "in_memory"}`, seeded dynamically for today + 13 upcoming days).

## Running Automated Tests
```bash
cd backend
pytest -v
```
