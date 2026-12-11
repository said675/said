-- ============================================================
-- УП 11.01 — Негативные проверки ограничений
-- Каждая команда должна завершиться ошибкой, данные не меняются
-- ============================================================
SET search_path TO service_center, public;

-- A03: дубль телефона
INSERT INTO clients (name, contact_phone) VALUES ('X', '+79001112233');

-- A04: gadget с несуществующим клиентом
INSERT INTO gadget (kind, unit_serial, client_id) VALUES ('X', 'SN-X', 9999);

-- A07: позиция заказа с amount = 0
INSERT INTO order_line (order_id, work_id, amount, charged_rate) VALUES (1, 1, 0, 100);

-- A08: дубль unit_serial
INSERT INTO gadget (kind, unit_serial, client_id) VALUES ('Y', 'SN-SAM-001', 1);

-- A09: работа с отрицательной расценкой
INSERT INTO work (title, rate) VALUES ('Невалид', -100);