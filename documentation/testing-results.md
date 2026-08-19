# Milestone 5 — Testing Results

Test date: 19 August 2026

## Automated test summary

Command: `cd backend && npm test`

| Category | Tests | Passed | Failed |
|---|---:|---:|---:|
| Unit testing | 4 | 4 | 0 |
| API and integration testing | 17 | 17 | 0 |
| Total | 21 | 21 | 0 |

## Unit tests

| Test | Expected result | Actual result |
|---|---|---|
| Database ID validation | Accept positive integers only | Passed |
| Ticket-number formatting | Produce A001, A206, and A1200 formats | Passed |
| Waiting-time calculation | Multiply queue position by average service duration | Passed |
| Feedback-rating validation | Accept integer ratings from 1 to 5 only | Passed |

## API and integration tests

| Test | Expected result | Actual result |
|---|---|---|
| Express health endpoint | HTTP 200 and backend-running message | Passed |
| PostgreSQL connection | Success response and database time | Passed |
| Active services | Return an array containing only active services | Passed |
| Dashboard overview | Return all six dashboard sections | Passed |
| Waiting-time prediction | Return a range, sample count, compatible counters and confidence | Passed |
| Queue ordering | Priority descending, then issue time ascending | Passed |
| Customer validation | Missing full name returns HTTP 400 | Passed |
| Ticket validation | Invalid customer/service IDs return HTTP 400 | Passed |
| Call-next validation | Missing counter/staff IDs return HTTP 400 | Passed |
| Feedback validation | Rating outside 1–5 returns HTTP 400 | Passed |
| Report generation | Return summary and performance sections | Passed |
| Report date validation | Reject a reversed date range | Passed |
| Public display access | Return sanitized queue data without login | Passed |
| Dashboard authorization | Reject unauthenticated access with HTTP 401 | Passed |
| Registration validation | Reject weak staff passwords | Passed |
| Recovery privacy | Do not disclose unknown accounts | Passed |
| Reset-token validation | Reject invalid or expired reset tokens | Passed |

## Queue workflow test

The operational workflow was tested with the academic database:

- A200: waiting → called → serving → completed.
- A196: waiting → called → recalled → skipped.
- Counter 1 changed to busy when a ticket was called and returned to available after completion/skip.
- Corresponding `queue_events` and `service_records` changes were committed transactionally.

Result: Passed.

## Ticket generation test

- A206 was generated using the PostgreSQL ticket ID sequence.
- A207–A212 were subsequently generated without duplicate ticket numbers.
- Customer ticket status returned queue position and estimated waiting time.

Result: Passed.

## Dashboard and display test

- Consolidated dashboard endpoint returned statistics, waiting tickets, active tickets, counters, staff, and recent completions.
- Public display showed every waiting ticket and refreshed every five seconds.
- Priority-level tickets appeared before normal tickets.

Result: Passed.

## Frontend verification

The React production build completed successfully. Customer, staff, and public-display routes were opened against the same Express API.

Result: Passed.

## Overall conclusion

All automated tests passed. The implemented prototype satisfies the required queue, ticket, dashboard, database-integration, and frontend workflows. Screenshots of the test terminal and the three interfaces should be added to `documentation/screenshots/` for presentation and final-report evidence.
