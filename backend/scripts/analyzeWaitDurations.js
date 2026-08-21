require("dotenv").config();
const pool=require("../config/db");
(async()=>{try{const result=await pool.query(`SELECT s.service_name,
ROUND(AVG(EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60)::numeric,2) average_minutes,
ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60)::numeric,2) median_minutes,
ROUND(PERCENTILE_CONT(0.9) WITHIN GROUP(ORDER BY EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60)::numeric,2) p90_minutes,
ROUND(MAX(EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60)::numeric,2) maximum_minutes,
COUNT(*)::int samples,COUNT(*) FILTER(WHERE sr.completed_at-sr.started_at>INTERVAL '60 minutes')::int over_one_hour
FROM service_records sr JOIN tickets t ON t.ticket_id=sr.ticket_id JOIN services s ON s.service_id=t.service_id
WHERE sr.completed_at IS NOT NULL AND sr.started_at IS NOT NULL GROUP BY s.service_id,s.service_name ORDER BY s.service_name`);console.table(result.rows);}catch(error){console.error(error);process.exitCode=1}finally{await pool.end()}})();
