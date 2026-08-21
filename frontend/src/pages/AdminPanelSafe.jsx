import { useCallback, useEffect, useState } from "react";
import { api } from "../services/api";
import ReportsPage from "./ReportsPage";
import "../admin-panel.css";

const empty = { users: [], services: [], counters: [], mappings: [], settings: [] };

export default function AdminPanelSafe() {
  const [data, setData] = useState(empty);
  const [audit, setAudit] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [section, setSection] = useState("staff");

  const load = useCallback(async () => {
    try {
      const [adminData, auditData] = await Promise.all([api.adminOverview(), api.audit()]);
      setData({
        users: Array.isArray(adminData?.users) ? adminData.users : [],
        services: Array.isArray(adminData?.services) ? adminData.services : [],
        counters: Array.isArray(adminData?.counters) ? adminData.counters : [],
        mappings: Array.isArray(adminData?.mappings) ? adminData.mappings : [],
        settings: Array.isArray(adminData?.settings) ? adminData.settings : [],
      });
      setAudit(Array.isArray(auditData) ? auditData : []);
      setError("");
    } catch (loadError) {
      setError(loadError.message || "Unable to load administration data");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { load(); }, [load]);

  const update = async (operation, message = "Change saved successfully.") => {
    try { setError(""); setNotice(""); await operation(); await load(); setNotice(message); }
    catch (updateError) { setError(updateError.message); }
  };

  if (loading) return <main className="page"><p className="info">Loading administration…</p></main>;

  return <main className="page admin-page">
    <header className="page-title">
      <span className="eyebrow">Administrator controls</span>
      <h1>System administration</h1>
      <p>This portal controls who can use the system, which counters handle each service, how the queue behaves, and who performed each queue action.</p>
    </header>
    {error && <p className="alert">{error}</p>}
    {notice && <p className="info admin-notice">✓ {notice}</p>}

    <nav className="admin-subnav" aria-label="Administration sections">
      <button className={section === "staff" ? "active" : ""} onClick={() => setSection("staff")}><span>1</span> Staff Accounts</button>
      <button className={section === "routing" ? "active" : ""} onClick={() => setSection("routing")}><span>2</span> Counter Routing</button>
      <button className={section === "settings" ? "active" : ""} onClick={() => setSection("settings")}><span>3</span> System Settings</button>
      <button className={section === "audit" ? "active" : ""} onClick={() => setSection("audit")}><span>4</span> Audit Activity</button>
      <button className={section === "reports" ? "active" : ""} onClick={() => setSection("reports")}><span>5</span> Management Reports</button>
    </nav>

    {section === "staff" && <section className="panel">
      <h2>Staff accounts</h2>
      <p className="section-help"><b>Purpose:</b> Control who is allowed to enter the Staff Dashboard. New registrations remain pending until an administrator verifies them.</p>
      <div className="status-legend"><span><i className="pending"></i><b>Pending</b> awaiting approval</span><span><i className="active"></i><b>Active</b> can sign in</span><span><i className="inactive"></i><b>Inactive</b> access blocked</span></div>
      <div className="admin-grid">{data.users.map((user) => <article key={user.user_id}>
        <div><b>{user.full_name}</b><small>{user.username} · {user.role_name}</small></div>
        <select aria-label={`Account status for ${user.full_name}`} value={user.status} onChange={(event) => update(() => api.userStatus(user.user_id, event.target.value), `${user.full_name}'s account is now ${event.target.value}.`)}>
          <option value="pending">Pending</option><option value="active">Active</option><option value="inactive">Inactive</option>
        </select>
      </article>)}{!data.users.length&&<p className="info">No staff accounts were returned.</p>}</div>
    </section>}

    {section === "routing" && <section className="panel">
      <h2>Service-to-counter routing</h2>
      <p className="section-help"><b>Purpose:</b> Decide which counters are qualified to handle each banking service. The automatic queue will only send a customer to a checked counter.</p>
      <div className="routing-example"><b>How to read this:</b> A checked box beside “Loan Application — Counter 4” means Counter 4 may call loan customers. Changes save immediately.</div>
      <div className="mapping-table">{data.services.map((service) => <div className="mapping-row" key={service.service_id}>
        <strong>{service.service_name}</strong>
        {data.counters.map((counter) => {
          const enabled = data.mappings.some((item) => Number(item.counter_id) === Number(counter.counter_id) && Number(item.service_id) === Number(service.service_id) && item.status === "active");
          return <label key={counter.counter_id} title={`Counter ${counter.counter_number}`}>
            <input type="checkbox" checked={enabled} onChange={(event) => update(() => api.mapping(counter.counter_id, service.service_id, event.target.checked), `${service.service_name} routing for Counter ${counter.counter_number} was updated.`)}/>
            <span>Counter {counter.counter_number}</span>
          </label>;
        })}
      </div>)}{!data.services.length&&<p className="info">No services were returned.</p>}</div>
    </section>}

    {section === "settings" && <section className="panel"><h2>System settings</h2><p className="section-help"><b>Purpose:</b> Change general queue rules. Enter a value and press its Save button; a confirmation appears above.</p><div className="settings-grid">
      {data.settings.map((setting) => <SettingControl key={setting.setting_key} setting={setting} save={(value)=>update(()=>api.setting(setting.setting_key,value),`${setting.description || setting.setting_key} was saved.`)}/>)}{!data.settings.length&&<p className="info">No system settings were returned.</p>}
    </div></section>}

    {section === "audit" && <section className="panel"><h2>Recent audit activity</h2><p className="section-help"><b>Purpose:</b> Provide accountability by showing the ticket, action, responsible staff member, and exact time. This information is read-only.</p><div className="audit-head"><b>Ticket</b><b>Action</b><b>Performed by</b><b>Date and time</b></div><div className="audit-list">
      {audit.slice(0, 50).map((event) => <article key={event.event_id}><b>{event.ticket_number}</b><span>{event.event_type}</span><span>{event.staff_name || "System"}</span><time>{new Date(event.created_at).toLocaleString()}</time></article>)}
      {!audit.length && <p>No queue activity has been recorded.</p>}
    </div></section>}
    {section === "reports" && <ReportsPage embedded/>}
  </main>;
}

function SettingControl({setting,save}){const[value,setValue]=useState(setting.setting_value),[saving,setSaving]=useState(false);useEffect(()=>setValue(setting.setting_value),[setting.setting_value]);const submit=async()=>{setSaving(true);try{await save(value)}finally{setSaving(false)}};return <div className="setting-control"><label htmlFor={`setting-${setting.setting_key}`}><b>{setting.description||setting.setting_key}</b><small>Database key: {setting.setting_key} · Type: {setting.data_type}</small></label><div><input id={`setting-${setting.setting_key}`} value={value} onChange={event=>setValue(event.target.value)}/><button className="button" disabled={saving||value===setting.setting_value} onClick={submit}>{saving?"Saving…":"Save"}</button></div></div>}
