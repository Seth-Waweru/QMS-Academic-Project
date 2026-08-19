import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { api } from "../services/api";
import "../auth-dashboard.css";
import StaffOverview from "./MultiCounterBoard";
import ReportsPage from "./ReportsPage";
import "../unified-dashboard.css";

export default function UnifiedDashboard({ initialTab = "queue" }) {
  const [activeTab, setActiveTab] = useState(initialTab);
  const navigate = useNavigate();
  const user = JSON.parse(localStorage.getItem("qms_staff_user") || "null");
  const logout = async () => {
    try { await api.logout(); } catch { /* Session may already have expired. */ }
    localStorage.removeItem("qms_staff_token");
    localStorage.removeItem("qms_staff_user");
    navigate("/login", { replace: true });
  };
  return <div className="unified-dashboard">
    <div className="dashboard-switcher">
      <div><span className="workspace-label">Staff workspace</span><strong>Operations & Analytics</strong></div>
      <div className="dashboard-tabs" role="tablist" aria-label="Dashboard sections">
        <button className={activeTab === "queue" ? "active" : ""} onClick={() => setActiveTab("queue")} role="tab" aria-selected={activeTab === "queue"}><span>01</span> Queue Operations</button>
        <button className={activeTab === "reports" ? "active" : ""} onClick={() => setActiveTab("reports")} role="tab" aria-selected={activeTab === "reports"}><span>02</span> Reports & Analytics</button>
        <button className="logout-button" onClick={logout}>Sign out {user?.full_name?.split(" ")[0]}</button>
      </div>
    </div>
    {activeTab === "queue" ? <StaffOverview /> : <ReportsPage />}
  </div>;
}
