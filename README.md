# УП 11.01 — База данных сервисного центра

Учебная практика УП 11.01 «Разработка, администрирование и защита баз данных».
Студент: **Эркаев Саид**.
СУБД: **PostgreSQL 16** (проверено на 16.15).
База данных: `service_center_erkaev` (UTF8).
Схема: `service_center`.

## Предметная область

База данных ведёт учёт заказов на ремонт техники в сервисном центре:

- клиенты и принадлежащие им устройства (у клиента может быть несколько устройств);
- заказы на ремонт: каждый заказ относится к одному устройству, по устройству может быть несколько заказов в разные даты; у заказа есть дата приёма, плановая дата завершения, фактическая дата завершения и ответственный техник;
- каталог работ с текущей расценкой;
- позиции заказа — связь «многие ко многим» между заказами и работами с количеством и ценой на момент оформления.

## Параметры

| Параметр | Значение |
|---|---|
| СУБД | PostgreSQL 16 (проверено на 16.15) |
| База данных | `service_center_erkaev` (UTF8) |
| Схема | `service_center` |
| Таблицы | `clients`, `gadget`, `work`, `technician`, `order`, `order_line` |
| Связи | 1:N `clients→gadget`, `gadget→order`, `technician→order`; M:N `order↔work` через `order_line` |
| Нормализация | 3НФ |
| Клиент | psql; pgAdmin/DBeaver — для просмотра |

## Структура репозитория

```
UP_11_01_Erkaev/
├── README.md                    — это описание
├── design/
│   ├── erd.png                  — ER-диаграмма (draw.io)
│   └── data_dictionary.md       — словарь данных
├── sql/
│   ├── 01_create_database.sql   — CREATE DATABASE
│   ├── 02_schema.sql            — схема, таблицы, ключи, ограничения
│   ├── 03_seed.sql              — основной демонстрационный набор
│   ├── 04_queries.sql           — запросы Q01–Q10
│   ├── 05_dml_transactions.sql  — транзакции D01–D04
│   ├── 06_benchmark_data.sql    — нагрузочный набор (10 000 заказов)
│   ├── 07_indexes.sql           — индексы I01–I03
│   └── 08_roles.sql             — роли оператора и наблюдателя, права
├── tests/
│   ├── 01_constraints_check.sql — A03, A04, A07: нарушения ограничений
│   ├── 02_roles_check.sql       — A10, A11: проверка прав под каждой ролью
│   ├── 03_restore_check.sql     — A12: сверка исходной и восстановленной базы
│   └── explain_queries.sql      — A09: EXPLAIN (ANALYZE, BUFFERS) двух запросов
├── evidence/                    — фактические результаты прогона
│   ├── acceptance.md            — протокол проверок A01–A13
│   ├── plans_before.txt         — планы до создания индексов
│   ├── plans_after.txt          — планы после создания индексов
│   ├── deploy_log.txt           — журнал развёртывания 01–03, 06–08
│   ├── queries_output.txt       — результаты Q01–Q10
│   ├── dml_transactions_output.txt — результаты D01–D04
│   ├── constraints_check.txt    — отказы при нарушении ограничений
│   ├── roles_check.txt          — разрешённые и запрещённые операции ролей
│   └── restore_check.txt        — резервное копирование и восстановление
└── backup/
    └── database.dump            — резервная копия (pg_dump, custom-формат)
```

## Требуемые полномочия

Все скрипты выполняются ролью-владельцем (не суперпользователем), у которой есть атрибуты `CREATEDB` (для 01) и `CREATEROLE` (для 08). На общем учебном сервере такую роль и полномочия предоставляет преподаватель. Скрипты не удаляют существующие базы и роли; проверка воспроизводимости выполняется на новой пустой базе.

Параметры подключения (без секретов): хост `localhost`, порт `5432`, пользователь — ваша роль-владелец. Пароль вводится интерактивно или берётся из личного файла `pgpass.conf` / `~/.pgpass`, в репозиторий не попадает.

## Порядок развёртывания

Команды выполняются из корня репозитория. Флаг `-v ON_ERROR_STOP=1` останавливает скрипт на первой ошибке.

```bash
# 1. База данных — в служебной базе postgres, вне транзакции
psql -h localhost -U <владелец> -d postgres -v ON_ERROR_STOP=1 -f sql/01_create_database.sql

# 2. Схема, таблицы, ограничения
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/02_schema.sql

# 3. Основной набор данных (3 клиента, 4 устройства, 5 работ, 3 техника, 4 заказа, 7 позиций)
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/03_seed.sql
```

## Запросы и транзакции

```bash
# Q01–Q10
psql -h localhost -U <владелец> -d service_center_erkaev -e -f sql/04_queries.sql

# D01–D04: создание заказа с позициями (COMMIT), завершение заказа,
# удаление тестовой записи, отмена изменения (ROLLBACK).
psql -h localhost -U <владелец> -d service_center_erkaev -e -f sql/05_dml_transactions.sql

# Негативные проверки ограничений (каждая команда должна завершиться ошибкой, данные не меняются)
psql -h localhost -U <владелец> -d service_center_erkaev -e -f tests/01_constraints_check.sql
```

> Запрос Q08 (просроченные заказы) сравнивает плановую дату с `CURRENT_DATE`, поэтому его результат зависит от даты запуска; в `evidence/queries_output.txt` — результат на дату прогона.

## Нагрузочные данные, индексы и замеры

```bash
# Нагрузочный набор: +2 000 клиентов, +3 000 устройств, +10 000 заказов, ~20 000 позиций
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/06_benchmark_data.sql

# Планы ДО индексов
psql -h localhost -U <владелец> -d service_center_erkaev -f tests/explain_queries.sql > evidence/plans_before.txt

# Индексы I01–I03
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/07_indexes.sql

# Планы ПОСЛЕ индексов (те же запросы, те же данные)
psql -h localhost -U <владелец> -d service_center_erkaev -f tests/explain_queries.sql > evidence/plans_after.txt
```

| Индекс | Поля | Назначение | Запрос |
|---|---|---|---|
| I01 `idx_order_line_order_id` | `order_line(order_id)` | внешний ключ, соединение заказов и позиций | Q05, Q07, Q10, план №2 |
| I02 `idx_order_received_on` | `order(received_on)` | поиск заказов за период | Q10, план №2 |
| I03 `idx_order_finished_received` | `order(finished_on, received_on)` | активные заказы за период с сортировкой по дате | Q01 (план №1), Q08 |

Итог замеров (PostgreSQL 16.15, 10 000 заказов): план №1 — ~1,6 мс → ~0,2 мс; план №2 — ~5,3 мс → ~0,4 мс; результаты выборок до и после совпадают. Подробности и анализ — в `evidence/acceptance.md`.

## Роли и права

```bash
psql -h localhost -U <владелец> -d service_center_erkaev -v ON_ERROR_STOP=1 -f sql/08_roles.sql
```

| Роль | Права |
|---|---|
| владелец (роль, выполняющая скрипты) | владеет объектами, DDL, управление правами, резервное копирование |
| `erkaev_operator` (LOGIN) | CONNECT, USAGE схемы, SELECT всех таблиц, INSERT/UPDATE `order` и `order_line`, USAGE последовательностей этих таблиц; без DELETE, DDL, изменения справочников и управления ролями |
| `erkaev_observer` (LOGIN) | CONNECT, USAGE схемы, SELECT всех таблиц; без изменений |

У обеих ролей нет SUPERUSER, CREATEDB, CREATEROLE, REPLICATION, BYPASSRLS, они не наследуют права (NOINHERIT) и не владеют объектами. Права PUBLIC на базу, схему, таблицы и последовательности сняты.

Назначение паролей — безопасный порядок. Пароли не хранятся ни в SQL-файлах, ни в README, ни в дампе. После выполнения `08_roles.sql` владелец подключается через psql и вводит пароли интерактивно:

```bash
psql -h localhost -U <владелец> -d service_center_erkaev
\password erkaev_operator
\password erkaev_observer
```

Проверка прав — отдельными подключениями под каждой ролью:

```bash
psql -h localhost -U erkaev_operator -d service_center_erkaev -e -f tests/02_roles_check.sql
psql -h localhost -U erkaev_observer -d service_center_erkaev -e -f tests/02_roles_check.sql
```

## Резервное копирование и восстановление

```bash
# Резервная копия структуры и данных (custom-формат, сжатая)
pg_dump -h localhost -U <владелец> -d service_center_erkaev -Fc -f backup/database.dump

# Восстановление в отдельную тестовую базу (оригинал не изменяется)
psql -h localhost -U <владелец> -d postgres -c "CREATE DATABASE service_center_erkaev_restore WITH TEMPLATE = template0 ENCODING = 'UTF8'"
pg_restore -h localhost -U <владелец> -d service_center_erkaev_restore --exit-on-error backup/database.dump

# Сверка: вывод в обеих базах должен совпасть
psql -h localhost -U <владелец> -d service_center_erkaev         -f tests/03_restore_check.sql > orig.txt
psql -h localhost -U <владелец> -d service_center_erkaev_restore -f tests/03_restore_check.sql > restored.txt
diff orig.txt restored.txt
```

Скрипт ролей хранится отдельно от дампа. При восстановлении на другом экземпляре PostgreSQL, где ролей `erkaev_operator` и `erkaev_observer` ещё нет, восстанавливайте без владельцев и прав, а затем примените права заново:

```bash
pg_restore -h <хост> -U <владелец> -d <новая_база> --no-owner --no-privileges backup/database.dump
# затем выполнить sql/08_roles.sql (при другом имени базы — заменить его в командах REVOKE/GRANT ... ON DATABASE)
```

Требуемые полномочия: `CREATEDB` для создания тестовой базы; для применения прав — `CREATEROLE` и владение объектами.

## Результаты

Все критерии A01–A12 пройдены, техническая часть A13 подтверждена полным прогоном на чистой базе — см. `evidence/acceptance.md`.
