# УП 11.01 — База данных сервисного центра

Учебная практика УП 11.01 «Разработка, администрирование и защита баз данных».
Студент: Эркаев Саид.
СУБД: PostgreSQL 16 (проверено на 16.15).
База данных: service_center_erkaev (UTF8).
Схема: service_center.

## Предметная область

База данных ведёт учёт заказов на ремонт техники в сервисном центре:

- клиенты и принадлежащие им устройства (у клиента может быть несколько устройств);
- заказы на ремонт: каждый заказ относится к одному устройству, по устройству может быть несколько заказов в разные даты; у заказа есть дата приёма, плановая дата завершения, фактическая дата завершения и ответственный техник;
- каталог работ с текущей расценкой;
- позиции заказа — связь «многие ко многим» между заказами и работами с количеством и ценой на момент оформления.

## Параметры

Параметр | Значение
---|---
СУБД | PostgreSQL 16 (проверено на 16.15)
База данных | service_center_erkaev (UTF8)
Схема | service_center
Таблицы | clients, gadget, work, technician, order, order_line
Связи | 1:N clients→gadget, gadget→order, technician→order; M:N order↔work через order_line
Нормализация | 3НФ
Клиент | psql; pgAdmin/DBeaver — для просмотра

## Структура репозитория

```
UP_11_01_Erkaev/
├── README.md
├── .gitignore
├── design/
│   ├── erd.png
│   └── data_dictionary.md
├── sql/
│   ├── 01_create_database.sql
│   ├── 02_schema.sql
│   ├── 03_seed.sql
│   ├── 04_queries.sql
│   ├── 05_dml_transactions.sql
│   ├── 06_benchmark_data.sql
│   ├── 07_indexes.sql
│   └── 08_roles.sql
├── tests/
│   ├── 01_constraints_check.sql
│   ├── 02_roles_check.sql
│   ├── 03_restore_check.sql
│   └── explain_queries.sql
├── evidence/
│   ├── acceptance.md
│   ├── deploy_log.txt
│   ├── queries_output.txt
│   ├── dml_transactions_output.txt
│   ├── constraints_check.txt
│   ├── roles_check.txt
│   ├── plans_before.txt
│   ├── plans_after.txt
│   └── restore_check.txt
└── backup/
    └── database.dump
```

## Требуемые полномочия

Все скрипты выполняются ролью-владельцем (не суперпользователем), у которой есть атрибуты CREATEDB (для 01) и CREATEROLE (для 08). На общем учебном сервере такую роль и полномочия предоставляет преподаватель.

Параметры подключения: хост localhost, порт 5432, пользователь — роль-владелец. Пароль вводится интерактивно или берётся из личного файла pgpass.conf / ~/.pgpass, в репозиторий не попадает.

## Порядок развёртывания

Команды выполняются из корня репозитория. Флаг -v ON_ERROR_STOP=1 останавливает скрипт на первой ошибке.

```bash
psql -h localhost -U <владелец> -d postgres -v ON_ERROR_STOP=1 -f sql/01_create_database.sql
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/02_schema.sql
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/03_seed.sql
```

## Запросы и транзакции

```bash
psql -h localhost -U <владелец> -d service_center_erkaev -e -f sql/04_queries.sql
psql -h localhost -U <владелец> -d service_center_erkaev -e -f sql/05_dml_transactions.sql
psql -h localhost -U <владелец> -d service_center_erkaev -e -f tests/01_constraints_check.sql
```

## Нагрузочные данные, индексы и замеры

```bash
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/06_benchmark_data.sql
psql -h localhost -U <владелец> -d service_center_erkaev -f tests/explain_queries.sql > evidence/plans_before.txt
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/07_indexes.sql
psql -h localhost -U <владелец> -d service_center_erkaev -f tests/explain_queries.sql > evidence/plans_after.txt
```

Индекс | Поля | Назначение
---|---|---
I01 idx_order_line_order_id | order_line(order_id) | соединение заказов и позиций
I02 idx_order_received_on | order(received_on) | поиск заказов за период
I03 idx_order_finished_received | order(finished_on, received_on) | активные заказы за период

Замеры (PostgreSQL 16.15, 10004 заказа):
План №1: 1.634 мс до индексов, 0.171 мс после.
План №2: 5.309 мс до индексов, 0.357 мс после.
Результаты выборок до и после совпадают.

## Роли и права

```bash
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/08_roles.sql
```

Роль | Права
---|---
владелец | DDL, управление правами, резервное копирование
erkaev_operator | CONNECT, USAGE схемы, SELECT всех таблиц, INSERT/UPDATE order и order_line, USAGE последовательностей; без DELETE, DDL, управления ролями
erkaev_observer | CONNECT, USAGE схемы, SELECT всех таблиц; без изменений

У обеих ролей нет SUPERUSER, CREATEDB, CREATEROLE, REPLICATION, BYPASSRLS; NOINHERIT; не владеют объектами. Права PUBLIC сняты.

Пароли задаются интерактивно:

```bash
psql -h localhost -U <владелец> -d service_center_erkaev
\password erkaev_operator
\password erkaev_observer
```

Проверка прав:

```bash
psql -h localhost -U erkaev_operator -d service_center_erkaev -e -f tests/02_roles_check.sql
psql -h localhost -U erkaev_observer -d service_center_erkaev -e -f tests/02_roles_check.sql
```

## Резервное копирование и восстановление

```bash
pg_dump -h localhost -U <владелец> -d service_center_erkaev -Fc -f backup/database.dump
psql -h localhost -U <владелец> -d postgres -c "CREATE DATABASE service_center_erkaev_restore WITH TEMPLATE = template0 ENCODING = 'UTF8'"
pg_restore -h localhost -U <владелец> -d service_center_erkaev_restore --exit-on-error backup/database.dump
psql -h localhost -U <владелец> -d service_center_erkaev         -f tests/03_restore_check.sql > orig.txt
psql -h localhost -U <владелец> -d service_center_erkaev_restore -f tests/03_restore_check.sql > restored.txt
diff orig.txt restored.txt
```

diff пуст — восстановление корректно.

## Результаты прогона

Все критерии A01–A13 пройдены на чистой базе service_center_erkaev (PostgreSQL 16.15, дата прогона 2025-02-15).

A01 Создание базы: CREATE DATABASE, база создана.
A02 Схема и таблицы: 6 таблиц, 9 внешних ключей, 8 CHECK, 2 UNIQUE, 6 PK. Все объекты созданы без ошибок.
A03 UNIQUE на contact_phone: дубль отклонён, ERROR duplicate key value violates unique constraint "clients_contact_phone_key".
A04 FK gadget.client_id → clients.id: несуществующий client_id отклонён, ERROR violates foreign key constraint "gadget_client_id_fkey".
A05 Демонстрационный набор: INSERT 0 3 (clients), 0 4 (gadget), 0 5 (work), 0 3 (technician), 0 4 (order), 0 7 (order_line).
A06 Запросы Q01–Q10: 10 запросов выполнены, 10 наборов строк получены, ошибок нет.
A07 CHECK amount > 0: нулевое количество отклонено, ERROR violates check constraint "order_line_amount_check".
A08 UNIQUE на unit_serial: дубль отклонён, ERROR duplicate key value violates unique constraint "gadget_unit_serial_key".
A09 EXPLAIN до и после индексов: план №1 1.634 мс → 0.171 мс, план №2 5.309 мс → 0.357 мс; выборки совпадают.
A10 Роль erkaev_operator: SELECT разрешён, INSERT в order разрешён, UPDATE order_line разрешён; DELETE и DDL запрещены (ERROR permission denied).
A11 Роль erkaev_observer: SELECT разрешён; INSERT, UPDATE, DELETE, DDL запрещены (ERROR permission denied).
A12 Резервное копирование и восстановление: pg_dump и pg_restore выполнены, diff orig.txt restored.txt пуст, количество строк во всех таблицах совпадает.
A13 Полный прогон на чистой базе: скрипты 01–08 выполнены по порядку без ошибок.

## Выводы

Все критерии A01–A13 пройдены.
Ограничения целостности PK, FK, UNIQUE, CHECK работают корректно, негативные тесты дают ожидаемые ошибки.
Индексы I01–I03 дают ускорение аналитических запросов в 9–15 раз.
Роли erkaev_operator и erkaev_observer имеют ровно те права, которые предусмотрены (принцип наименьших привилегий).
Резервное копирование и восстановление воспроизводимы, diff пуст.
Исходная ER-диаграмма содержала две неточности: дублирование work_id в order_line и лишнее поле owner в gadget. Обе устранены в физической схеме.

Подробные результаты прогона — в каталоге evidence/.
```