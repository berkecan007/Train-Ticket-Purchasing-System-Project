"""Tek giriş noktası: UI (frontend/src) + REST API + PostgreSQL.

Çalıştırma: gunicorn "app.server:build_app()"
"""

from __future__ import annotations

import os
from pathlib import Path

import psycopg
from flask import Flask, jsonify, send_from_directory
from psycopg_pool import ConnectionPool, PoolTimeout

from .api import create_app
from .postgres_repository import PostgresTrainRepository
from .reservation_pricing import ReservationService

FRONTEND_DIR = Path(__file__).resolve().parents[2] / "frontend" / "src"


def _error(code: str, message: str, status: int):
    return jsonify({"error": {"code": code, "message": message}, "code": code}), status


def build_app(database_url: str | None = None, clock=None) -> Flask:
    pool = ConnectionPool(database_url or os.environ["DATABASE_URL"],
                          min_size=1, max_size=10, timeout=5, open=True)
    app = create_app(ReservationService(PostgresTrainRepository(pool)), clock=clock)
    app.extensions["db_pool"] = pool

    @app.errorhandler(psycopg.OperationalError)
    @app.errorhandler(PoolTimeout)
    def db_unavailable(_exc):
        return _error("DB_UNAVAILABLE", "Database is unavailable.", 503)

    @app.errorhandler(psycopg.DataError)
    def bad_data(_exc):
        return _error("VALIDATION_ERROR", "A field value is too long or out of range.", 400)

    @app.get("/")
    def index():
        return send_from_directory(FRONTEND_DIR, "index.html")

    @app.get("/<path:filename>")
    def assets(filename: str):
        return send_from_directory(FRONTEND_DIR, filename)

    return app
