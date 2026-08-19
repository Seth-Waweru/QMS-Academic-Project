import { useEffect, useState } from "react";
import { api, subscribeQueue } from "../services/api";
import "../display-list.css";

export default function FullQueueDisplay() {
  const [waiting, setWaiting] = useState([]);
  const [active, setActive] = useState([]);
  const [time, setTime] = useState(new Date());
  useEffect(() => {
    const load = () => api.display().then((data) => { setWaiting(data.waitingTickets); setActive(data.activeTickets); }).catch(() => {});
    load();
    const unsubscribe=subscribeQueue(async message=>{await load();if(message.type==="ticket_called"){try{const audio=new(window.AudioContext||window.webkitAudioContext)(),osc=audio.createOscillator(),gain=audio.createGain();osc.connect(gain);gain.connect(audio.destination);osc.frequency.value=880;gain.gain.value=.12;osc.start();osc.stop(audio.currentTime+.35);}catch{/* Browser sound can require a user gesture. */}}});
    const queueTimer = setInterval(load, 5000);
    const clockTimer = setInterval(() => setTime(new Date()), 1000);
    return () => { unsubscribe(); clearInterval(queueTimer); clearInterval(clockTimer); };
  }, []);
  const current = active[0];
  return <main className="display"><header><div><span>QUEUEFLOW</span><b>Service Queue</b></div><time>{time.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })}<small>{time.toLocaleDateString([], { weekday: "long", day: "numeric", month: "long" })}</small></time></header><section><div className="serving"><span>Now serving</span><b>{current?.ticket_number || "—"}</b><p>{current ? `Please proceed to Counter ${current.counter_number}` : "Waiting for the next customer call"}</p></div><div className="next"><h2>All waiting tickets <small>Live update · {waiting.length} waiting</small></h2><div className="full-display-list">{waiting.map((ticket, index) => <div className="display-row" key={ticket.ticket_id}><span>{String(index + 1).padStart(2, "0")}</span><b>{ticket.ticket_number}</b><p>{ticket.service_name}</p></div>)}{!waiting.length && <p>The queue is clear.</p>}</div></div></section><footer>Please watch the screen and proceed when your ticket is called.</footer></main>;
}
