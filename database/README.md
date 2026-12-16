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