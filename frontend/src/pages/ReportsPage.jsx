import { useEffect, useState } from "react";
import { api } from "../services/api";
import "../reports.css";

const csvCell = (value) => `"${String(value ?? "").replaceAll('"', '""')}"`;

export default function ReportsPage({ embedded = false }) {
  const [from, setFrom] = useState("");
  const [to, setTo] = useState("");
  const [report, setReport] = useState(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  const generate = async () => {
    setLoading(true); setError("");
    try { setReport(await api.report(from, to)); }
    catch (err) { setError(err.message); }
    finally { setLoading(false); }
  };
  useEffect(() => { generate(); }, []);

  const downloadCsv = () => {
    const rows = [["Queue Management System Report"], ["Generated", report.generatedAt], ["From", from || "All time"], ["To", to || "All time"], [], ["Summary"], ...Object.entries(report.summary), [], ["Customer Feedback (by service completion date)"], ["Completed services", report.feedback.completed_services], ["Feedback responses", report.feedback.responses], ["Response rate", `${report.feedback.response_rate || 0}%`], ["Average rating", report.feedback.average_rating == null ? "No feedback" : `${report.feedback.average_rating}/5`], [], ["Service Performance"], ["Service", "Tickets", "Completed", "Average Service Minutes"], ...report.servicePerformance.map((row) => [row.service_name, row.total_tickets, row.completed, row.average_service_minutes])];
    const csv = rows.map((row) => row.map(csvCell).join(",")).join("\r\n");
    const link = document.createElement("a");
    link.href = URL.createObjectURL(new Blob([csv], { type: "text/csv;charset=utf-8" }));
    link.download = `queue-report-${from || "all"}-${to || "all"}.csv`;
    link.click(); URL.revokeObjectURL(link.href);
  };

  const s = report?.summary || {};
  const ReportContainer = embedded ? "section" : "main";
  return <ReportContainer className="page wide reports-page">
    <header className="page-title title-row report-heading"><div><span className="eyebrow">Analytics module</span><h1>Management report</h1><p>Queue performance, service delivery, resource use, and customer satisfaction.</p></div><div className="report-actions"><button className="button outline" disabled={!report} onClick={downloadCsv}>Download CSV</button><button className="button" disabled={!report} onClick={() => window.print()}>Print / Save PDF</button></div></header>
    <section className="panel report-filters"><label>From date<input type="date" value={from} onChange={(e) => setFrom(e.target.value)}/></label><label>To date<input type="date" value={to} onChange={(e) => setTo(e.target.value)}/></label><button className="button" onClick={generate} disabled={loading}>{loading ? "Generating…" : "Generate report"}</button></section>
    {error && <p className="alert">{error}</p>}
    {report && <><div className="report-meta">Generated {new Date(report.generatedAt).toLocaleString()} · Period: {from || "Beginning"} to {to || "Present"}</div>
      <section className="report-kpis"><Kpi label="Total tickets" value={s.total_tickets}/><Kpi label="Completed" value={s.completed}/><Kpi label="Average wait" value={`${s.average_wait_minutes || 0} min`}/><Kpi label="Average service" value={`${s.average_service_minutes || 0} min`}/><Kpi label="Feedback rating" value={report.feedback.average_rating == null ? "No feedback" : `${report.feedback.average_rating}/5`}/></section>
      <section className="report-status"><Status label="Waiting" value={s.waiting}/><Status label="Called" value={s.called}/><Status label="Serving" value={s.serving}/><Status label="Skipped" value={s.skipped}/><Status label="Cancelled" value={s.cancelled}/></section>
      <ReportTable title="Service performance" columns={["Service","Tickets","Completed","Average minutes"]} rows={report.servicePerformance.map(r=>[r.service_name,r.total_tickets,r.completed,r.average_service_minutes||"—"])}/>
      <div className="report-columns"><ReportTable title="Staff performance" columns={["Staff member","Completed","Average minutes"]} rows={report.staffPerformance.map(r=>[r.staff_name,r.completed_services,r.average_service_minutes||"—"])}/><ReportTable title="Counter performance" columns={["Counter","Completed","Average minutes"]} rows={report.counterPerformance.map(r=>[`Counter ${r.counter_number}`,r.completed_services,r.average_service_minutes||"—"])}/></div>
      <section className="panel feedback-summary"><div><span className="eyebrow">Customer feedback</span><h2>{report.feedback.average_rating == null ? "No feedback" : report.feedback.average_rating} {report.feedback.average_rating != null && <small>out of 5</small>}</h2><p>{report.feedback.responses} of {report.feedback.completed_services} completed services responded</p><p><b>{report.feedback.response_rate || 0}% response rate</b></p><small>Calculated using services completed during the selected period.</small></div><div className="rating-bars">{[5,4,3,2,1].map(n=><div key={n}><span>{n} star</span><i><b style={{width:`${report.feedback.responses ? (Number(report.feedback[["","one_star","two_star","three_star","four_star","five_star"][n]])/report.feedback.responses)*100 : 0}%`}}/></i><strong>{report.feedback[["","one_star","two_star","three_star","four_star","five_star"][n]]}</strong></div>)}</div></section>
      <ReportTable title="Daily ticket volume" columns={["Date","Tickets issued","Completed"]} rows={report.dailyVolume.map(r=>[new Date(r.report_date).toLocaleDateString(),r.tickets,r.completed])}/>
    </>}
  </ReportContainer>;
}

function Kpi({label,value}){return <article><span>{label}</span><strong>{value}</strong></article>}
function Status({label,value}){return <article><b>{value || 0}</b><span>{label}</span></article>}
function ReportTable({title,columns,rows}){return <section className="panel report-table"><header><h2>{title}</h2></header><div className="table-wrap"><table><thead><tr>{columns.map(c=><th key={c}>{c}</th>)}</tr></thead><tbody>{rows.map((row,i)=><tr key={i}>{row.map((cell,j)=><td key={j}>{cell}</td>)}</tr>)}</tbody></table></div></section>}
