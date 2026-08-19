const test = require("node:test");
const assert = require("node:assert/strict");
const { isPositiveInteger, formatTicketNumber, calculateEstimatedWait, isValidRating } = require("../utils/queueUtils");

test("positive database IDs are accepted", () => {
  assert.equal(isPositiveInteger(1), true);
  assert.equal(isPositiveInteger("27"), true);
  assert.equal(isPositiveInteger(0), false);
  assert.equal(isPositiveInteger(-4), false);
  assert.equal(isPositiveInteger("wrong"), false);
});

test("ticket numbers use the required A-prefix format", () => {
  assert.equal(formatTicketNumber(1), "A001");
  assert.equal(formatTicketNumber(206), "A206");
  assert.equal(formatTicketNumber(1200), "A1200");
  assert.throws(() => formatTicketNumber(0));
});

test("estimated waiting time uses queue position and average service time", () => {
  assert.equal(calculateEstimatedWait(3, 7), 21);
  assert.equal(calculateEstimatedWait(0, 7), 0);
  assert.equal(calculateEstimatedWait(2, undefined), 20);
});

test("feedback rating accepts only integers from 1 to 5", () => {
  assert.equal(isValidRating(1), true);
  assert.equal(isValidRating(5), true);
  assert.equal(isValidRating(0), false);
  assert.equal(isValidRating(6), false);
  assert.equal(isValidRating(3.5), false);
});
