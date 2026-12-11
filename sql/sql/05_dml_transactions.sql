-- ============================================================
-- УП 11.01 — Транзакции D01–D04
-- ============================================================
SET search_path TO service_center, public;

-- D01: создать заказ с позициями (COMMIT)
BEGIN;
INSERT INTO "order" (gadget_id, tech_id, received_on, due_on)
VALUES (1, 2, CURRENT_DATE, CURRENT_DATE + 5)
RETURNING id \gset new_order_
INSERT INTO order_line (order_id, work_id, amount, charged_rate)
VALUES (:new_order_id, 1, 1, 500.00),
       (:new_order_id, 3, 1, 1200.00);
COMMIT;

-- D02: завершить заказ
BEGIN;
UPDATE "order" SET finished_on = CURRENT_DATE
WHERE id = :new_order_id;
COMMIT;

-- D03: удалить тестовую запись
BEGIN;
DELETE FROM "order" WHERE id = :new_order_id;
COMMIT;

-- D04: отмена изменения (ROLLBACK)
BEGIN;
UPDATE clients SET email = 'temp@example.com' WHERE id = 1;
ROLLBACK;