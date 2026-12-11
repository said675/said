-- ============================================================
-- УП 11.01 — Проверка прав под ролью
-- Запускать под erkaev_operator и erkaev_observer
-- ============================================================

-- Разрешено обеим ролям: SELECT
SELECT COUNT(*) AS clients_cnt FROM service_center.clients;
SELECT COUNT(*) AS orders_cnt  FROM service_center."order";

-- Разрешено operator, запрещено observer: INSERT в order
INSERT INTO service_center."order" (gadget_id, tech_id, received_on)
VALUES (1, 1, CURRENT_DATE);

-- Запрещено observer, разрешено operator: UPDATE order_line
UPDATE service_center.order_line SET amount = 1 WHERE id = 1;

-- Запрещено обеим: DELETE
DELETE FROM service_center."order" WHERE id = 1;

-- Запрещено обеим: DDL
DROP TABLE service_center.work;