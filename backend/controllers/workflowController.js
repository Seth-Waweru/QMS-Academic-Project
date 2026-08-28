const pool = require("../config/db");
const { formatTicketNumber, calculateEstimatedWait, isPositiveInteger, isValidRating } = require("../utils/queueUtils");
const { queueChanged } = require("../realtime");
const { predictWait } = require("../utils/waitPrediction");

const fail = (res, status, message) => res.status(status).json({ error: message });

async function getCounters(req, res) {
  try {
    const result = await pool.query("SELECT counter_id, counter_number, counter_name, status FROM counters ORDER BY counter_number");
    res.json(result.rows);
  } catch (error) { console.error(error); fail(res, 500, "Unable to retrieve counters"); }
}

async function getStaff(req, res) {
  try {
    const result = await pool.query(`SELECT u.user_id, u.full_name FROM users u JOIN roles r ON r.role_id=u.role_id WHERE u.status='active' AND LOWER(r.role_name)='staff' ORDER BY u.full_name`);
    res.json(result.rows);
  } catch (error) { console.error(error); fail(res, 500, "Unable to retrieve staff"); }
}

async function getActiveTickets(req, res) {
  try {
    const result = await pool.query(`
      SELECT t.ticket_id,t.ticket_number,t.status,t.called_at,t.service_started_at,
             c.full_name,s.service_name,co.counter_id,co.counter_number,co.counter_name,
             u.user_id AS staff_id,u.full_name AS staff_name
      FROM tickets t
      JOIN customers c ON c.customer_id=t.customer_id
      JOIN services s ON s.service_id=t.service_id
      LEFT JOIN service_records sr ON sr.ticket_id=t.ticket_id
      LEFT JOIN counters co ON co.counter_id=sr.counter_id
      LEFT JOIN users u ON u.user_id=sr.staff_id
      WHERE t.status='serving' OR (t.status='called' AND sr.ticket_id IS NOT NULL)
      ORDER BY COALESCE(t.called_at,t.service_started_at) DESC`);
    res.json(result.rows);
  } catch (error) { console.error(error); fail(res, 500, "Unable to retrieve active tickets"); }
}

async function getPublicDisplay(req, res) {
  try {
    const [waiting, active] = await Promise.all([
      pool.query(`SELECT ticket_id,ticket_number,service_name,priority,status,issued_at FROM waiting_queue_view ORDER BY priority DESC,issued_at`),
      pool.query(`SELECT t.ticket_id,t.ticket_number,t.status,t.called_at,s.service_name,co.counter_number FROM tickets t JOIN services s ON s.service_id=t.service_id JOIN service_records sr ON sr.ticket_id=t.ticket_id JOIN counters co ON co.counter_id=sr.counter_id WHERE t.status IN('called','serving') ORDER BY COALESCE(t.called_at,t.service_started_at) DESC`)
    ]);
    const waitingWithEstimates=await Promise.all(waiting.rows.map(async ticket=>({...ticket,...(await predictWait(ticket.ticket_id)||{})})));
    res.json({ waitingTickets: waitingWithEstimates, activeTickets: active.rows });
  } catch (error) { console.error(error); fail(res, 500, "Unable to load queue display"); }
}

async function callNext(req, res) {
  const { counter_id } = req.body;
  if (!Number.isInteger(Number(counter_id))) return fail(res, 400, "A valid counter is required");
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const counter = await client.query("SELECT counter_id FROM counters WHERE counter_id=$1 AND status='available' FOR UPDATE",[counter_id]);
    if (!counter.rowCount) { await client.query("ROLLBACK"); return fail(res,409,"Counter is already busy or offline"); }
    const staff = await client.query(`SELECT u.user_id FROM users u JOIN roles r ON r.role_id=u.role_id WHERE u.status='active' AND LOWER(r.role_name)='staff' AND NOT EXISTS(SELECT 1 FROM service_records active_sr JOIN tickets active_t ON active_t.ticket_id=active_sr.ticket_id WHERE active_sr.staff_id=u.user_id AND active_t.status IN('called','serving')) ORDER BY (SELECT COUNT(*) FROM service_records history WHERE history.staff_id=u.user_id),u.user_id LIMIT 1 FOR UPDATE OF u SKIP LOCKED`);
    if (!staff.rowCount) { await client.query("ROLLBACK"); return fail(res,409,"All staff members are currently busy"); }
    const staffId=staff.rows[0].user_id;
    const next = await client.query(`SELECT t.ticket_id FROM tickets t JOIN counter_services cs ON cs.service_id=t.service_id AND cs.counter_id=$1 AND cs.status='active' WHERE t.status='waiting' ORDER BY t.priority DESC,t.issued_at ASC FOR UPDATE OF t SKIP LOCKED LIMIT 1`,[counter_id]);
    if (!next.rowCount) { await client.query("ROLLBACK"); return fail(res,404,"No compatible waiting tickets are available for this counter"); }
    const ticketId=next.rows[0].ticket_id;
    await client.query("UPDATE tickets SET status='called',called_at=NOW() WHERE ticket_id=$1",[ticketId]);
    await client.query(`INSERT INTO service_records(ticket_id,counter_id,staff_id,started_at) VALUES($1,$2,$3,NOW())`,[ticketId,counter_id,staffId]);
    await client.query("INSERT INTO queue_events(ticket_id,user_id,event_type,notes) VALUES($1,$2,'called','Customer called to service counter')",[ticketId,staffId]);
    await client.query("UPDATE counters SET status='busy' WHERE counter_id=$1",[counter_id]);
    const result=await client.query(`SELECT t.ticket_id,t.ticket_number,t.status,t.called_at,c.full_name,s.service_name,co.counter_number,u.full_name AS staff_name FROM tickets t JOIN customers c ON c.customer_id=t.customer_id JOIN services s ON s.service_id=t.service_id JOIN service_records sr ON sr.ticket_id=t.ticket_id JOIN counters co ON co.counter_id=sr.counter_id JOIN users u ON u.user_id=sr.staff_id WHERE t.ticket_id=$1`,[ticketId]);
    await client.query("COMMIT"); queueChanged("ticket_called"); res.json(result.rows[0]);
  } catch(error){await client.query("ROLLBACK");console.error(error);fail(res,500,"Unable to call the next ticket");} finally{client.release();}
}

async function issueTicket(req,res){
  const customerId=Number(req.body.customer_id),serviceId=Number(req.body.service_id);
  if(!isPositiveInteger(customerId)||!isPositiveInteger(serviceId)) return fail(res,400,"Valid customer and service IDs are required");
  const client=await pool.connect();
  try{await client.query("BEGIN");
    const customer=await client.query("SELECT customer_id FROM customers WHERE customer_id=$1",[customerId]);
    const service=await client.query("SELECT service_id,priority_level FROM services WHERE service_id=$1 AND status='active'",[serviceId]);
    if(!customer.rowCount){await client.query("ROLLBACK");return fail(res,404,"Customer not found");}
    if(!service.rowCount){await client.query("ROLLBACK");return fail(res,404,"Active service not found");}
    await client.query("SELECT pg_advisory_xact_lock(hashtext('qms_daily_ticket_' || CURRENT_DATE::text))");
    const daily=await client.query("SELECT COALESCE(MAX(display_number),0)+1 AS next_number FROM tickets WHERE business_date=CURRENT_DATE");
    const prefixResult=await client.query("SELECT setting_value FROM system_settings WHERE setting_key='ticket_prefix'");
    const displayNumber=Number(daily.rows[0].next_number),ticketNumber=`${prefixResult.rows[0]?.setting_value||'A'}${String(displayNumber).padStart(3,'0')}`;
    const result=await client.query(`INSERT INTO tickets(ticket_number,customer_id,service_id,priority,status,issued_at,business_date,display_number) VALUES($1,$2,$3,$4,'waiting',NOW(),CURRENT_DATE,$5) RETURNING *`,[ticketNumber,customerId,serviceId,service.rows[0].priority_level,displayNumber]);
    const ticketId=Number(result.rows[0].ticket_id);
    await client.query("INSERT INTO queue_events(ticket_id,event_type,notes) VALUES($1,'issued','Ticket issued and customer joined the queue')",[ticketId]);
    await client.query("INSERT INTO notifications(ticket_id,notification_type,message) VALUES($1,'ticket_issued',$2)",[ticketId,`Ticket ${ticketNumber} was issued successfully.`]);
    await client.query("COMMIT");queueChanged("ticket_issued");res.status(201).json(result.rows[0]);
  }catch(error){await client.query("ROLLBACK");console.error(error);fail(res,500,"Unable to issue ticket");}finally{client.release();}
}

async function getTicketStatus(req,res){
  try{const id=Number(req.params.id);if(!Number.isInteger(id))return fail(res,400,"Invalid ticket ID");
    const result=await pool.query(`SELECT t.ticket_id,t.ticket_number,t.status,t.priority,t.issued_at,t.called_at,t.service_started_at,t.completed_at,c.full_name,s.service_name,co.counter_number,
      CASE WHEN t.status='waiting' THEN (SELECT COUNT(*)::int FROM tickets q WHERE q.status='waiting' AND (q.priority>t.priority OR (q.priority=t.priority AND q.issued_at<=t.issued_at))) ELSE 0 END AS queue_position,
      GREATEST(1,ROUND(COALESCE((SELECT AVG(EXTRACT(EPOCH FROM(sr.completed_at-sr.started_at))/60) FROM service_records sr WHERE sr.completed_at IS NOT NULL),10)))::int AS average_service_minutes
      FROM tickets t JOIN customers c ON c.customer_id=t.customer_id JOIN services s ON s.service_id=t.service_id LEFT JOIN service_records own_sr ON own_sr.ticket_id=t.ticket_id LEFT JOIN counters co ON co.counter_id=own_sr.counter_id WHERE t.ticket_id=$1`,[id]);
    if(!result.rowCount)return fail(res,404,"Ticket not found");const ticket=result.rows[0],prediction=await predictWait(id);Object.assign(ticket,prediction||{});res.json(ticket);
  }catch(error){console.error(error);fail(res,500,"Unable to retrieve ticket status");}
}

async function lookupTicket(req,res){
  const number=String(req.query.number||"").trim().toUpperCase(),date=String(req.query.date||"").trim();
  if(!number)return fail(res,400,"Ticket number is required");
  try{const result=await pool.query(`SELECT ticket_id FROM tickets WHERE UPPER(ticket_number)=UPPER($1) AND business_date=COALESCE(NULLIF($2,'')::date,CURRENT_DATE) ORDER BY issued_at DESC LIMIT 1`,[number,date]);if(!result.rowCount)return fail(res,404,"Ticket not found for that date");req.params.id=result.rows[0].ticket_id;return getTicketStatus(req,res);}catch(error){console.error(error);fail(res,500,"Unable to look up ticket");}
}

async function submitFeedback(req,res){
  try{const ticketId=Number(req.body.ticket_id),rating=Number(req.body.rating),comments=String(req.body.comments||"").trim();if(!isPositiveInteger(ticketId)||!isValidRating(rating))return fail(res,400,"A completed ticket and rating from 1 to 5 are required");
    const result=await pool.query(`INSERT INTO feedback(ticket_id,rating,comments) SELECT ticket_id,$2,$3 FROM tickets WHERE ticket_id=$1 AND status='completed' RETURNING *`,[ticketId,rating,comments||null]);
    if(!result.rowCount)return fail(res,409,"Feedback is only accepted for completed tickets");res.status(201).json(result.rows[0]);
  }catch(error){if(error.code==='23505')return fail(res,409,"Feedback has already been submitted for this ticket");console.error(error);fail(res,500,"Unable to submit feedback");}
}

async function getOverview(req,res){
  try{const[statistics,waiting,active,counters,staff,recent]=await Promise.all([
    pool.query(`SELECT waiting::int,called::int,serving::int,completed::int FROM dashboard_summary_view`),
    pool.query(`SELECT ticket_id,ticket_number,customer_name AS full_name,service_name,priority,status,issued_at FROM waiting_queue_view ORDER BY priority DESC,issued_at`),
    pool.query(`SELECT t.ticket_id,t.ticket_number,t.status,t.called_at,t.service_started_at,c.full_name,s.service_name,co.counter_id,co.counter_number,u.user_id staff_id,u.full_name staff_name,CASE WHEN t.status='serving' AND t.service_started_at IS NOT NULL THEN GREATEST(0,FLOOR(EXTRACT(EPOCH FROM(NOW()-t.service_started_at))))::int ELSE 0 END AS service_elapsed_seconds FROM tickets t JOIN customers c ON c.customer_id=t.customer_id JOIN services s ON s.service_id=t.service_id JOIN service_records sr ON sr.ticket_id=t.ticket_id JOIN counters co ON co.counter_id=sr.counter_id JOIN users u ON u.user_id=sr.staff_id WHERE t.status IN('called','serving') ORDER BY COALESCE(t.called_at,t.service_started_at) DESC`),
    pool.query("SELECT counter_id,counter_number,counter_name,status FROM counters ORDER BY counter_number"),
    pool.query(`SELECT u.user_id,u.full_name FROM users u JOIN roles r ON r.role_id=u.role_id WHERE u.status='active' AND LOWER(r.role_name)='staff' ORDER BY u.full_name`),
    pool.query(`SELECT t.ticket_number,c.full_name,s.service_name,t.completed_at FROM tickets t JOIN customers c ON c.customer_id=t.customer_id JOIN services s ON s.service_id=t.service_id WHERE t.status='completed' ORDER BY t.completed_at DESC NULLS LAST LIMIT 5`)
  ]);const waitingWithPredictions=await Promise.all(waiting.rows.map(async ticket=>({...ticket,...(await predictWait(ticket.ticket_id)||{})})));res.json({statistics:statistics.rows[0],waitingTickets:waitingWithPredictions,activeTickets:active.rows,counters:counters.rows,staff:staff.rows,recentCompleted:recent.rows});
  }catch(error){console.error(error);fail(res,500,"Unable to load dashboard overview");}
}

async function transition(req,res,type){
  const id=Number(req.params.id), staffId=Number(req.body.staff_id);
  if(!Number.isInteger(id)||!Number.isInteger(staffId)) return fail(res,400,"Valid ticket and staff IDs are required");
  const rules={recall:{from:"called",to:"called"},start:{from:"called",to:"serving"},skip:{from:"called",to:"skipped"},complete:{from:"serving",to:"completed"}};
  const rule=rules[type],client=await pool.connect();
  try{await client.query("BEGIN");const current=await client.query(`SELECT t.status,(SELECT sr.counter_id FROM service_records sr WHERE sr.ticket_id=t.ticket_id) AS counter_id FROM tickets t WHERE t.ticket_id=$1 FOR UPDATE`,[id]);
    if(!current.rowCount){await client.query("ROLLBACK");return fail(res,404,"Ticket not found");}
    if(current.rows[0].status!==rule.from){await client.query("ROLLBACK");return fail(res,409,`Ticket must be ${rule.from} before it can be ${type === 'start' ? 'started' : type+'ed'}`);}
    if(type==='recall') await client.query("UPDATE tickets SET called_at=NOW() WHERE ticket_id=$1",[id]);
    if(type==='start'){await client.query("UPDATE tickets SET status='serving',service_started_at=NOW() WHERE ticket_id=$1",[id]);await client.query("UPDATE service_records SET started_at=NOW() WHERE ticket_id=$1",[id]);}
    if(type==='skip'){await client.query("UPDATE tickets SET status='skipped' WHERE ticket_id=$1",[id]);await client.query("DELETE FROM service_records WHERE ticket_id=$1",[id]);}
    if(type==='complete'){await client.query("UPDATE tickets SET status='completed',completed_at=NOW() WHERE ticket_id=$1",[id]);await client.query("UPDATE service_records SET completed_at=NOW() WHERE ticket_id=$1",[id]);}
    const eventType={recall:'recalled',start:'serving',skip:'skipped',complete:'completed'}[type];
    await client.query("INSERT INTO queue_events(ticket_id,user_id,event_type,notes) VALUES($1,$2,$3,$4)",[id,staffId,eventType,`Ticket ${type} action completed`]);
    if((type==='skip'||type==='complete')&&current.rows[0].counter_id) await client.query("UPDATE counters SET status='available' WHERE counter_id=$1",[current.rows[0].counter_id]);
    const result=await client.query("SELECT * FROM tickets WHERE ticket_id=$1",[id]);await client.query("COMMIT");queueChanged(`ticket_${eventType}`);res.json(result.rows[0]);
  }catch(error){await client.query("ROLLBACK");console.error(error);fail(res,500,`Unable to ${type} ticket`);}finally{client.release();}
}

module.exports={getCounters,getStaff,getActiveTickets,getPublicDisplay,getOverview,issueTicket,getTicketStatus,lookupTicket,submitFeedback,callNext,recall:(q,s)=>transition(q,s,"recall"),start:(q,s)=>transition(q,s,"start"),skip:(q,s)=>transition(q,s,"skip"),complete:(q,s)=>transition(q,s,"complete")};
