import { useCallback, useEffect, useState } from "react";
import { api, subscribeQueue } from "../services/api";
import "../counter-board.css";

const emptyData = { statistics: {}, waitingTickets: [], activeTickets: [], counters: [], staff: [], recentCompleted: [] };

export default function MultiCounterBoard() {
  const [data, setData] = useState(emptyData);
  const [notice, setNotice] = useState("");
  const [busyCounter, setBusyCounter] = useState(null);
  const load = useCallback(() => api.overview().then(setData).catch((error) => setNotice(error.message)), []);
  useEffect(() => { load(); const unsubscribe=subscribeQueue(load);const timer = setInterval(load, 5000); return () => {unsubscribe();clearInterval(timer)}; }, [load]);

  const callNext = async (counter) => {
    setBusyCounter(counter.counter_id);
    try {
      const ticket = await api.callNext({ counter_id: counter.counter_id });
      setNotice(`${ticket.ticket_number} called to Counter ${counter.counter_number}; ${ticket.staff_name} was assigned automatically.`);
      await load();
    } catch (error) { setNotice(error.message); }
    finally { setBusyCounter(null); }
  };

  const action = async (ticket, actionName) => {
    setBusyCounter(ticket.counter_id);
    try {
      const endpoint = actionName === "complete" ? "complete-workflow" : actionName;
      await api.ticketAction(ticket.ticket_id, endpoint, ticket.staff_id);
      setNotice(`${ticket.ticket_number}: ${actionName} successful. Counter ${ticket.counter_number} is ${actionName === "complete" || actionName === "skip" ? "available" : ticket.status}.`);
      await load();
    } catch (error) { setNotice(error.message); }
    finally { setBusyCounter(null); }
  };

  const stats = data.statistics;
  return <main className="page counter-page">
    <header className="page-title title-row"><div><span className="eyebrow">M/M/c multi-server queue</span><h1>Counter operations</h1><p>All five counters can serve customers independently and simultaneously.</p></div><button className="button outline" onClick={load}>Refresh counters</button></header>
    <section className="stats four"><article><span>Waiting</span><b>{stats.waiting || 0}</b></article><article><span>Called</span><b>{stats.called || 0}</b></article><article><span>Serving</span><b>{stats.serving || 0}</b></article><article><span>Completed</span><b>{stats.completed || 0}</b></article></section>
    {notice && <p className="info">{notice}</p>}
    <section className="counter-grid">
      {data.counters.map((counter) => {
        const ticket = data.activeTickets.find((item) => Number(item.counter_id) === Number(counter.counter_id));
        const isBusy = Boolean(ticket);
        return <article className={`counter-card ${isBusy ? "busy" : counter.status}`} key={counter.counter_id}>
          <header><div><span>Counter</span><strong>{counter.counter_number}</strong></div><p>{counter.counter_name}</p><i>{isBusy ? ticket.status : counter.status}</i></header>
          {ticket ? <div className="counter-active"><span className="eyebrow">Current ticket</span><h2>{ticket.ticket_number}</h2><p>{ticket.full_name}</p><small>{ticket.service_name}</small><div className="counter-meta"><div><span>Auto-assigned staff</span><b>{ticket.staff_name}</b></div><div>{ticket.status === "serving" ? <><span>Service elapsed</span><ServiceTimer elapsedSeconds={ticket.service_elapsed_seconds}/></> : <><span>Service timer</span><b className="service-timer">Not started</b></>}</div></div><div className="counter-actions">{ticket.status === "called" && <CalledActions ticket={ticket} action={action}/>} {ticket.status === "serving" && <button className="complete" onClick={() => action(ticket,"complete")}>Done · Open counter</button>}</div></div> : <div className="counter-available"><div className="available-icon">✓</div><h3>Ready for customer</h3><p>The system will assign the least-used available staff member automatically.</p><button className="button full" disabled={busyCounter === counter.counter_id || counter.status !== "available"} onClick={() => callNext(counter)}>{busyCounter === counter.counter_id ? "Assigning…" : "Call next ticket"}</button></div>}
        </article>;
      })}
    </section>
    <section className="panel queue compact-queue"><header><h2>Central waiting queue</h2><p>{data.waitingTickets.length} customers · priority order · live predictions</p></header><div className="table-wrap"><table><thead><tr><th>Position</th><th>Ticket</th><th>Customer</th><th>Service</th><th>Priority</th><th>Estimated wait</th><th>Prediction basis</th></tr></thead><tbody>{data.waitingTickets.map((ticket,index)=><tr key={ticket.ticket_id}><td>{index+1}</td><td><b className="blue">{ticket.ticket_number}</b></td><td>{ticket.full_name}</td><td>{ticket.service_name}</td><td><span className="pill">{ticket.priority>1?"Priority":"Normal"}</span></td><td><b className="wait-estimate">{ticket.estimated_wait_min_minutes}–{ticket.estimated_wait_max_minutes} min</b></td><td><small>{ticket.customers_ahead} ahead · {ticket.compatible_counters} counters · {ticket.prediction_confidence} confidence</small></td></tr>)}</tbody></table></div></section>
  </main>;
}

function CalledActions({ticket,action}){const[now,setNow]=useState(Date.now());useEffect(()=>{const timer=setInterval(()=>setNow(Date.now()),1000);return()=>clearInterval(timer)},[]);const remaining=Math.max(0,30-Math.floor((now-new Date(ticket.called_at).getTime())/1000)),ready=remaining===0;return <><small>{ready?"Response time elapsed — recall or mark no-show":`Customer response countdown: ${remaining}s`}</small><button disabled={!ready} onClick={()=>action(ticket,"recall")}>Recall</button><button className="primary" onClick={()=>action(ticket,"start")}>Start</button><button className="danger" disabled={!ready} onClick={()=>action(ticket,"skip")}>No-show</button></>}

function ServiceTimer({ elapsedSeconds }) {
  const [seconds, setSeconds] = useState(Math.max(0, Number(elapsedSeconds) || 0));
  useEffect(() => { setSeconds(Math.max(0, Number(elapsedSeconds) || 0)); }, [elapsedSeconds]);
  useEffect(() => { const timer = setInterval(() => setSeconds((value) => value + 1), 1000); return () => clearInterval(timer); }, []);
  const hours = Math.floor(seconds / 3600), minutes = Math.floor((seconds % 3600) / 60), remaining = seconds % 60;
  return <b className="service-timer">{hours ? `${String(hours).padStart(2,"0")}:` : ""}{String(minutes).padStart(2,"0")}:{String(remaining).padStart(2,"0")}</b>;
}
