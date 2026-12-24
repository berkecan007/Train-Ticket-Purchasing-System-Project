-- 001 seed'indeki seferler sabit tarihli (2026-11-12'den itibaren) ve geçmişte kaldı.
-- İlk günün tarifesini bugünden itibaren 14 güne kopyalar. Tekrar çalıştırılabilir.
INSERT INTO public.trips (train_id, route_id, departure_time)
SELECT b.train_id, b.route_id, (CURRENT_DATE + d) + b.departure_time::time
FROM public.trips b
CROSS JOIN generate_series(0, 13) AS d
WHERE b.departure_time::date = (SELECT min(departure_time)::date FROM public.trips)
  AND NOT EXISTS (
      SELECT 1 FROM public.trips x
      WHERE x.train_id = b.train_id
        AND x.departure_time = (CURRENT_DATE + d) + b.departure_time::time);
