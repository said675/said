-- Выполнять вручную в базе postgres.
-- Автоматический DROP DATABASE убран.

CREATE DATABASE service_center_erkaev
    WITH TEMPLATE = template0
         ENCODING = 'UTF8'
         LC_COLLATE = 'C'
         LC_CTYPE = 'C';