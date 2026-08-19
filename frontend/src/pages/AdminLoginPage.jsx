import { useState } from "react";
import { Link, useNavigate } from "react-router-dom";
import { api } from "../services/api";
import PasswordInput from "../components/PasswordInput";
import { AccountLayout } from "./SecureLoginPage";
import "../login.css";
import "../accounts.css";

export default function AdminLoginPage(){
  const navigate=useNavigate(),[username,setUsername]=useState(""),[password,setPassword]=useState(""),[error,setError]=useState(""),[busy,setBusy]=useState(false);
  const submit=async event=>{event.preventDefault();setBusy(true);setError("");try{const result=await api.adminLogin(username,password);localStorage.setItem("qms_staff_token",result.token);localStorage.setItem("qms_staff_user",JSON.stringify(result.user));navigate("/admin",{replace:true});}catch(loginError){setError(loginError.message)}finally{setBusy(false)}};
  return <AccountLayout><section className="login-card"><div className="login-mark">A</div><span className="eyebrow">Administrator portal</span><h2>System administration</h2><p>This entrance is restricted to authorized system administrators.</p><form onSubmit={submit}><label>Administrator username<input autoComplete="username" value={username} onChange={e=>setUsername(e.target.value)} required/></label><label>Password<PasswordInput value={password} onChange={e=>setPassword(e.target.value)}/></label>{error&&<p className="alert">{error}</p>}<button className="button full" disabled={busy}>{busy?"Verifying…":"Enter administrator portal"}</button></form><div className="account-links"><Link to="/login">Return to staff login</Link></div></section></AccountLayout>;
}
