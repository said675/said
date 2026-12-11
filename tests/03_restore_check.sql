-- ============================================================
-- УП 11.01 — Сверка исходной и восстановленной базы
-- ============================================================
SET search_path TO service_center, public;

SELECT 'clients'    AS t, COUNT(*) FROM clients
UNION ALL SELECT 'gadget',     COUNT(*) FROM gadget
UNION ALL SELECT 'work',       COUNT(*) FROM work
UNION ALL SELECT 'technician', COUNT(*) FROM technician
UNION ALL SELECT 'order',      COUNT(*) FROM "order"
UNION ALL SELECT 'order_line', COUNT(*) FROM order_line
ORDER BY t;