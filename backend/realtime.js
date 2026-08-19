let broadcast = () => {};
function setBroadcaster(fn) { broadcast = fn; }
function queueChanged(event = "queue_changed") { broadcast({ type: event, at: new Date().toISOString() }); }
module.exports = { setBroadcaster, queueChanged };
