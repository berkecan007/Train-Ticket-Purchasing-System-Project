# Backend

Python service for fare quoting and seat reservation. Owner: Serkan Yılmaz.

## Planned layout
- `app/reservation_pricing.py`: `quote_fare`, `reserve`, `segments_overlap`
- `tests/`: pytest tests (pricing, overlap, concurrency)

## Database contract
- Tables: `tickets` and `ticket_segments`. One ticket occupies one segment row per leg in `[from_stop_order, to_stop_order)`.
- Stop order starts at 1.
- Insert the ticket and its segments in the same transaction. The primary key `(trip_id, seat_id, segment_no)` rejects overlapping bookings.
- Cancelling must also remove the segment rows so the seat is freed.
- `price_quote(p_trip_id, p_seat_class_id, p_from_stop, p_to_stop)` is the existing SQL fare function.