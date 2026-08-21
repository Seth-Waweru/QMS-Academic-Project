# Operational Reporting Module

The Queue Management System generates management reports from the **Reports & Analytics** tab in the unified Staff Dashboard. The direct React route `/reports` and REST endpoint `GET /api/reports/summary` remain available.

## Available report information

- Total issued tickets.
- Waiting, called, serving, completed, skipped, and cancelled totals.
- Average waiting and service times.
- Ticket volume and completed work by service.
- Completed services and average duration by staff member.
- Completed services and average duration by counter.
- Feedback response count, average rating, and rating distribution.
- Daily issued and completed ticket volume.

## Date filtering

The report accepts optional `from` and `to` values in `YYYY-MM-DD` format. Leaving both fields empty generates an all-time report.

Example:

```text
GET /api/reports/summary?from=2026-08-01&to=2026-08-31
```

## Output options

- **Print / Save PDF** uses the browser print dialog and a print-specific layout.
- **Download CSV** exports report summary and service-performance information.
- Individual ticket screens can be printed through the browser when a physical ticket copy is required.

## Academic relevance

The reporting module satisfies the proposal's Analytics Module at prototype level and demonstrates aggregation across tickets, services, staff, counters, service records, and feedback.

## Waiting-time prediction

The live customer ticket and ticket-lookup interfaces calculate a predictive waiting range from existing operational records. The calculation combines the selected service's historical median duration, compatible non-offline counters, estimated remaining active work, and priority/earlier tickets competing for those counters. Median duration prevents unusually long abandoned demonstration sessions from inflating the customer estimate. The calculation returns a lower and upper estimate, historical sample size, compatible-counter count, customers ahead, and a limited/medium/high confidence label. This feature changes application queries only and requires no database schema migration.
