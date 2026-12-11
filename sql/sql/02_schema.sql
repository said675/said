-- ============================================================
-- УП 11.01 — Схема, таблицы, ключи, ограничения
-- ============================================================
\set ON_ERROR_STOP on

CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

-- 1. Клиенты
CREATE TABLE clients (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(200) NOT NULL,
    contact_phone   VARCHAR(32)  UNIQUE NOT NULL,
    email           VARCHAR(200),
    registered_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- 2. Устройства клиентов
CREATE TABLE gadget (
    id           SERIAL PRIMARY KEY,
    kind         VARCHAR(80)  NOT NULL,
    maker        VARCHAR(80),
    mark         VARCHAR(80),
    unit_serial  VARCHAR(80)  NOT NULL UNIQUE,
    client_id    INT          REFERENCES clients(id) ON DELETE SET NULL
);
CREATE INDEX idx_gadget_client ON gadget(client_id);

-- 3. Каталог работ
CREATE TABLE work (
    id     SERIAL PRIMARY KEY,
    title  VARCHAR(200) NOT NULL,
    rate   NUMERIC(10,2) NOT NULL CHECK (rate >= 0)
);

-- 4. Техники
CREATE TABLE technician (
    id         SERIAL PRIMARY KEY,
    full_name  VARCHAR(200) NOT NULL,
    position   VARCHAR(80)  NOT NULL
);

-- 5. Заказы
CREATE TABLE "order" (
    id           SERIAL PRIMARY KEY,
    gadget_id    INT  NOT NULL REFERENCES gadget(id)     ON DELETE CASCADE,
    tech_id      INT  NOT NULL REFERENCES technician(id) ON DELETE SET NULL,
    received_on  DATE NOT NULL,
    due_on       DATE,
    finished_on  DATE,
    logged_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT chk_order_dates CHECK (due_on IS NULL OR due_on >= received_on),
    CONSTRAINT chk_order_finished CHECK (finished_on IS NULL OR finished_on >= received_on)
);
CREATE INDEX idx_order_gadget ON "order"(gadget_id);
CREATE INDEX idx_order_tech   ON "order"(tech_id);

-- 6. Позиции заказа
CREATE TABLE order_line (
    id            SERIAL PRIMARY KEY,
    order_id      INT NOT NULL REFERENCES "order"(id) ON DELETE CASCADE,
    work_id       INT NOT NULL REFERENCES work(id)    ON DELETE RESTRICT,
    amount        SMALLINT NOT NULL CHECK (amount > 0),
    charged_rate  NUMERIC(10,2) NOT NULL CHECK (charged_rate >= 0)
);
CREATE INDEX idx_order_line_order ON order_line(order_id);
CREATE INDEX idx_order_line_work  ON order_line(work_id);