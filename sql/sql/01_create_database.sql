-- ============================================================
-- УП 11.01 — База данных сервисного центра
-- Студент: Эркаев Саид
-- Скрипт 01: создание базы данных
-- Выполнять в базе postgres, вне транзакции
-- ============================================================

DROP DATABASE IF EXISTS service_center_erkaev;
CREATE DATABASE service_center_erkaev
    WITH TEMPLATE = template0
         ENCODING = 'UTF8'
         LC_COLLATE = 'C'
         LC_CTYPE = 'C';