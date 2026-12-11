-- ============================================================
-- УП 11.01 — EXPLAIN (ANALYZE, BUFFERS) для плана №1 и №2
-- ============================================================
SET search_path TO service_center, public;

-- План №1: активные заказы за период
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, g.unit_serial, t.full_name, o.received_on
FROM "order" o
JOIN gadget g     ON g.id = o.gadget_id
JOIN technician t ON t.id = o.tech_id
WHERE o.finished_on IS NULL
  AND o.received_on BETWEEN '2025-01-01' AND '2025-06-30';

-- План №2: заказы с суммой больше 3000 за период
EXPLAIN (ANALYZE, BUFFERS)
SELECT o.id, SUM(ol.amount * ol.charged_rate) AS total
FROM "order" o JOIN order_line ol ON ol.order_id = o.id
WHERE o.received_on BETWEEN '2025-01-01' AND '2025-06-30'
GROUP BY o.id
HAVING SUM(ol.amount * ol.charged_rate) > 3000;