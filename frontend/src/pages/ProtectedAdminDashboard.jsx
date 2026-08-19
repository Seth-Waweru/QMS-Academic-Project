import { useEffect, useState } from "react";
import { Navigate, useNavigate } from "react-router-dom";
import { api } from "../services/api";
import AdminPanel from "./AdminPanelSafe";
import "../unified-dashboard.css";

export default function ProtectedAdminDashboard(){
  const [state,setState]=useState(localStorage.getItem("qms_staff_token")?"checking":"signed-out"),navigate=useNavigate();
  useEffect(()=>{if(state!=="checking")return;api.me().then(user=>setState(["admin","administrator"].includes(String(user.role_name).toLowerCase())?"signed-in":"wrong-role")).catch(()=>setState("signed-out"))},[state]);
  const logout=async()=>{try{await api.logout()}catch{/* Session may have expired. */}localStorage.removeItem("qms_staff_token");localStorage.removeItem("qms_staff_user");navigate("/admin-login",{replace:true})};
  if(state==="signed-out")return <Navigate to="/admin-login" replace/>;
  if(state==="wrong-role")return <main className="page narrow"><p className="alert">This account is not an administrator.</p><button className="button" onClick={logout}>Return to administrator login</button></main>;
  if(state==="checking")return <main className="auth-check"><div className="login-mark">A</div><p>Verifying administrator session…</p></main>;
  return <div className="unified-dashboard"><div className="dashboard-switcher"><div><span className="workspace-label">Restricted portal</span><strong>System Administration</strong></div><div className="dashboard-tabs"><button className="logout-button" onClick={logout}>Sign out</button></div></div><AdminPanel/></div>;
}
