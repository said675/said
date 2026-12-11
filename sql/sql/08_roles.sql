-- ============================================================
-- УП 11.01 — Роли и права
-- ============================================================
SET search_path TO service_center, public;

REVOKE ALL ON DATABASE service_center_erkaev FROM PUBLIC;
REVOKE ALL ON SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL TABLES    IN SCHEMA service_center FROM PUBLIC;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA service_center FROM PUBLIC;

-- Роли (если уже существуют — пропустить)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'erkaev_operator') THEN
        CREATE ROLE erkaev_operator LOGIN NOINHERIT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'erkaev_observer') THEN
        CREATE ROLE erkaev_observer LOGIN NOINHERIT;
    END IF;
END $$;

GRANT CONNECT ON DATABASE service_center_erkaev TO erkaev_operator, erkaev_observer;
GRANT USAGE   ON SCHEMA  service_center            TO erkaev_operator, erkaev_observer;

GRANT SELECT ON ALL TABLES    IN SCHEMA service_center TO erkaev_operator, erkaev_observer;
GRANT USAGE  ON ALL SEQUENCES IN SCHEMA service_center TO erkaev_operator;

GRANT INSERT, UPDATE ON "order", order_line TO erkaev_operator;