-- ============================================================
-- УП 11.01 — Индексы I01–I03
-- ============================================================
SET search_path TO service_center, public;

CREATE INDEX IF NOT EXISTS idx_order_line_order_id ON order_line(order_id);
CREATE INDEX IF NOT EXISTS idx_order_received_on   ON "order"(received_on);
CREATE INDEX IF NOT EXISTS idx_order_finished_received ON "order"(finished_on, received_on);