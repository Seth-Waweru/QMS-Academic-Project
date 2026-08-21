import { useEffect, useState } from "react";
import { api, subscribeQueue } from "../services/api";
import LiveWaitTime from "../components/LiveWaitTime";
import "../admin-panel.css";
import "../live-wait.css";
import "../milestone4.css";

export default function TicketLookupWithFeedback() {
  const [number, setNumber] = useState("");
  const [date, setDate] = useState(new Date().toISOString().slice(0, 10));
  const [ticket, setTicket] = useState(null);
  const [error, setError] = useState("");
  const [rating, setRating] = useState(5);
  const [comments, setComments] = useState("");
  const [feedbackSubmitted, setFeedbackSubmitted] = useState(false);
  const [busy, setBusy] = useState(false);

  useEffect(() => {
    if (!ticket?.ticket_id) return;
    const refresh = () => api.ticketStatus(ticket.ticket_id).then(setTicket).catch(() => {});
    const unsubscribe = subscribeQueue(refresh);
    const timer = setInterval(refresh, 5000);
    return () => { unsubscribe(); clearInterval(timer); };
  }, [ticket?.ticket_id]);

  const findTicket = async (event) => {
    event.preventDefault();
    setError("");
    setFeedbackSubmitted(false);
    try { setTicket(await api.lookupTicket(number, date)); }
    catch (lookupError) { setTicket(null); setError(lookupError.message); }
  };

  const submitFeedback = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError("");
    try {
      await api.feedback({ ticket_id: ticket.ticket_id, rating, comments });
      setFeedbackSubmitted(true);
    } catch (feedbackError) { setError(feedbackError.message); }
    finally { setBusy(false); }
  };

  return <main className="page narrow">
    <header className="page-title"><span className="eyebrow">Customer self-service</span><h1>Find my ticket</h1><p>Check your live status and rate the service after completion.</p></header>
    <form className="panel form no-print" onSubmit={findTicket}>
      <label>Ticket number<input value={number} onChange={(event) => setNumber(event.target.value)} placeholder="A001" required /></label>
      <label>Issue date<input type="date" value={date} onChange={(event) => setDate(event.target.value)} required /></label>
      <button className="button">Find my ticket</button>
      {error && !ticket && <p className="alert">{error}</p>}
    </form>
    {ticket && <section className="ticket printable-ticket">
      <span className="eyebrow">Live ticket</span><h1>{ticket.ticket_number}</h1><p><b>{ticket.service_name}</b></p>
      <div className="customer-wait-highlight"><small>Current estimated waiting time</small><LiveWaitTime minutes={ticket.estimated_wait_minutes} status={ticket.status} /><p>Updated automatically as the queue moves</p></div>
      <div className="ticket-info"><div><small>Status</small><b>{ticket.status}</b></div><div><small>Customers ahead</small><b>{ticket.customers_ahead ?? "—"}</b></div><div><small>Counter</small><b>{ticket.counter_number || "—"}</b></div><div><small>Issued</small><b>{new Date(ticket.issued_at).toLocaleString()}</b></div></div>
      {ticket.status === "completed" && !feedbackSubmitted && <form className="feedback no-print" onSubmit={submitFeedback}>
        <h3>Rate your service</h3><p>Select a rating from 1 to 5 stars.</p>
        <div className="stars">{[1, 2, 3, 4, 5].map((star) => <button type="button" className={star <= rating ? "selected" : ""} onClick={() => setRating(star)} key={star}>★</button>)}</div>
        <textarea value={comments} onChange={(event) => setComments(event.target.value)} placeholder="Optional comments" />
        <button className="button" disabled={busy}>{busy ? "Submitting…" : "Submit feedback"}</button>
      </form>}
      {feedbackSubmitted && <p className="info">Thank you. Your feedback was submitted.</p>}
      {error && ticket && <p className="alert">{error}</p>}
      <button className="button outline no-print" onClick={() => window.print()}>Print ticket</button>
    </section>}
  </main>;
}
