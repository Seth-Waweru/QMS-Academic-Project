# Queue Management System REST API

Base URL: `http://localhost:5000/api`

## Customer operations

- `POST /customers` — register a customer.
- `POST /tickets` — issue a validated queue ticket.
- `GET /tickets/:id/status` — retrieve live status, queue position, counter, and estimated wait.
- `POST /feedback` — submit one rating for a completed ticket.

## Queue operations

- `GET /services` — list active services.
- `GET /tickets/waiting` — list waiting tickets.
- `GET /tickets/active` — list tickets assigned to counters.
- `POST /tickets/call-next` — assign the highest-priority oldest ticket.
- `POST /tickets/:id/recall` — recall a ticket.
- `POST /tickets/:id/start` — begin service.
- `POST /tickets/:id/skip` — skip a called ticket.
- `POST /tickets/:id/complete-workflow` — complete a serving ticket.

## Staff dashboard

- `GET /dashboard/overview` — return statistics, waiting and active tickets, counters, staff, and recent completions in one response.
- `GET /counters` — list counters.
- `GET /staff` — list active staff users.

All write operations use parameterized PostgreSQL queries. Multi-table queue transitions use database transactions.
