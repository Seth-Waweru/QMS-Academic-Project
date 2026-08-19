BEGIN;

-- Milestone 2 final expansion: routing, settings, approval and daily numbering.
ALTER TABLE users DROP CONSTRAINT IF EXISTS chk_users_status;
ALTER TABLE users ADD CONSTRAINT chk_users_status
  CHECK (status IN ('pending', 'active', 'inactive'));

CREATE TABLE IF NOT EXISTS counter_services (
  counter_id INTEGER NOT NULL REFERENCES counters(counter_id) ON DELETE CASCADE,
  service_id INTEGER NOT NULL REFERENCES services(service_id) ON DELETE CASCADE,
  status VARCHAR(20) NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'inactive')),
  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  PRIMARY KEY (counter_id, service_id)
);

INSERT INTO counter_services(counter_id, service_id)
SELECT c.counter_id, s.service_id
FROM counters c
JOIN services s ON
  (c.counter_number = 1 AND s.service_id IN (1,6)) OR
  (c.counter_number = 2 AND s.service_id IN (2,5)) OR
  (c.counter_number = 3 AND s.service_id = 3) OR
  (c.counter_number = 4 AND s.service_id = 4) OR
  (c.counter_number = 5)
ON CONFLICT DO NOTHING;

CREATE TABLE IF NOT EXISTS system_settings (
  setting_key VARCHAR(80) PRIMARY KEY,
  setting_value TEXT NOT NULL,
  data_type VARCHAR(20) NOT NULL DEFAULT 'text'
    CHECK (data_type IN ('text','integer','boolean','time')),
  description VARCHAR(255),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

INSERT INTO system_settings(setting_key,setting_value,data_type,description) VALUES
('organisation_name','QueueFlow Bank','text','Name printed on tickets and reports'),
('ticket_prefix','A','text','Prefix used for daily ticket numbers'),
('default_service_minutes','10','integer','Expected minutes per customer'),
('recall_seconds','30','integer','Seconds before a called ticket can be recalled'),
('max_recall_attempts','2','integer','Recalls allowed before no-show'),
('display_refresh_seconds','5','integer','Fallback display refresh period'),
('opening_time','08:00','time','Daily opening time'),
('closing_time','17:00','time','Daily closing time'),
('priority_enabled','true','boolean','Whether priority affects queue order')
ON CONFLICT (setting_key) DO NOTHING;

ALTER TABLE tickets ADD COLUMN IF NOT EXISTS business_date DATE;
ALTER TABLE tickets ADD COLUMN IF NOT EXISTS display_number INTEGER;

WITH numbered AS (
  SELECT ticket_id, issued_at::date AS issue_date,
         ROW_NUMBER() OVER (PARTITION BY issued_at::date ORDER BY issued_at,ticket_id)::int AS daily_number
  FROM tickets
)
UPDATE tickets t SET business_date=n.issue_date, display_number=n.daily_number
FROM numbered n WHERE n.ticket_id=t.ticket_id
  AND (t.business_date IS NULL OR t.display_number IS NULL);

ALTER TABLE tickets ALTER COLUMN business_date SET DEFAULT CURRENT_DATE;
ALTER TABLE tickets ALTER COLUMN business_date SET NOT NULL;
ALTER TABLE tickets ALTER COLUMN display_number SET NOT NULL;
ALTER TABLE tickets DROP CONSTRAINT IF EXISTS tickets_ticket_number_key;
ALTER TABLE tickets DROP CONSTRAINT IF EXISTS uq_tickets_daily_number;
ALTER TABLE tickets ADD CONSTRAINT uq_tickets_daily_number UNIQUE(business_date,display_number);
CREATE INDEX IF NOT EXISTS idx_counter_services_service ON counter_services(service_id,status);
CREATE INDEX IF NOT EXISTS idx_tickets_business_date ON tickets(business_date,display_number);

COMMIT;
