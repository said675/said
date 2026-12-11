-- УП 11.01 — Демонстрационный набор данных

SET search_path TO service_center, public;

-- Клиенты
INSERT INTO clients (name, contact_phone, email) VALUES
 ('Иванов Иван Иванович',   '+79001112233', 'ivanov@mail.ru'),
 ('Петрова Анна Сергеевна', '+79004445566', 'petrova@yandex.ru'),
 ('Сидоров Олег Петрович',  '+79007778899', 'sidorov@gmail.com');

-- Гаджеты (owner убран, client_id — INT FK)
INSERT INTO gadget (kind, maker, mark, unit_serial, client_id) VALUES
 ('Смартфон', 'Samsung', 'Galaxy S21',      'SN-SAM-001', 1),
 ('Ноутбук',  'Lenovo',  'ThinkPad X1',     'SN-LEN-002', 1),
 ('Планшет',  'Apple',   'iPad Air',        'SN-APL-003', 2),
 ('Смартфон', 'Xiaomi',  'Redmi Note 12',   'SN-XIA-004', 3);

-- Работы
INSERT INTO work (title, rate) VALUES
 ('Замена экрана',          5000.00),
 ('Замена аккумулятора',    2500.00),
 ('Чистка от пыли',         1200.00),
 ('Перепрошивка ПО',        3000.00),
 ('Замена разъёма питания', 1800.00);

-- Техники
INSERT INTO technician (full_name, position) VALUES
 ('Кузнецов Артём Викторович', 'Старший техник'),
 ('Морозова Елена Игоревна',   'Техник'),
 ('Волков Дмитрий Андреевич',  'Мастер-приёмщик');

-- Заказы
INSERT INTO "order" (gadget_id, tech_id, received_on, due_on, finished_on) VALUES
 (1, 1, '2025-02-01', '2025-02-03', '2025-02-02'),
 (2, 2, '2025-02-05', '2025-02-10', '2025-02-09'),
 (3, 1, '2025-02-07', '2025-02-08', NULL),
 (4, 3, '2025-02-10', '2025-02-12', '2025-02-11');

-- Позиции заказов
INSERT INTO order_line (order_id, work_id, amount, charged_rate) VALUES
 (1, 1, 1, 5000.00),
 (1, 3, 1, 1200.00),
 (2, 2, 1, 2500.00),
 (2, 4, 1, 3000.00),
 (3, 1, 1, 5200.00),
 (4, 5, 1, 1800.00),
 (4, 3, 1, 1200.00);