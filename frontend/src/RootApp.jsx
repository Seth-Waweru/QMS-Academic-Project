import { BrowserRouter, NavLink, Route, Routes } from "react-router-dom";
import HomePage from "./pages/HomePage";
import CustomerPage from "./pages/CustomerExperienceLive";
import ProtectedDashboard from "./pages/ProtectedDashboard";
import LoginPage from "./pages/SecureLoginPage";
import RegisterPage from "./pages/RegisterPage";
import ForgotPasswordPage from "./pages/ForgotPasswordPage";
import QueueDisplay from "./pages/FullQueueDisplayAlert";
import TicketLookupPage from "./pages/TicketLookupWithFeedback";
import AdminLoginPage from "./pages/AdminLoginPage";
import ProtectedAdminDashboard from "./pages/ProtectedAdminDashboard";
import "./qms.css";
import "./visual-upgrade.css";
import "./interactive-background.css";
import "./mobile-login.css";

function Navigation() {
  return <header className="navbar"><NavLink className="brand" to="/"><b>Q</b><span>QueueFlow<small>Management System</small></span></NavLink><nav><NavLink to="/" end>Home</NavLink><NavLink to="/customer">Take a Ticket</NavLink><NavLink to="/ticket-status">Find Ticket</NavLink><NavLink to="/staff">Staff</NavLink><NavLink to="/admin-login">Administrator</NavLink><NavLink to="/display">Queue Display</NavLink></nav></header>;
}

export default function RootApp() {
  return <BrowserRouter><Navigation/><Routes><Route path="/" element={<HomePage/>}/><Route path="/customer" element={<CustomerPage/>}/><Route path="/ticket-status" element={<TicketLookupPage/>}/><Route path="/login" element={<LoginPage/>}/><Route path="/admin-login" element={<AdminLoginPage/>}/><Route path="/admin" element={<ProtectedAdminDashboard/>}/><Route path="/register" element={<RegisterPage/>}/><Route path="/forgot-password" element={<ForgotPasswordPage/>}/><Route path="/staff" element={<ProtectedDashboard/>}/><Route path="/display" element={<QueueDisplay/>}/><Route path="/reports" element={<ProtectedDashboard initialTab="reports"/>}/><Route path="*" element={<HomePage/>}/></Routes></BrowserRouter>;
}
