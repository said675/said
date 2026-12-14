SET search_path TO service_center, public;

INSERT INTO gadget (kind, maker, mark, unit_serial, client_id)
SELECT 'Смартфон', 'Generic', 'Model X', 'SN-B' || i, (i % 20) + 1
FROM generate_series(1, 3000) i;

CREATE TEMP TABLE new_orders AS
INSERT INTO "order" (gadget_id, tech_id, received_on, status)
SELECT (i % 3000) + 31, (i % 5) + 1, DATE '2026-01-01' + (i % 300), 'completed'
FROM generate_series(1, 10000) i
RETURNING id;

INSERT INTO order_line (order_id, work_id, amount, charged_rate)
SELECT o.id, (o.id % 10) + 1, 1, 1000.00
FROM new_orders o
CROSS JOIN generate_series(1, 2);