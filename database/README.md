# Database

PostgreSQL schema for the Train Ticket Purchasing System.

## Contents
- `migrations/001_schema.sql`: tables and stored functions

## Tables
stations, routes, route_stops, train_types, trains, wagons, seat_classes, seats, trips, tickets, ticket_segments, occupancy_tiers

## Functions
- `class_occupancy_pct`: bottleneck occupancy per class
- `price_quote`: dynamic fare calculation

## Notes
- Network: 12 stations, 1,175 km (Gaziantep to Muğla)
- Train: 1 Business wagon (10 seats) + 3 Economy wagons (40 seats each)

## Seeds
- `seeds/001_seed_data.sql`: reference data (12 stations, 2 routes, 24 route stops, 2 train types, 8 trains, 32 wagons, 1040 seats, 56 trips, seat classes, occupancy tiers). Tickets are intentionally empty.

## Setup (local PostgreSQL)