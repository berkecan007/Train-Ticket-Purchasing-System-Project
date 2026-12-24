ALTER TABLE public.tickets
    ADD COLUMN IF NOT EXISTS booking_token TEXT;

CREATE INDEX IF NOT EXISTS idx_tickets_booking_token
    ON public.tickets (booking_token);
