const pool = require("../config/db");

function validDate(value) {
  return !value || /^\d{4}-\d{2}-\d{2}$/.test(value);
}

async function getSummaryReport(req, res) {
  const { from = null, to = null } = req.query;
  if (!validDate(from) || !validDate(to)) return res.status(400).json({ error: "Dates must use YYYY-MM-DD format" });
  if (from && to && from > to) return res.status(400).json({ error: "From date cannot be after to date" });
  const values = [from || null, to || null];
  const ticketFilter = `($1::date IS NULL OR t.issued_at >= $1::date) AND ($2::date IS NULL OR t.issued_at < $2::date + INTERVAL '1 day')`;
  const completionFilter = `($1::date IS NULL OR t.completed_at >= $1::date) AND ($2::date IS NULL OR t.completed_at < $2::date + INTERVAL '1 day')`;
  try {
    const [summary, services, staff, counters, feedback, daily] = await Promise.all([
      pool.query(`SELECT COUNT(*)::int total_tickets,COUNT(*) FILTER(WHERE t.status='waiting')::int waiting,COUNT(*) FILTER(WHERE t.status='called')::int called,COUNT(*) FILTER(WHERE t.status='serving')::int serving,COUNT(*) FILTER(WHERE t.status='completed')::int completed,COUNT(*) FILTER(WHERE t.status='skipped')::int skipped,COUNT(*) FILTER(WHERE t.status='cancelled')::int cancelled,ROUND(AVG(EXTRACT(EPOCH FROM(t.called_at-t.issued_at))/60) FILTER(WHERE t.called_at IS NOT NULL)::numeric,2) average_wait_minutes,ROUND(AVG(EXTRACT(EPOCH FROM(t.completed_at-t.service_started_at))/60) FILTER(WHERE t.completed_at IS NOT NULL AND t.service_started_at IS NOT NULL)::numeric,2) average_service_minutes FROM tickets t WHERE ${ticketFilter}`, values),
      pool.query(`SELECT s.service_name,COUNT(t.ticket_id)::int total_tickets,COUNT(t.ticket_id) FILTER(WHERE t.status='completed')::int completed,ROUND(AVG(EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60) FILTER(WHERE sr.completed_at IS NOT NULL)::numeric,2) average_service_minutes FROM services s LEFT JOIN tickets t ON t.service_id=s.service_id AND ${ticketFilter} LEFT JOIN service_records sr ON sr.ticket_id=t.ticket_id GROUP BY s.service_id,s.service_name ORDER BY total_tickets DESC,s.service_name`, values),
      pool.query(`SELECT u.full_name AS staff_name,COUNT(sr.service_record_id) FILTER(WHERE t.status='completed')::int completed_services,ROUND(AVG(EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60) FILTER(WHERE sr.completed_at IS NOT NULL)::numeric,2) average_service_minutes FROM users u JOIN roles r ON r.role_id=u.role_id LEFT JOIN service_records sr ON sr.staff_id=u.user_id LEFT JOIN tickets t ON t.ticket_id=sr.ticket_id AND ${ticketFilter} WHERE LOWER(r.role_name)='staff' GROUP BY u.user_id,u.full_name ORDER BY completed_services DESC,u.full_name`, values),
      pool.query(`SELECT c.counter_number,c.counter_name,COUNT(sr.service_record_id) FILTER(WHERE t.status='completed')::int completed_services,ROUND(AVG(EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60) FILTER(WHERE sr.completed_at IS NOT NULL)::numeric,2) average_service_minutes FROM counters c LEFT JOIN service_records sr ON sr.counter_id=c.counter_id LEFT JOIN tickets t ON t.ticket_id=sr.ticket_id AND ${ticketFilter} GROUP BY c.counter_id,c.counter_number,c.counter_name ORDER BY c.counter_number`, values),
      pool.query(`SELECT COUNT(t.ticket_id)::int completed_services,COUNT(f.feedback_id)::int responses,ROUND((100.0*COUNT(f.feedback_id)/NULLIF(COUNT(t.ticket_id),0))::numeric,2) response_rate,ROUND(AVG(f.rating)::numeric,2) average_rating,COUNT(f.feedback_id) FILTER(WHERE f.rating=5)::int five_star,COUNT(f.feedback_id) FILTER(WHERE f.rating=4)::int four_star,COUNT(f.feedback_id) FILTER(WHERE f.rating=3)::int three_star,COUNT(f.feedback_id) FILTER(WHERE f.rating=2)::int two_star,COUNT(f.feedback_id) FILTER(WHERE f.rating=1)::int one_star FROM tickets t LEFT JOIN feedback f ON f.ticket_id=t.ticket_id WHERE t.status='completed' AND t.completed_at IS NOT NULL AND ${completionFilter}`, values),
      pool.query(`SELECT t.issued_at::date AS report_date,COUNT(*)::int tickets,COUNT(*) FILTER(WHERE t.status='completed')::int completed FROM tickets t WHERE ${ticketFilter} GROUP BY t.issued_at::date ORDER BY report_date`, values)
    ]);
    res.json({ generatedAt: new Date().toISOString(), filters: { from, to }, summary: summary.rows[0], servicePerformance: services.rows, staffPerformance: staff.rows, counterPerformance: counters.rows, feedback: feedback.rows[0], dailyVolume: daily.rows });
  } catch (error) {
    console.error("Report generation error:", error);
    res.status(500).json({ error: "Unable to generate report" });
  }
}

module.exports = { getSummaryReport };
