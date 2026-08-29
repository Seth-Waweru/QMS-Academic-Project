-- Queue Management System: clean 12-table PostgreSQL schema
-- Presentation copy only. The live database is already implemented.
-- Do not execute this file in the existing populated database.

-- 1. Roles define whether a user is a staff member or administrator.
CREATE TABLE roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- 2. Users store staff and administrator accounts.
CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role_id INTEGER NOT NULL REFERENCES roles(role_id),
    phone_number VARCHAR(20),
    email VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('pending', 'active', 'inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. Customers store the people who request queue tickets.
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    email VARCHAR(100),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 4. Services store the types of assistance offered.
CREATE TABLE services (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    priority_level INTEGER NOT NULL DEFAULT 1
        CHECK (priority_level >= 1),
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 5. Counters represent physical service positions.
CREATE TABLE counters (
    counter_id SERIAL PRIMARY KEY,
    counter_number INTEGER NOT NULL UNIQUE,
    counter_name VARCHAR(100) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'available'
        CHECK (status IN ('available', 'busy', 'offline')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 6. Counter services form the many-to-many service-routing table.
CREATE TABLE counter_services (
    counter_id INTEGER NOT NULL
        REFERENCES counters(counter_id) ON DELETE CASCADE,
    service_id INTEGER NOT NULL
        REFERENCES services(service_id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL DEFAULT 'active'
        CHECK (status IN ('active', 'inactive')),
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (counter_id, service_id)
);

-- 7. Tickets are the central records in the queue workflow.
CREATE TABLE tickets (
    ticket_id SERIAL PRIMARY KEY,
    ticket_number VARCHAR(20) NOT NULL,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    service_id INTEGER NOT NULL REFERENCES services(service_id),
    priority INTEGER NOT NULL DEFAULT 1 CHECK (priority >= 1),
    status VARCHAR(20) NOT NULL DEFAULT 'waiting'
        CHECK (status IN (
            'waiting', 'called', 'serving', 'completed',
            'skipped', 'cancelled'
        )),
    issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    called_at TIMESTAMP,
    service_started_at TIMESTAMP,
    completed_at TIMESTAMP,
    business_date DATE NOT NULL DEFAULT CURRENT_DATE,
    display_number INTEGER NOT NULL,
    UNIQUE (business_date, display_number)
);

-- 8. Queue events provide the audit trail for every ticket transition.
CREATE TABLE queue_events (
    event_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    user_id INTEGER REFERENCES users(user_id),
    event_type VARCHAR(20) NOT NULL
        CHECK (event_type IN (
            'issued', 'called', 'recalled', 'serving',
            'skipped', 'completed', 'cancelled'
        )),
    event_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

-- 9. Service records connect a served ticket to its counter and staff member.
CREATE TABLE service_records (
    service_record_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL UNIQUE REFERENCES tickets(ticket_id),
    counter_id INTEGER NOT NULL REFERENCES counters(counter_id),
    staff_id INTEGER NOT NULL REFERENCES users(user_id),
    started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP,
    service_notes TEXT,
    CHECK (completed_at IS NULL OR completed_at >= started_at)
);

-- 10. Notifications store customer-facing queue messages.
CREATE TABLE notifications (
    notification_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL REFERENCES tickets(ticket_id),
    notification_type VARCHAR(30) NOT NULL
        CHECK (notification_type IN (
            'ticket_issued', 'queue_update',
            'customer_called', 'service_completed'
        )),
    message TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 11. Feedback stores one rating for each completed ticket.
CREATE TABLE feedback (
    feedback_id SERIAL PRIMARY KEY,
    ticket_id INTEGER NOT NULL UNIQUE REFERENCES tickets(ticket_id),
    rating INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comments TEXT,
    submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 12. System settings store configurable application values.
CREATE TABLE system_settings (
    setting_key VARCHAR(80) PRIMARY KEY,
    setting_value TEXT NOT NULL,
    data_type VARCHAR(20) NOT NULL DEFAULT 'text'
        CHECK (data_type IN ('text', 'integer', 'boolean', 'time')),
    description VARCHAR(255),
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

