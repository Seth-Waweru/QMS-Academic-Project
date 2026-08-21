# Queue Management System

## Lecturer Viva and Presentation Questions with Suggested Answers

**Student:** Seth Waweru  
**Admission number:** BCISLMR161323  
**Institution:** St. Paul's University  
**School:** School of Communication and Computer Science

---

## Project Overview

### 1. What problem does this project solve?

The system reduces confusion and inefficiency associated with manual queues. It issues digital tickets, maintains an ordered waiting queue, assigns customers to compatible counters and available staff, estimates waiting time, displays live calls, collects feedback, and produces management reports.

### 2. What are the main objectives of the system?

The objectives are to digitize ticket issuance, organize customers fairly, support several counters simultaneously, provide live queue information, protect staff and administrative functions, record the complete service workflow, collect customer feedback, and generate useful operational reports.

### 3. Who are the users of the system?

The system has four user groups. Customers request and monitor tickets. Staff call and serve customers. A public queue display shows waiting and called tickets. Administrators manage staff accounts, services, counters, counter-service assignments, settings, audit records, and reports.

### 4. Why did you develop a web-based system?

A web system can be opened on customer kiosks, staff computers, administrative computers, and public-display screens without installing a different application on every device. It also allows all interfaces to communicate with the same backend and database.

### 5. What technologies did you use?

The frontend uses React. The backend uses Node.js and Express. PostgreSQL stores the operational data. REST APIs handle normal requests, while WebSockets notify open interfaces about queue changes. HTML, CSS, and JavaScript provide the user interface and interaction.

---

## Milestone 1: Problem Analysis and Proposal

### 6. How did you identify the need for this system?

Manual queues can cause uncertain waiting times, unclear service order, crowding, missed calls, and limited management information. The proposed system addresses these problems through digital ticketing, status tracking, live displays, and reporting.

### 7. What is the scope of the prototype?

The prototype supports one service location, several services, five counters, multiple staff accounts, a customer ticket interface, staff operations, a public display, an administrator portal, customer feedback, and management reporting.

### 8. What is outside the current scope?

Production cloud hosting, real SMS delivery, multi-branch operation, payment processing, enterprise identity integration, and permanent distributed session storage are outside the current academic prototype.

---

## Milestones 2 and 3: Database Design and Implementation

### 9. Why did you choose PostgreSQL?

PostgreSQL provides relational integrity, transactions, constraints, indexes, views, aggregation, concurrency controls, and reliable SQL support. These capabilities are suitable for a queue system in which related ticket, counter, staff, and service records must remain consistent.

### 10. How many tables are in the database?

There are twelve tables: roles, users, customers, services, counters, counter_services, tickets, queue_events, service_records, notifications, feedback, and system_settings.

### 11. What is the purpose of the tickets table?

It stores each queue ticket, including its internal ID, displayed ticket number, customer, requested service, priority, status, issue time, call time, service-start time, completion time, business date, and daily display number.

### 12. How is a customer identified?

The database identifies a customer using a generated customer_id. The customer does not need to know this internal value. Their name, phone number, and email are descriptive or contact information, but the customer ID is the primary key.

### 13. Can one customer have more than one ticket?

Yes. The relationship is one customer to many tickets. Every ticket belongs to one customer, while a customer may request different tickets during different visits or for different services.

### 14. Why should the customer's name not be the primary key?

Names are not guaranteed to be unique and can change or be entered differently. A generated numeric customer ID is stable and uniquely identifies each customer record.

### 15. What does the counter_services table do?

It implements the many-to-many relationship between counters and services. One counter can support several services, and one service can be offered by several counters.

### 16. What is the purpose of service_records?

Service records connect a ticket to the counter and staff member who handled it. They also store service start and completion times and optional service notes.

### 17. What is the purpose of queue_events?

Queue events provide an audit trail of important ticket transitions, such as issuance, calling, recall, service start, completion, cancellation, or skipping.

### 18. What database constraints are used?

The schema uses primary keys, foreign keys, unique constraints, required fields, status checks, rating checks, priority checks, and timestamp consistency checks. These prevent invalid relationships and invalid values from entering the database.

### 19. What is normalization, and how is it applied?

Normalization separates different subjects into related tables to reduce duplication and update anomalies. Customers, services, users, counters, tickets, feedback, and service records are stored separately and connected through keys.

### 20. How is a daily ticket number generated safely?

The application uses a PostgreSQL transaction and an advisory transaction lock before calculating the next daily display number. This prevents simultaneous requests from receiving the same number. The business date and display number also have a unique constraint.

---

## Milestone 4: Application Implementation

### 21. Explain the complete ticket workflow.

A customer enters their details and selects a service. The system creates the customer record and ticket. The ticket enters the waiting queue. An available compatible counter calls it and an available staff member is assigned automatically. Staff starts the service and later completes or skips it. The counter then returns to the available state. Every important transition is recorded.

### 22. How is the next ticket selected?

The system selects waiting tickets that are compatible with the requesting counter. Tickets are ordered by priority from highest to lowest and then by issue time from earliest to latest.

### 23. How do you stop two counters from calling the same ticket?

Ticket selection occurs in a database transaction using row locking with FOR UPDATE SKIP LOCKED. Once one counter locks a candidate ticket, another counter skips that locked row and selects a different ticket.

### 24. Can all five counters work simultaneously?

Yes. Each counter has its own status and active service record. PostgreSQL locking prevents duplicate assignment while allowing independent counters to process different customers concurrently.

### 25. How is a staff member selected?

The system chooses an active staff member who is not already handling a called or serving ticket. Among available staff, it prefers the person with the lowest historical workload. The customer does not select a staff member.

### 26. Can one counter perform more than one task?

Yes. The administrator assigns one or more services to a counter through counter-service mappings. The automatic ticket query only selects services supported by that counter.

### 27. What happens when a customer is called?

The ticket status becomes called, a counter and staff member are assigned, the counter becomes busy, and the event is stored. The public display shows a prominent call notification and counter number.

### 28. What is the difference between the response countdown and service timer?

The response countdown begins when a ticket is called and gives the customer time to approach the counter. The service timer remains marked "Not started" until staff clicks Start. It then begins at approximately 00:00 and measures actual service time.

### 29. How do live updates work?

The backend broadcasts queue-change events using WebSockets. Open customer, staff, and display interfaces react to those events. Five-second polling is retained as a fallback so an interface can recover if a WebSocket event is missed.

### 30. Why use both WebSockets and polling?

WebSockets provide immediate notifications with less repeated traffic. Polling provides resilience by periodically synchronizing the current state even after a temporary connection problem.

### 31. How can a customer retrieve a ticket after leaving the page?

The latest ticket is remembered in the same browser. Customers can also use Find Ticket and enter the ticket number and issue date to retrieve its current status.

### 32. When can a customer submit feedback?

Feedback is accepted only after the ticket is completed. The customer can use the completed live ticket or retrieve it through Find Ticket, choose a rating from one to five stars, add optional comments, and submit it.

### 33. Can a customer submit feedback more than once?

No. The database has a uniqueness rule for ticket feedback, and the API returns a conflict response if feedback has already been submitted for that ticket.

### 34. How is customer feedback calculated?

The average rating is the sum of submitted ratings divided by the number of responses. The response rate is the number of feedback responses divided by completed services, multiplied by 100. If there are no responses, the report displays "No feedback" rather than 0 out of 5.

### 35. Why can completed services have zero feedback?

Feedback is optional. A customer may leave without submitting it, or historical demonstration tickets may not have corresponding feedback records.

### 36. How is waiting time estimated?

The system uses the historical median duration of the requested service, compatible active counters, remaining active work, tickets ahead, priority order, and available historical sample size. It returns an estimated range and a confidence label.

### 37. Why use the median historical duration?

The median is less affected by unusually long or abandoned demonstration sessions than the arithmetic mean. If service-specific history is unavailable, the system uses an overall completed-service average or configured default.

### 38. Is the waiting-time estimate guaranteed?

No. It is an operational estimate. Actual time can change because service complexity, priority customers, counter availability, staff availability, and no-shows are unpredictable.

### 39. What reports can the administrator produce?

The management report contains ticket totals, status totals, average waiting time, average service time, service performance, staff performance, counter performance, feedback ratings, feedback response rate, and daily ticket volume.

### 40. What report formats are supported?

The administrator can view a date-filtered report, print it, save it as PDF using the browser's print function, or download relevant data as CSV.

---

## Security and Administration

### 41. Why are staff and administrator portals protected?

They contain operational controls and potentially confidential information. Public users must not be able to call tickets, manage staff, change services, or view administrative records.

### 42. How are passwords stored?

Passwords are not stored as plain text. The application uses Node.js crypto.scrypt with a random salt for each password and timingSafeEqual during verification.

### 43. How does the application prevent SQL injection?

The backend uses parameterized SQL queries with placeholders such as $1 and $2. User values are sent separately instead of being concatenated into SQL commands.

### 44. How are authenticated sessions managed?

A successful login creates a cryptographically random session token with an expiry time. Protected endpoints validate the token and the user's role before returning confidential data or permitting actions.

### 45. What is the limitation of the current session implementation?

Sessions are stored in application memory for the prototype. They disappear when the server restarts and are not shared across multiple backend servers. A production deployment would use a persistent secure session store.

### 46. How does password recovery work?

The user verifies the registered username and email. The system creates a one-time random reset token that expires after fifteen minutes and is deleted after successful use. A production system would deliver it through a trusted email or SMS provider.

### 47. What does the administrator control?

The administrator can approve or disable staff accounts, activate or deactivate services, make counters available or offline, assign services to counters, update settings, review the audit trail, and generate management reports.

### 48. Why is an audit trail important?

It provides accountability by recording what happened to each ticket, when it happened, and which staff user was involved where applicable.

---

## Milestone 5: Testing

### 49. How did you test the system?

The project has unit tests and API integration tests. It also includes manual workflow verification and a React production-build check.

### 50. How many automated tests are available?

There are 21 automated tests. The latest verified run passed all 21 tests with zero failures.

### 51. What do the tests cover?

They cover the health endpoint, PostgreSQL connection, public display access, protected dashboard access, registration validation, password recovery privacy, reset-token validation, active services, dashboard sections, queue ordering, predictive waiting fields, customer and ticket validation, counter assignment validation, feedback constraints, report generation, date validation, database IDs, ticket formatting, waiting-time calculations, and feedback rating validation.

### 52. What is the difference between unit and integration testing?

Unit tests verify small functions independently, such as ticket formatting or rating validation. Integration tests exercise connected components, such as an Express endpoint querying PostgreSQL and returning an API response.

### 53. Why run a production frontend build?

A successful development screen is not enough. The production build checks that imports, JSX, CSS, and bundling complete without compilation errors.

### 54. What was the latest frontend-build result?

The latest React production build completed successfully.

---

## Milestone 6: Optimization

### 55. What does optimization mean in this project?

Optimization means reducing unnecessary database, backend, network, and browser work while preserving correctness. It includes indexes, efficient queries, connection reuse, caching appropriate static data, SQL aggregation, responsive updates, and performance measurement.

### 56. Which indexes were added?

Indexes were added for waiting-ticket ordering, ticket status, customer and service relationships, completed tickets, queue-event ticket and time lookups, queue-event users, service-record counters and staff, and ticket notification read status.

### 57. Why is the waiting-ticket index partial?

It indexes only rows whose status is waiting and orders them by priority and issue time. This keeps the index focused on the records used by the active queue query.

### 58. What is connection pooling?

Connection pooling reuses existing PostgreSQL connections instead of opening a new connection for every request. The application currently permits up to ten pooled connections and includes idle, connection, and query timeouts.

### 59. Why is a pool of ten connections sufficient?

The academic prototype has five counters and a limited local workload. A larger pool is not automatically faster and can consume unnecessary database resources.

### 60. How are dashboard statistics optimized?

PostgreSQL performs aggregation using COUNT with FILTER conditions and reporting views. Independent dashboard queries execute concurrently, and the frontend receives a consolidated overview response.

### 61. What data is cached?

Active services are cached in the browser for sixty seconds because they change infrequently. Live queue and ticket data remain uncached because customers and staff need current information.

### 62. What database maintenance is appropriate?

PostgreSQL autovacuum performs routine maintenance. ANALYZE refreshes query-planner statistics. A database administrator can also run VACUUM ANALYZE periodically when required, outside an application transaction.

### 63. Was system performance benchmarked?

Yes. A reusable script sends twenty requests to the dashboard endpoint. The recorded local benchmark averaged 20.8 milliseconds, with a 4.42 millisecond minimum and a 291.38 millisecond maximum. The maximum included initial connection or application warm-up.

### 64. Why is pagination not used for the active queue?

The active queue needs complete current data for position calculations and staff operation. Pagination is more appropriate for large historical ticket lists or audit records. The audit endpoint is already limited to prevent unlimited results.

---

## Design Decisions, Limitations, and Evaluation

### 65. What is the system's strongest technical feature?

A strong feature is transactional multi-counter assignment using PostgreSQL locking. It allows several counters to work simultaneously without calling the same ticket or assigning the same staff member twice.

### 66. What was the most challenging part?

The most challenging part was coordinating tickets, counters, staff, timestamps, live displays, and waiting-time calculations while keeping every related database record consistent.

### 67. What happens if the database is unavailable?

Database-dependent API requests fail and the interface displays an error. A production system would add centralized monitoring, retry policies where safe, database replication, and tested backup recovery.

### 68. What happens if the backend server stops?

The interfaces cannot retrieve or update queue data until it restarts. PostgreSQL records remain stored, but in-memory login sessions are lost. The application can be started again with node server.js.

### 69. How would you deploy the system in production?

I would deploy PostgreSQL on a managed or secured database server, host the Express backend behind HTTPS, build and serve the React frontend, use environment variables for secrets, add a persistent session store, configure backups and monitoring, and restrict network and database permissions.

### 70. What improvements would you make next?

Future improvements include cloud deployment, persistent sessions, real email or SMS notifications, multi-branch support, pagination for large historical records, accessibility testing, automated backup verification, deeper query monitoring, and more controlled predictive-model evaluation.

### 71. Does the application use artificial intelligence?

No. The waiting-time feature is transparent historical analytics based on database records and queue workload. It does not use a machine-learning model, and it should not be presented as artificial intelligence.

### 72. What evidence shows that the objectives were achieved?

Evidence includes the twelve-table PostgreSQL database, working customer/staff/display/admin interfaces, complete ticket workflow, automatic counter and staff assignment, WebSocket updates, customer feedback, management reports, 21 passing automated tests, successful React production build, indexes, benchmark results, documentation, and final report.

### 73. What did you personally learn from the project?

I learned how to translate a real operational problem into a relational database, implement transactions and concurrency controls, connect a React frontend to an Express API, protect privileged functions, test integrated software, measure performance, and document technical decisions academically.

---

## Detailed Milestone Summary

### Milestone 2: Database Design

Milestone 2 focused on designing the database before implementing it in PostgreSQL. The first activity was identifying the information the Queue Management System needed to store. This included customer details, staff and administrator accounts, available services, service counters, queue tickets, ticket events, service activities, customer notifications, feedback, counter capabilities, and configurable system settings.

An Entity Relationship Diagram was developed to show the main entities and their relationships. The design established that one customer could have many tickets, while each ticket belonged to one customer and requested one service. It also established that one service could be requested by many tickets. Users were connected to roles so that staff and administrators could be given different permissions.

The design separated the actual service process from the ticket by introducing service records. A service record connects a ticket with the staff member and counter that handled it and stores the service start and completion times. Queue events were designed as a separate audit history so that important transitions could be recorded without repeatedly adding event information to the ticket table.

The relationship between counters and services was modelled as many-to-many. This required the counter_services table. It allows one counter to provide several services and one service to be offered at several counters. This supports flexible counter configuration and allows the automatic assignment process to call only tickets compatible with a particular counter.

The final design contained twelve normalized tables: roles, users, customers, services, counters, counter_services, tickets, queue_events, service_records, notifications, feedback, and system_settings. Primary keys uniquely identify records, while foreign keys maintain the relationships between tables. Appropriate data types were selected for identifiers, names, statuses, timestamps, ratings, priorities, descriptions, and configurable values.

The design included integrity rules before implementation. Required fields were marked as not null. Check constraints restrict ticket, user, service, counter, and mapping statuses to valid values. Feedback ratings are restricted to the range of one to five. Priority values must be positive. Timestamp constraints prevent a service completion time from occurring before its start time. Unique constraints prevent duplicate usernames, duplicate feedback for the same ticket, and duplicate daily ticket numbers.

Normalization was used to reduce repeated data and update anomalies. For example, a service name is stored once in the services table rather than being copied into every ticket. A ticket refers to the service through service_id. Similarly, staff details are stored in users and referenced from service records. This makes the data easier to maintain and keeps related information consistent.

The outputs of Milestone 2 included the Entity Relationship Diagram, relational schema, table descriptions, relationship explanations, keys, integrity constraints, and SQL-oriented database design presentation. The design was later revised to reflect the final addition of counter_services and system_settings, ensuring that the documentation matched the implemented twelve-table database.

### Milestone 3: PostgreSQL Database Implementation

Milestone 3 converted the Milestone 2 design into a working PostgreSQL database using pgAdmin. The twelve tables were created with their primary keys, foreign keys, data types, defaults, unique constraints, and check constraints. PostgreSQL sequences or generated identifiers were configured to provide reliable internal IDs.

The database was populated with realistic academic demonstration data. This included customers, six services, five counters, staff and administrator users, roles, tickets in different workflow states, completed service records, queue events, notifications, feedback, counter-service mappings, and nine system settings. The data allowed the system to demonstrate waiting, called, serving, completed, skipped, and cancelled conditions.

Relationships were verified by joining tickets with customers and services, joining service records with counters and staff, and connecting queue events and feedback to their tickets. These checks demonstrated that the foreign keys worked and that the application could retrieve meaningful combined information without duplicating it in individual tables.

Views were created for frequently required operational information. The waiting queue view combines ticket, customer, and service data required by the active queue. The dashboard summary view calculates current status totals. These views provide reusable database-level reporting logic and reduce duplication in backend queries.

The implementation included safe daily ticket numbering. Each ticket stores a business date and daily display number. Their combination is unique, allowing the visible sequence to restart on a new business day without producing duplicate numbers for the same date. The application later used a PostgreSQL advisory transaction lock around the number-generation query to protect this rule during simultaneous requests.

The database was tested using insert, select, update, join, aggregate, and workflow queries. Invalid ratings, invalid statuses, missing relationships, duplicate values, and inconsistent timestamps were rejected by the database rules. A final plain SQL backup was produced so that the complete schema and demonstration data could be restored on another PostgreSQL installation.

The main result of Milestone 3 was a fully operational PostgreSQL database rather than only a diagram. It provided the persistent foundation used by the Express API, React interfaces, ticket workflow, authentication, waiting-time calculations, audit trail, feedback, administration, and reports.

### Milestone 5: Testing and Verification

Milestone 5 focused on proving that the implemented system behaved correctly. A structured test plan was prepared to cover individual utility functions, API behavior, database integration, security boundaries, the complete ticket workflow, dashboard responses, reports, and frontend compilation.

Unit testing was used for small pieces of logic that could be evaluated independently. These tests verified that database identifiers must be positive integers, ticket numbers use the expected prefix and padding format, the basic waiting-time calculation produces the expected result, and customer feedback accepts only integer ratings between one and five.

API and integration testing verified communication between Express and PostgreSQL. The tests confirmed that the health and database endpoints were available, active services could be retrieved, the public queue display remained accessible without staff credentials, and confidential dashboard information rejected unauthenticated requests. Registration validation, password-recovery privacy, and reset-token validation were also tested.

Queue behavior was tested to confirm that waiting tickets were ordered by priority and then issue time. Ticket-status responses were checked for historical waiting-time fields, including an estimated range, compatible counters, sample size, customers ahead, and confidence level. Invalid customer details, invalid foreign-key identifiers, missing counter assignments, and ratings outside the database constraint were expected to produce controlled error responses.

The report API was tested to ensure that it returned operational summaries, service performance, staff performance, counter performance, customer feedback, and daily volume information. It was also tested for date validation so that a starting date after the ending date was rejected.

Manual workflow testing complemented the automated tests. A ticket was followed from waiting to called, serving, and completed. Recall and no-show or skip behavior was also checked. The test confirmed that ticket status, counter status, queue events, service records, and timestamps changed together as expected. Public-display updates, called-ticket notifications, counter reopening, customer feedback, and report output were also reviewed through the interfaces.

The project currently contains 21 automated tests. The latest verification completed with all 21 tests passing and zero failures. The React production build also completed successfully, confirming that the frontend source, imports, JSX, styles, and production bundling were valid. Together, the automated results, manual workflow verification, and build result provide evidence that the database, API, security controls, interfaces, and queue operations work together.

### Milestone 6: Performance Optimization

Milestone 6 improved efficiency at the database, backend, API, and frontend levels. The objective was not simply to make the interface look faster, but to reduce avoidable work, support simultaneous users, and preserve stable performance as the amount of queue data increases.

At the PostgreSQL level, ten performance indexes were designed for columns frequently used in filtering, ordering, and joining. These include a partial index for waiting tickets ordered by priority and issue time, indexes for ticket status, customer and service relationships, a partial completed-ticket index, queue-event ticket and time lookup, queue-event users, service-record counters and staff, and notification read status. Primary keys and unique constraints already receive indexes automatically, so the additional indexes targeted operations not covered by those existing structures.

The waiting-ticket index is partial because it contains only records whose status is waiting. This keeps it focused on the active queue instead of indexing every historical ticket for an operation that only needs current waiting records. The completed-ticket index similarly supports recent-completion and reporting operations.

PostgreSQL query-planner statistics were refreshed using ANALYZE for tickets, queue_events, and service_records. Updated statistics help PostgreSQL estimate the number of rows involved in a query and select an appropriate execution plan. Routine storage maintenance is normally handled by PostgreSQL autovacuum, while a database administrator may run VACUUM ANALYZE periodically when required.

Frequently used backend queries select the columns required by their consumers instead of returning unnecessary complete rows. Parameterized queries separate SQL instructions from user values, reducing SQL-injection risk and supporting safe repeated execution. PostgreSQL reporting views and COUNT with FILTER expressions calculate queue summaries inside the database rather than transferring rows to Node.js for manual counting.

Connection pooling was configured through the PostgreSQL Pool class. The prototype permits up to ten reusable connections and includes a thirty-second idle timeout, five-second connection timeout, ten-second query timeout, application name, and pool-level error handling. Ten connections are appropriate for the academic workload and five-counter design; increasing the limit without measuring demand would consume more database resources without guaranteeing better performance.

Concurrency optimization was applied to counter operations. FOR UPDATE SKIP LOCKED allows simultaneous counters to select different available staff members and tickets without waiting on or duplicating a row already locked by another transaction. An advisory transaction lock protects daily ticket-number generation so simultaneous customer requests cannot produce the same daily display number.

The dashboard uses a consolidated overview endpoint so the frontend does not make a separate request for every section. Independent database queries within that endpoint are executed concurrently. Recent-completion results and the audit trail use limits to avoid returning unlimited historical rows. Full pagination is reserved as a future improvement for very large historical lists; it is not applied to the active queue because the complete queue is required for position and workload calculations.

The frontend loads data asynchronously and displays busy or loading states during operations. Active service information is cached for sixty seconds because it changes infrequently. Live ticket and queue data are intentionally not cached. WebSockets deliver immediate queue-change notifications, while five-second polling provides fallback synchronization. Components update their state without requiring complete browser-page reloads.

Performance monitoring was supported through management reports, historical service-duration analysis, waiting-time statistics, and a repeatable API benchmark script. The recorded twenty-request local dashboard benchmark produced a 20.8 millisecond average, a 4.42 millisecond minimum, and a 291.38 millisecond maximum. The maximum included initial connection or application warm-up.

Milestone 6 also included regression verification. After optimization, the automated backend tests and React production build were rerun to confirm that performance changes had not broken application behavior. The result was an optimized system with indexed database access, controlled connections, efficient aggregation, safe concurrency, appropriate caching, immediate queue notifications, responsive interfaces, and measurable performance.

---

## Recommended Live Demonstration

During the presentation, demonstrate the system in this order:

1. Open the welcome page and explain the four user interfaces.
2. Issue a customer ticket.
3. Show it entering the central waiting queue and public display.
4. Use an available counter to call the next compatible ticket.
5. Show the public call notification and assigned counter.
6. Start service and show the service timer beginning at 00:00.
7. Complete the service and show the counter becoming available.
8. Retrieve the completed ticket through Find Ticket.
9. Submit a customer rating and optional comment.
10. Open the administrator report and explain the updated feedback figures.
11. Show staff/counter/service administration and the audit trail.
12. Show the successful automated test output and production build.

## Short Presentation Reminder

Do not memorize every answer word for word. Understand the flow and explain it naturally. If asked about a limitation, state it honestly and explain the appropriate production improvement. Only claim functionality that you can demonstrate in the current application.
