const test = require("node:test");
const assert = require("node:assert/strict");

const BASE_URL = process.env.TEST_API_URL || "http://localhost:5000";
let staffToken;

test.before(async () => {
  const response = await fetch(`${BASE_URL}/api/auth/login`, { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ username: "mary.staff", password: "Staff@2026" }) });
  const body = await response.json();
  assert.equal(response.status, 200);
  staffToken = body.token;
});

async function json(path, options) {
  const response = await fetch(`${BASE_URL}${path}`, { ...options, headers: { ...(staffToken ? { Authorization: `Bearer ${staffToken}` } : {}), ...options?.headers } });
  const body = await response.json();
  return { response, body };
}

test("Express health endpoint is available", async () => {
  const response = await fetch(BASE_URL);
  assert.equal(response.status, 200);
  assert.match(await response.text(), /Backend Running/);
});

test("PostgreSQL connection endpoint succeeds", async () => {
  const { response, body } = await json("/api/test-db");
  assert.equal(response.status, 200);
  assert.equal(body.success, true);
  assert.ok(body.serverTime.now);
});

test("public queue display is available without staff credentials", async () => {
  const response = await fetch(`${BASE_URL}/api/display`);
  const body = await response.json();
  assert.equal(response.status, 200);
  assert.ok(Array.isArray(body.waitingTickets));
  assert.ok(Array.isArray(body.activeTickets));
});

test("confidential dashboard rejects unauthenticated access", async () => {
  const response = await fetch(`${BASE_URL}/api/dashboard/overview`);
  assert.equal(response.status, 401);
});

test("staff registration rejects a weak password", async () => {
  const { response, body } = await json("/api/auth/register", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ full_name: "Test Staff", username: "weak.test", email: "weak@example.com", password: "weak" }) });
  assert.equal(response.status, 400);
  assert.match(body.error, /uppercase.*lowercase.*number/i);
});

test("password recovery does not disclose unknown accounts", async () => {
  const { response, body } = await json("/api/auth/forgot-password", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ username: "unknown.account", email: "unknown@example.com" }) });
  assert.equal(response.status, 200);
  assert.match(body.message, /if the account details match/i);
  assert.equal(body.demo_reset_token, undefined);
});

test("password reset rejects an invalid token", async () => {
  const { response, body } = await json("/api/auth/reset-password", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ token: "invalid", password: "ValidPass1" }) });
  assert.equal(response.status, 400);
  assert.match(body.error, /invalid or has expired/i);
});

test("services endpoint returns active services", async () => {
  const { response, body } = await json("/api/services");
  assert.equal(response.status, 200);
  assert.ok(Array.isArray(body));
  assert.ok(body.length >= 1);
  assert.ok(body.every((service) => service.status === "active"));
});

test("dashboard overview returns all required sections", async () => {
  const { response, body } = await json("/api/dashboard/overview");
  assert.equal(response.status, 200);
  assert.deepEqual(Object.keys(body).sort(), ["activeTickets", "counters", "recentCompleted", "staff", "statistics", "waitingTickets"].sort());
  assert.equal(typeof body.statistics.waiting, "number");
  assert.ok(Array.isArray(body.waitingTickets));
  assert.ok(Array.isArray(body.counters));
  assert.ok(Array.isArray(body.staff));
});

test("waiting queue is ordered by priority and then issue time", async () => {
  const { body } = await json("/api/dashboard/overview");
  for (let index = 1; index < body.waitingTickets.length; index += 1) {
    const previous = body.waitingTickets[index - 1];
    const current = body.waitingTickets[index];
    assert.ok(previous.priority >= current.priority || new Date(previous.issued_at) <= new Date(current.issued_at));
  }
});

test("waiting ticket status includes historical wait prediction analytics", async () => {
  const waitingResponse = await fetch(`${BASE_URL}/api/tickets/waiting`);
  const waiting = await waitingResponse.json();
  assert.equal(waitingResponse.status, 200);
  assert.ok(waiting.length > 0, "The academic test database should contain a waiting ticket");
  const response = await fetch(`${BASE_URL}/api/tickets/${waiting[0].ticket_id}/status`);
  const ticket = await response.json();
  assert.equal(response.status, 200);
  assert.equal(typeof ticket.estimated_wait_min_minutes, "number");
  assert.equal(typeof ticket.estimated_wait_max_minutes, "number");
  assert.ok(ticket.estimated_wait_max_minutes >= ticket.estimated_wait_min_minutes);
  assert.ok(ticket.prediction_sample_size >= 0);
  assert.ok(ticket.compatible_counters >= 1);
  assert.match(ticket.prediction_confidence, /^(limited|medium|high)$/);
});

test("customer creation rejects a missing name", async () => {
  const { response, body } = await json("/api/customers", { method: "POST", headers: { "Content-Type": "application/json" }, body: "{}" });
  assert.equal(response.status, 400);
  assert.match(body.error, /name is required/i);
});

test("ticket issuance rejects invalid foreign-key identifiers", async () => {
  const { response, body } = await json("/api/tickets", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ customer_id: 0, service_id: 0 }) });
  assert.equal(response.status, 400);
  assert.match(body.error, /valid customer and service/i);
});

test("call-next rejects requests without a counter assignment", async () => {
  const { response, body } = await json("/api/tickets/call-next", { method: "POST", headers: { "Content-Type": "application/json" }, body: "{}" });
  assert.equal(response.status, 400);
  assert.match(body.error, /valid counter/i);
});

test("feedback rejects ratings outside the database constraint", async () => {
  const { response, body } = await json("/api/feedback", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ ticket_id: 51, rating: 6 }) });
  assert.equal(response.status, 400);
  assert.match(body.error, /rating from 1 to 5/i);
});

test("management report returns operational performance sections", async () => {
  const { response, body } = await json("/api/reports/summary?from=2026-08-01&to=2026-08-31");
  assert.equal(response.status, 200);
  assert.equal(typeof body.summary.total_tickets, "number");
  assert.ok(Array.isArray(body.servicePerformance));
  assert.ok(Array.isArray(body.staffPerformance));
  assert.ok(Array.isArray(body.counterPerformance));
  assert.ok(Array.isArray(body.dailyVolume));
  assert.ok(body.feedback);
});

test("management report rejects an invalid date range", async () => {
  const { response, body } = await json("/api/reports/summary?from=2026-09-01&to=2026-08-01");
  assert.equal(response.status, 400);
  assert.match(body.error, /from date cannot be after/i);
});
