SET search_path TO service_center, public;

-- Q01
SELECT o.id, g.unit_serial, t.full_name, o.received_on
FROM "order" o
JOIN gadget g ON g.id = o.gadget_id
JOIN technician t ON t.id = o.tech_id
WHERE o.status IN ('accepted','in_progress');

-- Q02
SELECT c.id, c.name, COUNT(g.id) AS gadgets_cnt
FROM clients c
LEFT JOIN gadget g ON g.client_id = c.id
GROUP BY c.id, c.name
ORDER BY gadgets_cnt DESC;

-- Q03
SELECT o.id, SUM(ol.amount * ol.charged_rate) AS total
FROM "order" o
JOIN order_line ol ON ol.order_id = o.id
GROUP BY o.id;

-- Q04
SELECT w.id, w.title
FROM work w
LEFT JOIN order_line ol ON ol.work_id = w.id
WHERE ol.id IS NULL;

-- Q05
SELECT o.id, g.unit_serial, o.received_on, o.finished_on
FROM "order" o
JOIN gadget g ON g.id = o.gadget_id
WHERE g.client_id = 1
ORDER BY o.received_on DESC;

-- Q06
SELECT t.id, t.full_name, COUNT(o.id) AS orders_cnt
FROM technician t
LEFT JOIN "order" o ON o.tech_id = t.id
GROUP BY t.id, t.full_name
ORDER BY orders_cnt DESC;

-- Q07
SELECT o.id, SUM(ol.amount * ol.charged_rate) AS total
FROM "order" o
JOIN order_line ol ON ol.order_id = o.id
GROUP BY o.id
HAVING SUM(ol.amount * ol.charged_rate) > (
    SELECT AVG(total) FROM (
        SELECT SUM(ol2.amount * ol2.charged_rate) AS total
        FROM "order" o2
        JOIN order_line ol2 ON ol2.order_id = o2.id
        GROUP BY o2.id
    ) sub
);

-- Q08
SELECT o.id, g.unit_serial, o.due_on
FROM "order" o
JOIN gadget g ON g.id = o.gadget_id
WHERE o.status IN ('accepted','in_progress')
  AND o.due_on < CURRENT_DATE;

-- Q09
SELECT g.id, g.unit_serial, COUNT(o.id) AS orders_cnt
FROM gadget g
JOIN "order" o ON o.gadget_id = g.id
GROUP BY g.id, g.unit_serial
ORDER BY orders_cnt DESC
LIMIT 3;

-- Q10
SELECT status, COUNT(*) AS orders_cnt,
       COALESCE(SUM(CASE WHEN status='completed' THEN total END),0) AS completed_sum
FROM (
    SELECT o.id, o.status, SUM(ol.amount * ol.charged_rate) AS total
    FROM "order" o
    LEFT JOIN order_line ol ON ol.order_id = o.id
    WHERE o.received_on BETWEEN '2026-01-01' AND '2026-01-31'
    GROUP BY o.id, o.status
) sub
GROUP BY status;