from-- Milestone 6 performance indexes.
-- PostgreSQL automatically indexes primary keys and unique constraints, but
-- foreign keys and frequently filtered queue columns require separate indexes.

CREATE INDEX IF NOT EXISTS idx_tickets_waiting_order
    ON tickets (priority DESC, issued_at ASC)
    WHERE status = 'waiting';

CREATE INDEX IF NOT EXISTS idx_tickets_status
    ON tickets (status);

CREATE INDEX IF NOT EXISTS idx_tickets_customer_id
    ON tickets (customer_id);

CREATE INDEX IF NOT EXISTS idx_tickets_service_id
    ON tickets (service_id);

CREATE INDEX IF NOT EXISTS idx_tickets_completed_at
    ON tickets (completed_at DESC)
    WHERE status = 'completed';

CREATE INDEX IF NOT EXISTS idx_queue_events_ticket_time
    ON queue_events (ticket_id, event_time DESC);

CREATE INDEX IF NOT EXISTS idx_queue_events_user_id
    ON queue_events (user_id);

CREATE INDEX IF NOT EXISTS idx_service_records_counter_id
    ON service_records (counter_id);

CREATE INDEX IF NOT EXISTS idx_service_records_staff_id
    ON service_records (staff_id);

CREATE INDEX IF NOT EXISTS idx_notifications_ticket_read
    ON notifications (ticket_id, is_read);
