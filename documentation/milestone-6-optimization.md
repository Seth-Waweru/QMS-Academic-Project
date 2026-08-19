# Milestone 6 — Optimization Results

Optimization date: 19 August 2026

## PostgreSQL optimization

Ten performance indexes were added for frequently filtered, sorted, and joined columns:

- Partial priority/issue-time index for waiting tickets.
- Ticket status, customer, service, and completed-time indexes.
- Queue-event ticket/time and user indexes.
- Service-record counter and staff indexes.
- Notification ticket/read-status index.

`ANALYZE` was executed for `tickets`, `queue_events`, and `service_records` to refresh PostgreSQL query-planner statistics.

The migration is repeatable because every statement uses `CREATE INDEX IF NOT EXISTS`.

## Connection optimization

The PostgreSQL connection pool was configured with:

- Maximum 10 pooled connections.
- 30-second idle timeout.
- 5-second connection timeout.
- 10-second query timeout.
- Application name for database monitoring.
- Pool-level error handling.

## API optimization

- The Staff Dashboard continues to use one consolidated `/api/dashboard/overview` request instead of separate requests for each section.
- Independent dashboard queries execute concurrently.
- Parameterized queries and transactions remain in use.
- A reusable 20-request benchmark command was added.

### Benchmark result

| Measurement | Result |
|---|---:|
| Requests | 20 |
| Average | 20.8 ms |
| Minimum | 4.42 ms |
| Maximum | 291.38 ms |

The maximum includes initial connection/application warm-up. Subsequent local requests were substantially faster.

## Frontend optimization

- Active services are cached in the browser for 60 seconds because they change infrequently.
- Live queue information remains uncached and refreshes every five seconds.
- The Queue Display uses one consolidated response for active and waiting tickets.
- Responsive layouts and scrollable queue lists remain enabled for small screens and long queues.

## Regression verification

- Backend automated tests: 20 passed, 0 failed.
- React production build: passed.
- No queue workflow or API contract regressions were detected.

## Commands

Apply or reapply indexes:

```powershell
cd backend
npm run optimize-db
```

Benchmark the running API:

```powershell
npm run benchmark
```
