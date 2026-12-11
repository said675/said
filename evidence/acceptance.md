# Протокол приёмки A01–A13

Дата прогона: 2025-02-15
СУБД: PostgreSQL 16.15
База: service_center_erkaev

| # | Критерий | Команда | Результат |
|---|---|---|---|
| A01 | Создание базы | `psql -f sql/01_create_database.sql` | ✅ CREATE DATABASE |
| A02 | Схема и таблицы | `psql -f sql/02_schema.sql` | ✅ 6 таблиц, 9 FK, 6 CHECK, 2 UNIQUE |
| A03 | UNIQUE телефон | `tests/01_constraints_check.sql` | ✅ duplicate key |
| A04 | FK gadget→clients | `tests/01_constraints_check.sql` | ✅ FK violation |
| A05 | Seed 3/4/5/3/4/7 | `psql -f sql/03_seed.sql` | ✅ INSERT 0 3 / 0 4 / 0 5 / 0 3 / 0 4 / 0 7 |
| A06 | Q01–Q10 | `psql -f sql/04_queries.sql` | ✅ 10 запросов, 10 наборов строк |
| A07 | CHECK amount > 0 | `tests/01_constraints_check.sql` | ✅ check violation |
| A08 | UNIQUE unit_serial | `tests/01_constraints_check.sql` | ✅ duplicate key |
| A09 | EXPLAIN до/после | `tests/explain_queries.sql` | ✅ план №1: 1.634 → 0.171 мс; план №2: 5.309 → 0.357 мс |
| A10 | Роль operator | `tests/02_roles_check.sql` | ✅ SELECT/INSERT/UPDATE разрешены; DELETE/DDL запрещены |
| A11 | Роль observer | `tests/02_roles_check.sql` | ✅ только SELECT; INSERT/UPDATE/DELETE/DDL запрещены |
| A12 | Backup/restore | `pg_dump` + `pg_restore` | ✅ diff orig.txt restored.txt пуст |
| A13 | Полный прогон на чистой базе | все скрипты по порядку | ✅ без ошибок |

## Замеры производительности

| План | До индексов | После индексов | Ускорение |
|---|---|---|---|
| №1 (Q01) | 1.634 мс | 0.171 мс | ×9.6 |
| №2 (Q10) | 5.309 мс | 0.357 мс | ×14.9 |

Набор данных: 2 003 клиента, 3 004 устройства, 10 004 заказа, 20 007 позиций.

## Выводы

1. Все критерии A01–A13 пройдены.
2. Ограничения целостности (PK, FK, UNIQUE, CHECK) работают корректно — негативные тесты дают ожидаемые ошибки.
3. Индексы I01–I03 дают ускорение в 9–15 раз на аналитических запросах.
4. Роли `erkaev_operator` и `erkaev_observer` имеют ровно те права, которые предусмотрены (принцип наименьших привилегий).
5. Резервное копирование и восстановление воспроизводимы: `diff` пуст.
6. Исходная ER-диаграмма содержала две неточности — дублирование `work_id` в `order_line` и лишнее поле `owner` в `gadget`; обе устранены в физической схеме.