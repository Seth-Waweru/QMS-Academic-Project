# Milestone 5 — Test Plan

## Objective

Verify that the Queue Management System operates correctly across utility logic, REST endpoints, PostgreSQL relationships, queue transitions, and React interfaces.

## Test environment

- PostgreSQL database managed through pgAdmin 4
- Node.js and Express backend on port 5000
- React/Vite frontend on port 5173
- Browser-based interface verification

## Testing levels

1. Unit tests for identifiers, ticket formatting, waiting-time calculation, and feedback validation.
2. Integration tests for Express, PostgreSQL, services, dashboard data, and validation responses.
3. Queue workflow tests for call, recall, start, skip, and completion.
4. Ticket-generation tests for unique numbering and queue-status calculation.
5. Dashboard tests for statistics, staff, counters, waiting tickets, and recent completions.
6. Frontend build and responsive interface verification.

## How to run

Keep the backend running, then execute:

```powershell
cd C:\Users\USER\Downloads\QMS-Academic-Project\backend
npm test
```

Verify the frontend build with:

```powershell
cd C:\Users\USER\Downloads\QMS-Academic-Project\frontend
npm run build
```
