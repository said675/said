CREATE SCHEMA IF NOT EXISTS service_center;
SET search_path TO service_center, public;

CREATE TABLE clients (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(200) NOT NULL,
    contact_phone   VARCHAR(32) UNIQUE NOT NULL,
    email           VARCHAR(200),
    registered_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE gadget (
    id           SERIAL PRIMARY KEY,
    kind         VARCHAR(80) NOT NULL,
    maker        VARCHAR(80),
    mark         VARCHAR(80),
    unit_serial  VARCHAR(80) UNIQUE NOT NULL,
    client_id    INT NOT NULL REFERENCES clients(id) ON DELETE RESTRICT
);

CREATE TABLE work (
    id     SERIAL PRIMARY KEY,
    title  VARCHAR(200) NOT NULL,
    rate   NUMERIC(10,2) NOT NULL CHECK (rate >= 0)
);

CREATE TABLE technician (
    id         SERIAL PRIMARY KEY,
    full_name  VARCHAR(200) NOT NULL,
    position   VARCHAR(80) NOT NULL
);

CREATE TABLE "order" (
    id           SERIAL PRIMARY KEY,
    gadget_id    INT NOT NULL REFERENCES gadget(id) ON DELETE RESTRICT,
    tech_id      INT NOT NULL REFERENCES technician(id) ON DELETE RESTRICT,
    received_on  DATE NOT NULL,
    due_on       DATE,
    finished_on  DATE,
    status       VARCHAR(20) NOT NULL
                 CHECK (status IN ('accepted','in_progress','completed','cancelled')),
    logged_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT chk_order_dates
        CHECK (due_on IS NULL OR due_on >= received_on),
    CONSTRAINT chk_order_finished
        CHECK (finished_on IS NULL OR finished_on >= received_on),
    CONSTRAINT chk_order_completed
        CHECK (
            (status = 'completed' AND finished_on IS NOT NULL)
            OR
            (status <> 'completed' AND finished_on IS NULL)
        )
);

CREATE TABLE order_line (
    id           SERIAL PRIMARY KEY,
    order_id     INT NOT NULL REFERENCES "order"(id) ON DELETE CASCADE,
    work_id      INT NOT NULL REFERENCES work(id) ON DELETE RESTRICT,
    amount       SMALLINT NOT NULL CHECK (amount > 0),
    charged_rate NUMERIC(10,2) NOT NULL CHECK (charged_rate >= 0)
);