SET search_path TO service_center, public;

EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, g.unit_serial, t.full_name, o.received_on
FROM "order" o
JOIN gadget g ON g.id = o.gadget_id
JOIN technician t ON t.id = o.tech_id
WHERE o.status IN ('accepted','in_progress')
  AND o.received_on BETWEEN '2026-01-01' AND '2026-06-30';

EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, SUM(ol.amount * ol.charged_rate) AS total
FROM "order" o
JOIN order_line ol ON ol.order_id = o.id
WHERE o.received_on BETWEEN '2026-01-01' AND '2026-06-30'
GROUP BY o.id
HAVING SUM(ol.amount * ol.charged_rate) > 3000;