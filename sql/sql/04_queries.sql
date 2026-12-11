-- ============================================================
-- УП 11.01 — Запросы Q01–Q10
-- ============================================================
SET search_path TO service_center, public;

-- Q01: активные (незавершённые) заказы за период
SELECT o.id, g.unit_serial, t.full_name, o.received_on
FROM "order" o
JOIN gadget g     ON g.id = o.gadget_id
JOIN technician t ON t.id = o.tech_id
WHERE o.finished_on IS NULL
  AND o.received_on BETWEEN '2025-01-01' AND '2025-12-31'
ORDER BY o.received_on;

-- Q02: список клиентов с числом устройств
SELECT c.id, c.name, COUNT(g.id) AS gadgets_cnt
FROM clients c LEFT JOIN gadget g ON g.client_id = c.id
GROUP BY c.id, c.name
ORDER BY gadgets_cnt DESC;

-- Q03: стоимость заказов (сумма позиций)
SELECT o.id, SUM(ol.amount * ol.charged_rate) AS total
FROM "order" o JOIN order_line ol ON ol.order_id = o.id
GROUP BY o.id ORDER BY o.id;

-- Q04: работы, которые ни разу не заказывались
SELECT w.id, w.title
FROM work w
LEFT JOIN order_line ol ON ol.work_id = w.id
WHERE ol.id IS NULL;

-- Q05: заказы конкретного клиента
SELECT o.id, g.unit_serial, o.received_on, o.finished_on
FROM "order" o
JOIN gadget g ON g.id = o.gadget_id
WHERE g.client_id = 1
ORDER BY o.received_on DESC;

-- Q06: загрузка техников (кол-во заказов)
SELECT t.id, t.full_name, COUNT(o.id) AS orders_cnt
FROM technician t LEFT JOIN "order" o ON o.tech_id = t.id
GROUP BY t.id, t.full_name ORDER BY orders_cnt DESC;

-- Q07: средняя цена по работе
SELECT w.title, ROUND(AVG(ol.charged_rate), 2) AS avg_rate
FROM work w JOIN order_line ol ON ol.work_id = w.id
GROUP BY w.title ORDER BY avg_rate DESC;

-- Q08: просроченные заказы (due_on < сегодня, не завершены)
SELECT o.id, g.unit_serial, o.due_on
FROM "order" o JOIN gadget g ON g.id = o.gadget_id
WHERE o.finished_on IS NULL AND o.due_on < CURRENT_DATE;

-- Q09: топ-3 устройства по числу заказов
SELECT g.id, g.unit_serial, COUNT(o.id) AS orders_cnt
FROM gadget g JOIN "order" o ON o.gadget_id = g.id
GROUP BY g.id, g.unit_serial
ORDER BY orders_cnt DESC LIMIT 3;

-- Q10: заказы с суммой больше 3000 за 2025 год
SELECT o.id, SUM(ol.amount * ol.charged_rate) AS total
FROM "order" o JOIN order_line ol ON ol.order_id = o.id
WHERE o.received_on BETWEEN '2025-01-01' AND '2025-12-31'
GROUP BY o.id
HAVING SUM(ol.amount * ol.charged_rate) > 3000
ORDER BY total DESC;