# Milestone 4 — Implementation

## Implemented architecture

- PostgreSQL database with ten related tables.
- Node.js and Express REST API.
- React frontend built with Vite.
- Customer kiosk, staff dashboard, and public queue display.

## Implemented workflow

Customer registration → service selection → ticket issuance → waiting queue → call and counter assignment → recall/start/skip/complete → feedback.

Ticket actions update `tickets`, `queue_events`, `service_records`, `counters`, and `notifications` where applicable.

## Real-time prototype behavior

Customer ticket status and the public display poll the API every five seconds. WebSockets and predictive analytics remain future enhancements, consistent with the agreed prototype scope.
