const BASE_URL = import.meta.env.VITE_API_URL || "http://localhost:5000/api";
const responseCache = new Map();
async function request(path, options = {}) {
  const token = localStorage.getItem("qms_staff_token");
  const response = await fetch(`${BASE_URL}${path}`, { ...options, headers: { "Content-Type": "application/json", ...(token ? { Authorization: `Bearer ${token}` } : {}), ...options.headers } });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.error || "Request failed");
  return data;
}

async function cachedRequest(path, lifetimeMs = 60000) {
  const cached = responseCache.get(path);
  if (cached && Date.now() - cached.savedAt < lifetimeMs) return cached.data;
  const data = await request(path);
  responseCache.set(path, { data, savedAt: Date.now() });
  return data;
}
export const api = {
  services: () => cachedRequest("/services"),
  waiting: () => request("/tickets/waiting"),
  dashboard: () => request("/dashboard"),
  createCustomer: (body) => request("/customers", { method: "POST", body: JSON.stringify(body) }),
  createTicket: (body) => request("/tickets", { method: "POST", body: JSON.stringify(body) }),
  call: (id) => request(`/tickets/${id}/call`, { method: "POST" }),
  counters: () => request("/counters"),
  staff: () => request("/staff"),
  active: () => request("/tickets/active"),
  callNext: (body) => request("/tickets/call-next", { method: "POST", body: JSON.stringify(body) }),
  ticketAction: (id, action, staff_id) => request(`/tickets/${id}/${action}`, { method: "POST", body: JSON.stringify({ staff_id }) }),
  overview: () => request("/dashboard/overview"),
  ticketStatus: (id) => request(`/tickets/${id}/status`),
  lookupTicket: (number,date) => request(`/ticket-lookup?number=${encodeURIComponent(number)}&date=${encodeURIComponent(date)}`),
  feedback: (body) => request("/feedback", { method: "POST", body: JSON.stringify(body) }),
  report: (from, to) => {
    const params = new URLSearchParams();
    if (from) params.set("from", from);
    if (to) params.set("to", to);
    return request(`/reports/summary${params.size ? `?${params}` : ""}`);
  },
  display: () => request("/display"),
  login: (username, password) => request("/auth/login", { method: "POST", body: JSON.stringify({ username, password }) }),
  adminLogin: (username, password) => request("/auth/admin-login", { method: "POST", body: JSON.stringify({ username, password }) }),
  me: () => request("/auth/me"),
  logout: () => request("/auth/logout", { method: "POST" }),
  register: (body) => request("/auth/register", { method: "POST", body: JSON.stringify(body) }),
  forgotPassword: (username, email) => request("/auth/forgot-password", { method: "POST", body: JSON.stringify({ username, email }) }),
  resetPassword: (token, password) => request("/auth/reset-password", { method: "POST", body: JSON.stringify({ token, password }) }),
  adminOverview:()=>request("/admin/overview"),
  audit:()=>request("/admin/audit"),
  userStatus:(id,status)=>request(`/admin/users/${id}/status`,{method:"PATCH",body:JSON.stringify({status})}),
  serviceStatus:(id,status)=>request(`/admin/services/${id}/status`,{method:"PATCH",body:JSON.stringify({status})}),
  counterStatus:(id,status)=>request(`/admin/counters/${id}/status`,{method:"PATCH",body:JSON.stringify({status})}),
  mapping:(counter_id,service_id,enabled)=>request("/admin/mappings",{method:"PUT",body:JSON.stringify({counter_id,service_id,enabled})}),
  setting:(key,value)=>request(`/admin/settings/${key}`,{method:"PATCH",body:JSON.stringify({value})}),
};

export function subscribeQueue(onChange){
  const base=new URL(BASE_URL),protocol=base.protocol==="https:"?"wss:":"ws:";
  const socket=new WebSocket(`${protocol}//${base.host}/ws`);
  socket.onmessage=event=>{try{const message=JSON.parse(event.data);if(message.type!=="connected")onChange(message)}catch{/* Ignore malformed broadcasts. */}};
  return()=>socket.close();
}
