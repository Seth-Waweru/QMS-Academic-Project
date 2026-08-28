# Queue Management System

An academic Queue Management System developed for a Bachelor of Computer Information Systems project. The prototype manages customer registration, ticket issuance, priority queues, counter assignment, service processing, public queue display, and feedback.

## Technology stack

- PostgreSQL and pgAdmin 4
- Node.js and Express.js
- React with Vite
- PostgreSQL `pg` driver
- React Router
- HTML and responsive CSS

## System interfaces

The React application provides three lecturer-required interfaces:

1. **Customer interface** — register, select a service, receive a ticket, view queue position, estimated waiting time, and live status, then submit feedback.
2. **Unified staff dashboard** — manage queue operations and open reports/analytics from tabs in one workspace.
3. **Public queue display** — show the active ticket, counter number, and all waiting tickets with automatic five-second updates.
4. **Management reports** — filter operational results by date, review performance, print/save PDF, and export CSV.

All interfaces use one Express API and one PostgreSQL database.

## Database

The database contains ten related tables:

1. `roles`
2. `users`
3. `customers`
4. `services`
5. `counters`
6. `tickets`
7. `queue_events`
8. `service_records`
9. `notifications`
10. `feedback`

Ticket transitions update related database tables through PostgreSQL transactions.

## Project structure

```text
QMS-Academic-Project/
├── backend/
│   ├── config/
│   ├── controllers/
│   ├── routes/
│   ├── tests/
│   ├── utils/
│   ├── .env
│   └── server.js
├── frontend/
│   ├── src/
│   │   ├── pages/
│   │   └── services/
│   └── .env
├── documentation/
└── README.md
```

## Environment configuration

Create `backend/.env` with values matching the local PostgreSQL installation:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=your_database_name
DB_USER=postgres
DB_PASSWORD=your_password
PORT=5000
```

The frontend uses:

```env
VITE_API_URL=http://localhost:5000/api
```

Do not commit database passwords or `.env` files.

## Installation

Install backend dependencies:

```powershell
cd backend
npm install
```

Install frontend dependencies:

```powershell
cd frontend
npm install
```

## Running the system

Start the backend:

```powershell
cd C:\Users\USER\Downloads\QMS-Academic-Project\backend
node server.js
```

Start the frontend in another terminal:

```powershell
cd C:\Users\USER\Downloads\QMS-Academic-Project\frontend
npm run dev
```

Open the application:

- Home: `http://127.0.0.1:5173/`
- Customer: `http://127.0.0.1:5173/customer`
- Staff: `http://127.0.0.1:5173/staff`
- Queue display: `http://127.0.0.1:5173/display`
- Reports: available from the **Reports & Analytics** tab in the Staff Dashboard. The direct `/reports` link remains supported.

## Main API endpoints

The API base address is `http://localhost:5000/api`.

### Customer and ticket operations

- `POST /customers`
- `POST /tickets`
- `GET /tickets/:id/status`
- `POST /feedback`

### Queue operations

- `GET /services`
- `GET /tickets/waiting`
- `GET /tickets/active`
- `POST /tickets/call-next`
- `POST /tickets/:id/recall`
- `POST /tickets/:id/start`
- `POST /tickets/:id/skip`
- `POST /tickets/:id/complete-workflow`

### Staff dashboard

- `GET /dashboard/overview`
- `GET /counters`
- `GET /staff`

### Authentication

- `POST /auth/login`
- `GET /auth/me`
- `POST /auth/logout`

### Reports

- `GET /reports/summary`

See [API documentation](documentation/api-endpoints.md) for additional details.

## Ticket lifecycle

```text
waiting → called → serving → completed
              └──→ skipped

waiting → cancelled
```

Every operational transition creates a corresponding queue event. Counter and service-record data are updated when appropriate.

## Lecturer milestone progress

### Milestone 1 — Complete

- Problem analysis
- Proposed solution
- PowerPoint presentation

### Milestone 2 — Complete

- ER diagram
- Relational schema
- Database relationships
- SQL table definitions

### Milestone 3 — Complete

- Twelve PostgreSQL tables implemented
- Relationships demonstrated
- Realistic sample data populated

### Milestone 4 — Complete

- Express backend and REST API
- React frontend
- Customer interface
- Staff dashboard
- Public queue display
- Complete ticket workflow
- Five simultaneous service counters using the M/M/c model
- Automatic workload-balanced staff assignment and live service timers
- Automatic counter reopening after completion or skip
- Priority ordering
- Queue position and estimated waiting time
- Feedback submission
- Date-filtered operational reporting
- Print/PDF and CSV report output
- Responsive interface
- Password-protected staff dashboard and reports
- Salted password hashing and expiring staff sessions
- Individual staff registration with unique usernames
- Show/Hide password controls and one-time password recovery
- Automatic five-second display and ticket-status updates

### Milestone 5 — Complete

- Unit tests
- API integration tests
- Queue workflow tests
- Ticket-generation tests
- Dashboard tests
- Frontend production-build verification

Latest verified automated result:

```text
Tests: 21
Passed: 21
Failed: 0
```

See the [test plan](documentation/milestone-5-test-plan.md) and [testing results](documentation/testing-results.md).

### Milestone 6 — Complete

- Twelve PostgreSQL performance indexes applied
- Database connection pool and timeouts configured
- PostgreSQL query-planner statistics refreshed
- Consolidated dashboard response retained
- Static services request cached for 60 seconds
- Repeatable optimization and benchmark commands added
- Twenty-request dashboard benchmark averaged 20.8 ms
- All 21 regression tests and the React build passed
- Dashboard summary and waiting-queue queries use PostgreSQL reporting views
- Customer, staff, and display interfaces received a unified visual refresh

See the [optimization results](documentation/milestone-6-optimization.md).

### Milestone 7 — Complete

- Final academic report prepared in LaTeX and compiled as `queue_management_system_final_report.pdf`

## Running the automated tests

Keep the backend server running, then use:

```powershell
cd C:\Users\USER\Downloads\QMS-Academic-Project\backend
npm test
```

Expected result:

```text
21 tests passed
0 tests failed
```

Verify the React production build with:

```powershell
cd C:\Users\USER\Downloads\QMS-Academic-Project\frontend
npm run build
```

## Prototype scope

AI, IoT, SMS integration, multi-branch operation, persistent production sessions, and production deployment are retained as future enhancements. The implemented prototype uses WebSockets for immediate queue updates, five-second polling as a fallback, predictive waiting-time analytics, and secure in-memory staff sessions.

## Academic staff login

```text
Username: mary.staff
Password: Staff@2026
```

See [staff authentication](documentation/staff-authentication.md). Change demonstration credentials before any real deployment.
# Final Queue Management Expansion (19 August 2026)

The approved final expansion is implemented. The database now contains 12 tables, adding `counter_services` and `system_settings`. The migration is stored in `backend/database/final-expansion.sql` and can be applied with `npm run expand-db` from the backend folder.

The Milestone 7 final report source is available in `final-report/main.tex`, with its bibliography in `final-report/references.bib` and Overleaf compilation instructions in `final-report/README.md`.

New operational features:

- Administrator tab for approving or disabling staff accounts, editing settings, assigning services to counters, and reviewing the audit trail.
- The separate Administrator Portal includes date-filtered Management Reports with operational KPIs, service/staff/counter performance, feedback, CSV download, and clean Print / Save PDF output.
- New staff registrations begin as `pending` and cannot sign in until an administrator approves them.
- Each counter calls only tickets for services assigned to that counter; Counter 5 is initially configured as the flexible counter.
- Customer-facing ticket numbers restart each business day (`A001`, `A002`, and so on), while the internal `ticket_id` remains globally unique.
- Public **Find Ticket** page supports ticket number/date lookup and clean browser printing.
- Called tickets use a 30-second customer-response countdown before Recall or No-show becomes available.
- WebSocket events update the staff dashboard and public display immediately, with five-second polling retained as a fallback.
- The public display plays a short alert when a new ticket is called when browser audio permission allows it.
- When a counter summons a customer, the public display presents a large nine-second animated popup showing the ticket number and destination counter, accompanied by a two-tone chime.
- Predictive waiting-time analytics uses completed records for the selected service, compatible active counters, current work and competing tickets ahead. Customers and the Staff Dashboard's Central Waiting Queue see an updating time range, sample size and confidence level; no database schema change is required.
- Existing reports, CSV export, print/PDF, automatic staff assignment, five simultaneous counters, authentication, password recovery, and feedback remain available.

Safety and submission files:

- `qms_database_backup_before_expansion.sql` is the preserved pre-expansion rollback backup. Do not delete it.
- `qms_database_final.sql` is the current final plain-format PostgreSQL backup containing the implemented schema and demonstration data.
- The matching revised Milestone 2 presentation is `Queue_Management_System_Milestone_2_Database_Design_Revised_v2.pptx` in the main project folder.
