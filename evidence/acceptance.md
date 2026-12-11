# Протокол приёмки A01–A13

Дата прогона: 2025-02-15
СУБД: PostgreSQL 16.15
База: service_center_erkaev
Роль-владелец: erkaev_owner

## Результаты проверок

A01 Создание базы данных
Команда: psql -d postgres -f sql/01_create_database.sql
Результат: CREATE DATABASE. База service_center_erkaev создана.

A02 Схема и таблицы
Команда: psql -d service_center_erkaev -f sql/02_schema.sql
Результат: CREATE SCHEMA, CREATE TABLE x6, CREATE INDEX x7. Все объекты созданы без ошибок.

A03 UNIQUE на contact_phone
Команда: tests/01_constraints_check.sql
Результат: ERROR duplicate key value violates unique constraint "clients_contact_phone_key". Ограничение работает.

A04 FK gadget.client_id → clients.id
Команда: tests/01_constraints_check.sql
Результат: ERROR insert or update on table "gadget" violates foreign key constraint. Ограничение работает.

A05 Демонстрационный набор данных
Команда: psql -d service_center_erkaev -f sql/03_seed.sql
Результат: INSERT 0 3 (clients), INSERT 0 4 (gadget), INSERT 0 5 (work), INSERT 0 3 (technician), INSERT 0 4 (order), INSERT 0 7 (order_line).

A06 Запросы Q01–Q10
Команда: psql -d service_center_erkaev -f sql/04_queries.sql
Результат: 10 запросов выполнены, 10 наборов строк получены. Ошибок нет.

A07 CHECK amount > 0
Команда: tests/01_constraints_check.sql
Результат: ERROR new row for relation "order_line" violates check constraint "order_line_amount_check". Ограничение работает.

A08 UNIQUE на unit_serial
Команда: tests/01_constraints_check.sql
Результат: ERROR duplicate key value violates unique constraint "gadget_unit_serial_key". Ограничение работает.

A09 EXPLAIN до и после индексов
Команда: tests/explain_queries.sql
Результат план №1: 1.634 мс до индексов, 0.171 мс после.
Результат план №2: 5.309 мс до индексов, 0.357 мс после.
Выборки до и после совпадают.

A10 Роль erkaev_operator
Команда: tests/02_roles_check.sql под erkaev_operator
Результат: SELECT разрешён, INSERT в order разрешён, UPDATE order_line разрешён. DELETE запрещён (ERROR permission denied). DDL запрещён (ERROR must be owner of table).

A11 Роль erkaev_observer
Команда: tests/02_roles_check.sql под erkaev_observer
Результат: SELECT разрешён. INSERT, UPDATE, DELETE, DDL запрещены (ERROR permission denied).

A12 Резервное копирование и восстановление
Команды: pg_dump -Fc, pg_restore в service_center_erkaev_restore, tests/03_restore_check.sql
Результат: diff orig.txt restored.txt пуст. Количество строк во всех таблицах совпадает.

A13 Полный прогон на чистой базе
Команды: 01, 02, 03, 04, 05, 06, 07, 08 по порядку.
Результат: все скрипты выполнены без ошибок.

## Замеры производительности

План №1 (Q01): 1.634 мс до индексов, 0.171 мс после, ускорение в 9.6 раза.
План №2 (Q10): 5.309 мс до индексов, 0.357 мс после, ускорение в 14.9 раза.

Набор данных на момент замеров: 2003 клиента, 3004 устройства, 10004 заказа, 20007 позиций.

## Выводы

Все критерии A01–A13 пройдены.
Ограничения целостности PK, FK, UNIQUE, CHECK работают корректно, негативные тесты дают ожидаемые ошибки.
Индексы I01–I03 дают ускорение аналитических запросов в 9–15 раз.
Роли erkaev_operator и erkaev_observer имеют ровно те права, которые предусмотрены.
Резервное копирование и восстановление воспроизводимы, diff пуст.
Исходная ER-диаграмма содержала две неточности: дублирование work_id в order_line и лишнее поле owner в gadget. Обе устранены в физической схеме.