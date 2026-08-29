-- Queue Management System: complete readable PostgreSQL implementation
-- This presentation copy contains 12 tables, sample data, views and queries.
-- Run it only in a new empty database, not in the existing populated database.

CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INTEGER NOT NULL,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_users_status
        CHECK (status IN ('pending', 'active', 'inactive')),
    CONSTRAINT fk_users_role
        FOREIGN KEY (role_id)
        REFERENCES roles(role_id)
);
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    priority_level INTEGER NOT NULL DEFAULT 1 CHECK (priority_level >= 1),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE counters (
    counter_id SERIAL PRIMARY KEY,
    counter_number INTEGER NOT NULL UNIQUE,
    counter_name VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (status IN ('available', 'busy', 'offline')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE counter_services (
    counter_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (counter_id, service_id),

    FOREIGN KEY (counter_id)
        REFERENCES counters(counter_id)
        ON DELETE CASCADE,

    FOREIGN KEY (service_id)
        REFERENCES services(service_id)
        ON DELETE CASCADE
);
CREATE TABLE tickets (
    ticket_id SERIAL PRIMARY KEY,
    ticket_number VARCHAR(20) NOT NULL,
    customer_id INTEGER NOT NULL,
    service_id INTEGER NOT NULL,
    priority INTEGER NOT NULL DEFAULT 1,
    status VARCHAR(20) NOT NULL DEFAULT 'waiting',
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    called_at TIMESTAMP,
    service_started_at TIMESTAMP,
    completed_at TIMESTAMP,
    business_date DATE NOT NULL DEFAULT CURRENT_DATE,
    display_number INTEGER NOT NULL,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    FOREIGN KEY (service_id)
        REFERENCES services(service_id),

    CHECK (priority >= 1),

    UNIQUE (business_date, display_number),

    CHECK (
        status IN (
            'waiting',
            'called',
            'serving',
            'completed',
            'skipped',
            'cancelled'
        )
    )
);
CREATE TABLE queue_events (
    event_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL,
    user_id INTEGER,
    event_type VARCHAR(20) NOT NULL,
    event_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,

    FOREIGN KEY (ticket_id)
        REFERENCES tickets(ticket_id),

    FOREIGN KEY (user_id)
        REFERENCES users(user_id),

    CHECK (
        event_type IN (
            'issued',
            'called',
            'recalled',
            'serving',
            'skipped',
            'completed',
            'cancelled'
        )
    )
);
CREATE TABLE service_records (
    service_record_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL UNIQUE,
    counter_id INTEGER NOT NULL,
    staff_id INTEGER NOT NULL,
    started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    service_notes TEXT,

    FOREIGN KEY (ticket_id)
        REFERENCES tickets(ticket_id),

    FOREIGN KEY (counter_id)
        REFERENCES counters(counter_id),

    FOREIGN KEY (staff_id)
        REFERENCES users(user_id),

    CHECK (
        completed_at IS NULL
        OR completed_at >= started_at
    )
);
CREATE TABLE notifications (
    notification_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL,
    notification_type VARCHAR(30) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (ticket_id)
        REFERENCES tickets(ticket_id),

    CHECK (
        notification_type IN (
            'ticket_issued',
            'queue_update',
            'customer_called',
            'service_completed'
        )
    )
);
CREATE TABLE feedback (
    feedback_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL UNIQUE,
    rating INTEGER NOT NULL,
    comments TEXT,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (ticket_id)
        REFERENCES tickets(ticket_id),

    CHECK (rating BETWEEN 1 AND 5)
);
CREATE TABLE system_settings (
    setting_key VARCHAR(80) PRIMARY KEY,
    setting_value TEXT NOT NULL,
    data_type VARCHAR(20) NOT NULL DEFAULT 'text'
        CHECK (data_type IN ('text', 'integer', 'boolean', 'time')),
    description VARCHAR(255),
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO roles (role_name, description)
VALUES
    ('Administrator', 'Manages the Queue Management System and system settings'),
    ('Staff', 'Serves customers and manages queue tickets');
	INSERT INTO users
    (full_name, username, password_hash, role_id, phone_number, email)
VALUES
    ('System Administrator', 'admin', 'demo_hash_admin', 1, '0711000001', 'admin@qms.local'),
    ('Seth Waweru', 'seth.admin', 'demo_hash_seth', 1, '0711000002', 'seth@qms.local'),
    ('Mary Wanjiku', 'mary.staff', 'demo_hash_mary', 2, '0711000003', 'mary@qms.local'),
    ('John Kamau', 'john.staff', 'demo_hash_john', 2, '0711000004', 'john@qms.local'),
    ('Peter Otieno', 'peter.staff', 'demo_hash_peter', 2, '0711000005', 'peter@qms.local'),
    ('Grace Akinyi', 'grace.staff', 'demo_hash_grace', 2, '0711000006', 'grace@qms.local'),
    ('Brian Mwangi', 'brian.staff', 'demo_hash_brian', 2, '0711000007', 'brian@qms.local'),
    ('Jane Njeri', 'jane.staff', 'demo_hash_jane', 2, '0711000008', 'jane@qms.local');
	INSERT INTO services
    (service_name, description, priority_level, status)
VALUES
    ('Customer Support', 'General customer enquiries and assistance', 1, 'active'),
    ('Account Opening', 'Opening and registration of new customer accounts', 1, 'active'),
    ('Cash Services', 'Cash deposits, withdrawals and related services', 1, 'active'),
    ('Loan Application', 'Loan applications and loan-related enquiries', 2, 'active'),
    ('Document Verification', 'Verification and processing of customer documents', 1, 'active'),
    ('Complaints and Feedback', 'Handling customer complaints and service feedback', 2, 'active');
	INSERT INTO counters
    (counter_number, counter_name, status)
VALUES
    (1, 'Customer Support Counter', 'available'),
    (2, 'Account Services Counter', 'available'),
    (3, 'Cash Services Counter', 'available'),
    (4, 'Loans Counter', 'available'),
    (5, 'General Services Counter', 'available');

INSERT INTO counter_services (counter_id, service_id)
SELECT c.counter_id, s.service_id
FROM counters c
JOIN services s ON
    (c.counter_number = 1 AND s.service_id IN (1, 6)) OR
    (c.counter_number = 2 AND s.service_id IN (2, 5)) OR
    (c.counter_number = 3 AND s.service_id = 3) OR
    (c.counter_number = 4 AND s.service_id = 4) OR
    (c.counter_number = 5);

INSERT INTO system_settings
    (setting_key, setting_value, data_type, description)
VALUES
    ('organisation_name', 'QueueFlow Bank', 'text', 'Name printed on tickets and reports'),
    ('ticket_prefix', 'A', 'text', 'Prefix used for daily ticket numbers'),
    ('default_service_minutes', '10', 'integer', 'Expected minutes per customer'),
    ('recall_seconds', '30', 'integer', 'Seconds before a called ticket can be recalled'),
    ('max_recall_attempts', '2', 'integer', 'Recalls allowed before no-show'),
    ('display_refresh_seconds', '5', 'integer', 'Fallback display refresh period'),
    ('opening_time', '08:00', 'time', 'Daily opening time'),
    ('closing_time', '17:00', 'time', 'Daily closing time'),
    ('priority_enabled', 'true', 'boolean', 'Whether priority affects queue order');
	SELECT user_id, full_name, username, role_id, status
FROM users
ORDER BY user_id;
SELECT * FROM services;
SELECT * FROM counters;
SELECT * FROM services
ORDER BY service_id;
SELECT * FROM counters
ORDER BY counter_id;
INSERT INTO customers (full_name, phone_number, email)
SELECT
    'Customer ' || LPAD(n::TEXT, 3, '0'),
    '07' || LPAD((11000000 + n)::TEXT, 8, '0'),
    'customer' || n || '@qms.local'
FROM generate_series(1, 100) AS n;
SELECT COUNT(*) AS total_customers
FROM customers;
SELECT *
FROM customers
ORDER BY customer_id;
INSERT INTO tickets
    (
        ticket_number,
        customer_id,
        service_id,
        priority,
        status,
        issued_at,
        called_at,
        service_started_at,
        completed_at,
        business_date,
        display_number
    )
SELECT
    'A' || LPAD(n::TEXT, 3, '0') AS ticket_number,

    ((n - 1) % 100) + 1 AS customer_id,

    ((n - 1) % 6) + 1 AS service_id,

    CASE
        WHEN n % 10 = 0 THEN 2
        ELSE 1
    END AS priority,

    CASE
        WHEN n <= 150 THEN 'completed'
        WHEN n <= 170 THEN 'skipped'
        WHEN n <= 185 THEN 'cancelled'
        WHEN n <= 195 THEN 'called'
        ELSE 'waiting'
    END AS status,

    TIMESTAMP '2026-08-11 08:00:00'
        + ((n - 1) * INTERVAL '3 minutes') AS issued_at,

    CASE
        WHEN n <= 170 OR n BETWEEN 195 AND 200
        THEN TIMESTAMP '2026-08-11 08:00:00'
             + ((n - 1) * INTERVAL '3 minutes')
             + INTERVAL '15 minutes'
        ELSE NULL
    END AS called_at,

    CASE
        WHEN n <= 150
        THEN TIMESTAMP '2026-08-11 08:00:00'
             + ((n - 1) * INTERVAL '3 minutes')
             + INTERVAL '18 minutes'
        ELSE NULL
    END AS service_started_at,

    CASE
        WHEN n <= 150
        THEN TIMESTAMP '2026-08-11 08:00:00'
             + ((n - 1) * INTERVAL '3 minutes')
             + INTERVAL '25 minutes'
        ELSE NULL
    END AS completed_at,

    DATE '2026-08-11' AS business_date,

    n AS display_number

FROM generate_series(1, 200) AS n;
SELECT status, COUNT(*) AS total
FROM tickets
GROUP BY status
ORDER BY status;
INSERT INTO queue_events
    (ticket_id, user_id, event_type, event_time, notes)
SELECT
    ticket_id,
    CASE
        WHEN status = 'waiting' THEN NULL
        ELSE ((ticket_id - 1) % 6) + 3
    END AS user_id,
    CASE
        WHEN status = 'completed' THEN 'completed'
        WHEN status = 'skipped' THEN 'skipped'
        WHEN status = 'cancelled' THEN 'cancelled'
        WHEN status = 'called' THEN 'called'
        ELSE 'issued'
    END AS event_type,
    COALESCE(called_at, issued_at) AS event_time,
    CASE
        WHEN status = 'completed' THEN 'Customer service completed successfully'
        WHEN status = 'skipped' THEN 'Customer did not respond when called'
        WHEN status = 'cancelled' THEN 'Ticket cancelled'
        WHEN status = 'called' THEN 'Customer called to service counter'
        ELSE 'Ticket issued and customer joined the queue'
    END AS notes
FROM tickets;
SELECT event_type, COUNT(*) AS total
FROM queue_events
GROUP BY event_type
ORDER BY event_type;
INSERT INTO service_records
    (
        ticket_id,
        counter_id,
        staff_id,
        started_at,
        completed_at,
        service_notes
    )
SELECT
    ticket_id,

    ((ticket_id - 1) % 5) + 1 AS counter_id,

    ((ticket_id - 1) % 6) + 3 AS staff_id,

    service_started_at AS started_at,

    completed_at,

    CASE
        WHEN service_id = 1 THEN 'Customer enquiry handled'
        WHEN service_id = 2 THEN 'Account opening service completed'
        WHEN service_id = 3 THEN 'Cash service completed'
        WHEN service_id = 4 THEN 'Loan application processed'
        WHEN service_id = 5 THEN 'Customer documents verified'
        WHEN service_id = 6 THEN 'Complaint or feedback handled'
        ELSE 'Service completed'
    END AS service_notes

FROM tickets
WHERE status = 'completed';
INSERT INTO notifications
    (ticket_id, notification_type, message, is_read, created_at)
SELECT
    ticket_id,

    CASE
        WHEN status = 'waiting' THEN 'queue_update'
        WHEN status = 'called' THEN 'customer_called'
        WHEN status = 'completed' THEN 'service_completed'
    END AS notification_type,

    CASE
        WHEN status = 'waiting'
            THEN 'Your ticket is currently waiting in the queue.'
        WHEN status = 'called'
            THEN 'Your ticket has been called. Please proceed to the service counter.'
        WHEN status = 'completed'
            THEN 'Your service has been completed. Thank you for using our service.'
    END AS message,

    CASE
        WHEN status = 'completed' THEN TRUE
        ELSE FALSE
    END AS is_read,

    COALESCE(called_at, completed_at, issued_at) AS created_at

FROM tickets
WHERE status IN ('waiting', 'called', 'completed');
INSERT INTO feedback
    (ticket_id, rating, comments, submitted_at)
SELECT
    ticket_id,

    CASE
        WHEN ticket_id % 10 IN (0, 1) THEN 3
        WHEN ticket_id % 10 IN (2, 3) THEN 4
        WHEN ticket_id % 10 IN (4, 5, 6) THEN 5
        WHEN ticket_id % 10 = 7 THEN 2
        ELSE 4
    END AS rating,

    CASE
        WHEN ticket_id % 10 IN (0, 1)
            THEN 'The service was satisfactory.'
        WHEN ticket_id % 10 IN (2, 3)
            THEN 'The waiting time was reasonable and staff were helpful.'
        WHEN ticket_id % 10 IN (4, 5, 6)
            THEN 'Excellent service and a well organized queue.'
        WHEN ticket_id % 10 = 7
            THEN 'The waiting time was longer than expected.'
        ELSE
            'Good service and clear queue instructions.'
    END AS comments,

    completed_at + INTERVAL '5 minutes' AS submitted_at

FROM tickets
WHERE status = 'completed'
  AND ticket_id <= 50;
  SELECT
    rating,
    COUNT(*) AS total
FROM feedback
GROUP BY rating
ORDER BY rating;
SELECT
    t.ticket_number,
    c.full_name AS customer,
    s.service_name,
    t.priority,
    t.status,
    t.issued_at
FROM tickets t
JOIN customers c
    ON t.customer_id = c.customer_id
JOIN services s
    ON t.service_id = s.service_id
ORDER BY t.ticket_id
LIMIT 20;
SELECT
    t.ticket_number,
    c.full_name AS customer,
    co.counter_name,
    u.full_name AS staff_member,
    sr.started_at,
    sr.completed_at,
    EXTRACT(EPOCH FROM (sr.completed_at - sr.started_at)) / 60
        AS service_time_minutes
FROM service_records sr
JOIN tickets t
    ON sr.ticket_id = t.ticket_id
JOIN customers c
    ON t.customer_id = c.customer_id
JOIN counters co
    ON sr.counter_id = co.counter_id
JOIN users u
    ON sr.staff_id = u.user_id
ORDER BY sr.service_record_id
LIMIT 20;
SELECT
    t.ticket_number,
    c.full_name AS customer,
    f.rating,
    f.comments
FROM feedback f
JOIN tickets t
    ON f.ticket_id = t.ticket_id
JOIN customers c
    ON t.customer_id = c.customer_id
ORDER BY f.feedback_id;
SELECT current_database();
-- =====================================================
-- QUEUE MANAGEMENT SYSTEM: SCHEMA ENHANCEMENTS
-- =====================================================

-- The valid user-status constraint is declared directly in CREATE TABLE users.


-- Waiting queue report.
CREATE OR REPLACE VIEW waiting_queue_view AS
SELECT
    t.ticket_id,
    t.ticket_number,
    c.full_name AS customer_name,
    s.service_name,
    t.priority,
    t.status,
    t.issued_at
FROM tickets t
JOIN customers c
    ON c.customer_id = t.customer_id
JOIN services s
    ON s.service_id = t.service_id
WHERE t.status = 'waiting';


-- Active tickets assigned to service counters.
CREATE OR REPLACE VIEW active_queue_view AS
SELECT
    t.ticket_id,
    t.ticket_number,
    c.full_name AS customer_name,
    s.service_name,
    t.status,
    co.counter_number,
    co.counter_name,
    u.full_name AS staff_name,
    t.called_at,
    t.service_started_at
FROM tickets t
JOIN customers c
    ON c.customer_id = t.customer_id
JOIN services s
    ON s.service_id = t.service_id
JOIN service_records sr
    ON sr.ticket_id = t.ticket_id
JOIN counters co
    ON co.counter_id = sr.counter_id
JOIN users u
    ON u.user_id = sr.staff_id
WHERE t.status IN ('called', 'serving');


-- Dashboard summary.
CREATE OR REPLACE VIEW dashboard_summary_view AS
SELECT
    COUNT(*) FILTER (WHERE status = 'waiting') AS waiting,
    COUNT(*) FILTER (WHERE status = 'called') AS called,
    COUNT(*) FILTER (WHERE status = 'serving') AS serving,
    COUNT(*) FILTER (WHERE status = 'completed') AS completed,
    COUNT(*) FILTER (WHERE status = 'skipped') AS skipped,
    COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled
FROM tickets;


-- Service performance report.
CREATE OR REPLACE VIEW service_performance_view AS
SELECT
    s.service_id,
    s.service_name,
    COUNT(sr.service_record_id) AS customers_served,
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (sr.completed_at - sr.started_at)) / 60
        )::NUMERIC,
        2
    ) AS average_service_minutes
FROM services s
LEFT JOIN tickets t
    ON t.service_id = s.service_id
LEFT JOIN service_records sr
    ON sr.ticket_id = t.ticket_id
    AND sr.completed_at IS NOT NULL
GROUP BY s.service_id, s.service_name;
SELECT * FROM waiting_queue_view;
SELECT * FROM active_queue_view;
SELECT * FROM dashboard_summary_view;
SELECT * FROM service_performance_view;


-- =====================================================
-- PRESENTATION: DATABASE COLUMNS, KEYS AND FRAMEWORK
-- =====================================================
-- The following SELECT statements are read-only and can be executed safely
-- against the existing Queue Management System database.

-- A. Display every column in the 12 application tables.
SELECT
    table_name,
    ordinal_position AS column_number,
    column_name,
    data_type,
    is_nullable,
    column_default
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'roles',
      'users',
      'customers',
      'services',
      'counters',
      'counter_services',
      'tickets',
      'queue_events',
      'service_records',
      'notifications',
      'feedback',
      'system_settings'
  )
ORDER BY table_name, ordinal_position;


-- B. Display the primary key of every table.
SELECT
    tc.table_name,
    kcu.column_name AS primary_key_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON kcu.constraint_name = tc.constraint_name
   AND kcu.constraint_schema = tc.constraint_schema
WHERE tc.table_schema = 'public'
  AND tc.constraint_type = 'PRIMARY KEY'
ORDER BY tc.table_name, kcu.ordinal_position;


-- C. Display every foreign-key relationship.
SELECT
    tc.table_name AS child_table,
    kcu.column_name AS foreign_key_column,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column,
    tc.constraint_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON kcu.constraint_name = tc.constraint_name
   AND kcu.constraint_schema = tc.constraint_schema
JOIN information_schema.constraint_column_usage ccu
    ON ccu.constraint_name = tc.constraint_name
   AND ccu.constraint_schema = tc.constraint_schema
WHERE tc.table_schema = 'public'
  AND tc.constraint_type = 'FOREIGN KEY'
ORDER BY tc.table_name, kcu.column_name;


-- D. Database relationship framework.
--
-- roles 1 -------- many users
-- customers 1 ---- many tickets
-- services 1 ----- many tickets
-- counters many -- many services (through counter_services)
-- tickets 1 ------ many queue_events
-- users 1 -------- many queue_events
-- tickets 1 ------ 0 or 1 service_records
-- counters 1 ----- many service_records
-- users 1 -------- many service_records
-- tickets 1 ------ many notifications
-- tickets 1 ------ 0 or 1 feedback
-- system_settings stores independent configuration values.
--
-- Application framework:
-- React interfaces
--      -> REST API and WebSocket
-- Node.js and Express backend
--      -> parameterized SQL, transactions and connection pooling
-- PostgreSQL database
--      -> tables, constraints, views, indexes and reports
