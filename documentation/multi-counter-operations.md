# Five-Counter M/M/c Operations

The Staff Dashboard implements the proposal's multi-server M/M/c queue model with five service counters.

## Workflow

1. An available counter clicks **Call Next**.
2. The system automatically selects the least-used available staff member.
3. **Call Next** atomically selects the highest-priority oldest waiting ticket.
3. The ticket is assigned to the counter and staff member.
4. The counter changes from `available` to `busy`.
5. Staff may recall, start, or skip the ticket.
6. Starting service records the service start time and displays a live elapsed timer.
7. Clicking **Done · Open counter** completes the ticket and returns the counter to `available`.
8. The counter can immediately call another waiting customer.

## Concurrency safeguards

- A busy or offline counter cannot receive another ticket.
- A staff member already serving an active ticket cannot be assigned to another counter.
- Staff selection is workload-balanced and does not require customer or operator selection.
- If all staff members are busy, the ticket remains waiting and the counter remains available.
- Ticket selection uses a PostgreSQL transaction with `FOR UPDATE SKIP LOCKED`.
- Each active ticket has one unique `service_records` assignment.

## Verification

Five tickets were assigned simultaneously:

| Counter | Ticket |
|---:|---|
| 1 | A198 |
| 2 | A199 |
| 3 | A201 |
| 4 | A202 |
| 5 | A203 |

Verification result: five active tickets and five busy counters. All 17 regression tests and the React production build passed afterward.
