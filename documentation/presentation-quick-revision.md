# Queue Management System — Quick Presentation Revision

**Student:** Seth Waweru  
**Admission number:** BCISLMR161323

## Milestone 2 — Database Design

We identified the data required by the Queue Management System and produced the ER diagram and relational schema. The design established relationships between customers, tickets, services, counters, users, roles, service records, feedback, notifications, and queue events. It was normalized to reduce duplication and used primary keys, foreign keys, unique constraints, check constraints, and appropriate data types. The final revised design contains twelve tables, including `counter_services` for assigning several services to counters and `system_settings` for configurable values.

## Milestone 3 — Database Implementation

We implemented the twelve-table design in PostgreSQL through pgAdmin and populated it with realistic demonstration data. The implementation includes six services, five counters, users, customers, tickets, service records, feedback, queue events, notifications, counter-service mappings, and system settings. We verified the relationships using joins and tested constraints using valid and invalid data. Reporting views were added for the waiting queue and dashboard summary, and a final SQL backup was produced.

## Milestone 5 — Testing

We tested utility functions, API endpoints, PostgreSQL integration, authentication, queue ordering, ticket generation, predictive waiting-time fields, feedback validation, reports, and the complete ticket workflow. Manual testing followed tickets through waiting, called, serving, completed, recalled, and skipped states. The latest automated result was 21 tests passed and 0 failed. The React production build also completed successfully.

## Milestone 6 — Optimization

We added ten PostgreSQL indexes for frequently filtered, ordered, and joined columns. Query-planner statistics were refreshed using `ANALYZE`. The backend uses parameterized queries, connection pooling, query timeouts, database reporting views, SQL aggregation, and concurrent dashboard queries. Static service data is cached for sixty seconds, while live queue data remains uncached. WebSockets provide immediate queue-change notifications, with five-second polling as a fallback. PostgreSQL row locking and `SKIP LOCKED` allow counters to operate simultaneously without calling the same ticket. A twenty-request dashboard benchmark recorded an average response time of 20.8 milliseconds.

---

## Most Likely Lecturer Questions

### 1. What problem does your system solve?

It replaces an unclear manual queue with digital tickets, an ordered waiting line, automatic counter and staff assignment, live customer calls, waiting-time estimates, feedback, and management reports.

### 2. Who uses the system?

Customers request and monitor tickets. Staff call and serve customers. The public queue display announces called tickets. Administrators manage staff, services, counters, settings, audit records, and reports.

### 3. Why did you choose PostgreSQL?

PostgreSQL provides relationships, constraints, transactions, views, indexes, aggregation, and concurrency controls. These help keep related ticket, customer, staff, and counter records consistent.

### 4. How many tables are in the database?

There are twelve: roles, users, customers, services, counters, counter_services, tickets, queue_events, service_records, notifications, feedback, and system_settings.

### 5. How is a customer identified, and can one customer have several tickets?

The database identifies a customer using the generated `customer_id`, not their name. One customer can have many tickets because the relationship is one-to-many.

### 6. Explain the complete ticket workflow.

The customer enters their details and selects a service. The system creates a ticket and places it in the waiting queue. A compatible available counter calls it and an available staff member is assigned. Staff starts and completes the service. The counter then becomes available, and the customer may submit feedback.

### 7. How is the next ticket selected?

The query selects a waiting ticket compatible with the counter. Higher-priority tickets come first, followed by earlier tickets within the same priority level.

### 8. Can all five counters work simultaneously?

Yes. Each counter operates independently. PostgreSQL transactions and `FOR UPDATE SKIP LOCKED` prevent two counters from selecting the same ticket or staff member.

### 9. How is staff assigned?

The system automatically selects an active staff member who is not already serving another customer. It gives preference to the available staff member with the lowest historical workload.

### 10. How do live updates work?

The Express backend broadcasts queue changes through WebSockets. The frontend reacts immediately, while five-second polling acts as a fallback synchronization mechanism.

### 11. How is waiting time estimated?

The system uses the historical median duration for the selected service, customers ahead, active remaining work, compatible counters, and available historical samples. It returns a time range and confidence level. It is an estimate rather than a guaranteed time.

### 12. Why does the service timer start at zero?

Calling a customer starts only the response countdown. The actual service timer remains "Not started" until staff clicks Start. It then begins at approximately `00:00` using `service_started_at`.

### 13. How can a customer retrieve and rate an earlier ticket?

The customer opens Find Ticket and enters the ticket number and issue date. If the ticket is completed, the page displays the one-to-five-star rating form and optional comments box.

### 14. How is feedback calculated?

Average rating equals total rating points divided by responses. Response rate equals feedback responses divided by completed services, multiplied by 100. When there are no responses, the report shows "No feedback."

### 15. What reports can the administrator produce?

The report includes ticket totals, status totals, average waiting and service times, service performance, staff performance, counter performance, feedback rating, response rate, and daily volume. It can be printed, saved as PDF, or downloaded as CSV.

### 16. How are passwords protected?

Passwords are hashed using Node.js `crypto.scrypt` with an individual random salt. The system uses `timingSafeEqual` during verification and never stores plain-text passwords.

### 17. How do you prevent SQL injection?

The backend uses parameterized queries with placeholders such as `$1` and `$2`, keeping user input separate from SQL instructions.

### 18. How was the system tested?

We used unit tests, API integration tests, database checks, security tests, manual workflow testing, and a React production build. The latest automated result was 21 passed and 0 failed.

### 19. How was the system optimized?

We used indexes, `ANALYZE`, connection pooling, parameterized and explicit-column queries, database views, SQL aggregation, concurrent dashboard queries, caching for static services, WebSocket notifications, polling fallback, and API benchmarking.

### 20. What are the current limitations?

It is a local academic prototype. It does not send real SMS messages, does not yet support multiple branches, and stores login sessions in memory. Production deployment would require HTTPS, persistent sessions, automated backups, monitoring, and secure cloud hosting.

### 21. What would you improve in the future?

I would add cloud deployment, persistent sessions, multi-branch support, real email or SMS integration, pagination for large historical records, accessibility testing, automated backup verification, and deeper performance monitoring.

### 22. What is the strongest feature of the project?

The strongest feature is the integrated multi-counter workflow. It combines automatic ticket and staff assignment, PostgreSQL concurrency control, live displays, service timing, feedback, audit records, and management reporting in one system.

---

## Demonstration Order

1. Show the welcome page and user portals.
2. Issue a customer ticket.
3. Show it in the waiting queue and public display.
4. Call it from an available counter.
5. Show the call notification and assigned counter.
6. Start and complete the service.
7. Retrieve the ticket through Find Ticket and submit feedback.
8. Open the administrator report.
9. Show the test result if requested.

## Final Reminder

Understand the ticket workflow instead of memorizing every sentence. If asked about a limitation, state it honestly and explain the appropriate future improvement.
