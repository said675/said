SET search_path TO service_center, public;

CREATE INDEX idx_order_line_order_id ON order_line(order_id);
CREATE INDEX idx_order_received_on   ON "order"(received_on);
CREATE INDEX idx_order_status_received ON "order"(status, received_on);