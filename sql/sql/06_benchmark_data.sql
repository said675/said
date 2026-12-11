-- ============================================================
-- УП 11.01 — Нагрузочный набор
-- +2 000 клиентов, +3 000 устройств, +10 000 заказов, ~20 000 позиций
-- ============================================================
SET search_path TO service_center, public;

INSERT INTO clients (name, contact_phone, email)
SELECT 'Клиент ' || i, '+7911' || lpad(i::text, 7, '0'), 'c' || i || '@example.com'
FROM generate_series(1, 2000) i;

INSERT INTO gadget (kind, maker, mark, unit_serial, client_id)
SELECT 'Смартфон', 'Maker', 'Mark', 'SN-B' || lpad(i::text, 6, '0'), (i % 2000) + 1
FROM generate_series(1, 3000) i;

INSERT INTO "order" (gadget_id, tech_id, received_on, due_on, finished_on)
SELECT (i % 3000) + 1, (i % 3) + 1,
       DATE '2025-01-01' + (i % 300),
       DATE '2025-01-01' + (i % 300) + 7,
       CASE WHEN i % 4 = 0 THEN DATE '2025-01-01' + (i % 300) + 3 ELSE NULL END
FROM generate_series(1, 10000) i;

INSERT INTO order_line (order_id, work_id, amount, charged_rate)
SELECT (i % 10000) + 1, (i % 4) + 1, 1, 500.00
FROM generate_series(1, 20000) i;