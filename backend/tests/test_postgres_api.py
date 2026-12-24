"""Gerçek PostgreSQL entegrasyon testleri. TEST_DATABASE_URL yoksa atlanır.

DİKKAT: tickets tablosunu boşaltır; yalnızca test veritabanı kullanın.
"""
import os
from concurrent.futures import ThreadPoolExecutor
from datetime import date, timedelta

import pytest

URL = os.environ.get("TEST_DATABASE_URL")
pytestmark = pytest.mark.skipif(not URL, reason="TEST_DATABASE_URL not set")

TOMORROW = (date.today() + timedelta(days=1)).isoformat()


@pytest.fixture()
def app():
    from app.server import build_app
    application = build_app(URL)
    pool = application.extensions["db_pool"]
    with pool.connection() as conn:
        conn.execute("TRUNCATE tickets, ticket_segments")
    yield application
    pool.close()


def _trip(client):
    return client.get(f"/api/trips?from_station=1&to_station=4&date={TOMORROW}").get_json()[0]


def _seat(client, trip_id):
    data = client.get(f"/api/trips/{trip_id}/seats?from_stop=1&to_stop=4").get_json()
    return data["wagons"][0]["seats"][0]["seat_id"]


def _book(client, trip_id, seat_id, a, b):
    return client.post("/api/bookings", json={
        "trip_id": trip_id, "seat_id": seat_id,
        "from_stop": a, "to_stop": b, "passenger_name": "Ada Lovelace"})


def test_lifecycle_and_segment_reuse(app):
    c = app.test_client()
    trip_id = _trip(c)["trip_id"]
    seat_id = _seat(c, trip_id)
    first = _book(c, trip_id, seat_id, 1, 4)
    assert first.status_code == 201
    data = first.get_json()
    token = data["booking_token"]
    assert token

    assert _book(c, trip_id, seat_id, 3, 6).status_code == 409
    assert _book(c, trip_id, seat_id, 4, 6).status_code == 201  # sınır durağı

    booking = f"/api/bookings/{data['booking_id']}"
    # Token olmadan okuma/iptal engellenmeli (IDOR koruması)
    assert c.get(booking).status_code == 404
    assert c.delete(booking).status_code == 404
    # Doğru token ile çalışmalı
    headers = {"X-Booking-Token": token}
    assert c.get(booking, headers=headers).status_code == 200
    assert c.delete(booking, headers=headers).status_code == 200
    assert c.delete(booking, headers=headers).status_code == 409
    assert _book(c, trip_id, seat_id, 1, 4).status_code == 201

def test_concurrent_booking_has_single_winner(app):
    c = app.test_client()
    trip_id = _trip(c)["trip_id"]
    seat_id = _seat(c, trip_id)
    with ThreadPoolExecutor(8) as ex:
        codes = list(ex.map(
            lambda _: _book(app.test_client(), trip_id, seat_id, 1, 4).status_code, range(8)))
    assert sorted(codes) == [201] + [409] * 7


def test_ui_is_served(app):
    c = app.test_client()
    assert c.get("/").status_code == 200
    assert c.get("/app.js").status_code == 200
    assert c.get("/api/health").get_json() == {"status": "ok"}
