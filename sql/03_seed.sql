SET search_path TO service_center, public;

-- 20 клиентов (один клиент без заказов будет естественно, т.к. заказов меньше)
INSERT INTO clients (name, contact_phone, email)
SELECT 'Клиент ' || i,
       '+7900' || lpad(i::text, 7, '0'),
       'client' || i || '@example.com'
FROM generate_series(1, 20) i;

-- 30 устройств
INSERT INTO gadget (kind, maker, mark, unit_serial, client_id)
SELECT CASE WHEN i % 3 = 0 THEN 'Ноутбук'
            WHEN i % 3 = 1 THEN 'Смартфон'
            ELSE 'Планшет' END,
       'Brand' || i,
       'Model' || i,
       'SN-' || lpad(i::text, 5, '0'),
       (i % 20) + 1
FROM generate_series(1, 30) i;

-- 5 сотрудников (один может остаться без заказов при распределении)
INSERT INTO technician (full_name, position) VALUES
('Иванов Алексей', 'Мастер'),
('Петров Дмитрий', 'Инженер'),
('Сидорова Анна', 'Мастер'),
('Кузнецов Игорь', 'Техник'),
('Морозова Елена', 'Менеджер');

-- 10 услуг
INSERT INTO work (title, rate) VALUES
('Диагностика', 500.00),
('Замена экрана', 4500.00),
('Чистка от пыли', 1200.00),
('Переустановка ОС', 2000.00),
('Замена АКБ', 2500.00),
('Замена разъёма питания', 1800.00),
('Восстановление данных', 4000.00),
('Пайка микросхем', 3500.00),
('Замена клавиатуры', 3000.00),
('Настройка ПО', 900.00);

-- 50 заказов с разными статусами
INSERT INTO "order" (gadget_id, tech_id, received_on, due_on, finished_on, status)
SELECT (i % 30) + 1,
       (i % 5) + 1,
       DATE '2026-01-01' + (i % 60),
       DATE '2026-01-01' + (i % 60) + 7,
       CASE WHEN i % 4 = 0 THEN DATE '2026-01-01' + (i % 60) + 3 ELSE NULL END,
       CASE WHEN i % 4 = 0 THEN 'completed'
            WHEN i % 4 = 1 THEN 'in_progress'
            WHEN i % 4 = 2 THEN 'accepted'
            ELSE 'cancelled' END
FROM generate_series(1, 50) i;

-- 100 позиций (по 2 на заказ)
INSERT INTO order_line (order_id, work_id, amount, charged_rate)
SELECT o.id, (o.id % 10) + 1, 1, w.rate
FROM "order" o
JOIN work w ON w.id = (o.id % 10) + 1
CROSS JOIN generate_series(1, 2);