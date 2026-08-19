function isPositiveInteger(value) {
  const number = Number(value);
  return Number.isInteger(number) && number > 0;
}

function formatTicketNumber(ticketId) {
  if (!isPositiveInteger(ticketId)) throw new Error("Ticket ID must be a positive integer");
  return `A${String(Number(ticketId)).padStart(3, "0")}`;
}

function calculateEstimatedWait(queuePosition, averageServiceMinutes) {
  const position = Math.max(0, Number(queuePosition) || 0);
  const average = Math.max(1, Number(averageServiceMinutes) || 10);
  return Math.round(position * average);
}

function isValidRating(rating) {
  const number = Number(rating);
  return Number.isInteger(number) && number >= 1 && number <= 5;
}

module.exports = { isPositiveInteger, formatTicketNumber, calculateEstimatedWait, isValidRating };
