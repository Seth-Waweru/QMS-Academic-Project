const pool=require("../config/db");

async function predictWait(ticketId,db=pool){
  const result=await db.query(`
    WITH target AS (
      SELECT ticket_id,service_id,priority,issued_at,status FROM tickets WHERE ticket_id=$1
    ), defaults AS (
      SELECT GREATEST(1,COALESCE(
        (SELECT PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60) FROM service_records sr WHERE sr.completed_at IS NOT NULL AND sr.started_at IS NOT NULL),
        (SELECT setting_value::numeric FROM system_settings WHERE setting_key='default_service_minutes'),10)) AS minutes
    ), service_avgs AS (
      SELECT t.service_id,PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60) AS minutes,COUNT(*)::int AS samples
      FROM service_records sr JOIN tickets t ON t.ticket_id=sr.ticket_id
      WHERE sr.completed_at IS NOT NULL AND sr.started_at IS NOT NULL
      GROUP BY t.service_id
    ), compatible AS (
      SELECT DISTINCT cs.counter_id FROM counter_services cs JOIN counters c ON c.counter_id=cs.counter_id
      CROSS JOIN target x WHERE cs.service_id=x.service_id AND cs.status='active' AND c.status<>'offline'
    ), ahead AS (
      SELECT COUNT(*)::int AS customers,
        COALESCE(SUM(COALESCE(sa.minutes,d.minutes)),0) AS minutes
      FROM tickets q CROSS JOIN target x CROSS JOIN defaults d
      LEFT JOIN service_avgs sa ON sa.service_id=q.service_id
      WHERE q.status='waiting' AND q.ticket_id<>x.ticket_id
        AND (q.priority>x.priority OR (q.priority=x.priority AND (q.issued_at<x.issued_at OR (q.issued_at=x.issued_at AND q.ticket_id<x.ticket_id))))
        AND EXISTS(SELECT 1 FROM compatible cp JOIN counter_services route ON route.counter_id=cp.counter_id AND route.service_id=q.service_id AND route.status='active')
    ), active AS (
      SELECT COALESCE(SUM(GREATEST(0,COALESCE(sa.minutes,d.minutes)-EXTRACT(EPOCH FROM(NOW()-COALESCE(a.service_started_at,a.called_at)))/60)),0) AS minutes
      FROM tickets a JOIN service_records sr ON sr.ticket_id=a.ticket_id JOIN compatible cp ON cp.counter_id=sr.counter_id
      CROSS JOIN defaults d LEFT JOIN service_avgs sa ON sa.service_id=a.service_id
      WHERE a.status IN('called','serving')
    )
    SELECT x.status,COALESCE(sa.minutes,d.minutes) AS service_average_minutes,COALESCE(sa.samples,0)::int AS sample_size,
      GREATEST(1,(SELECT COUNT(*) FROM compatible))::int AS compatible_counters,
      ahead.customers AS customers_ahead,ahead.minutes AS work_ahead_minutes,active.minutes AS active_remaining_minutes
    FROM target x CROSS JOIN defaults d CROSS JOIN ahead CROSS JOIN active LEFT JOIN service_avgs sa ON sa.service_id=x.service_id`,[ticketId]);
  if(!result.rowCount)return null;
  const row=result.rows[0],servers=Number(row.compatible_counters)||1;
  const estimate=row.status==='waiting'?Math.max(0,Math.round((Number(row.work_ahead_minutes)+Number(row.active_remaining_minutes))/servers)):0;
  const margin=estimate===0?0:Math.max(2,Math.ceil(estimate*.2));
  return {estimated_wait_minutes:estimate,estimated_wait_min_minutes:Math.max(0,estimate-margin),estimated_wait_max_minutes:estimate+margin,service_average_minutes:Math.round(Number(row.service_average_minutes)),prediction_sample_size:Number(row.sample_size),compatible_counters:servers,customers_ahead:Number(row.customers_ahead),prediction_confidence:Number(row.sample_size)>=20?"high":Number(row.sample_size)>=5?"medium":"limited"};
}
module.exports={predictWait};
