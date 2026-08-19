const { randomBytes } = require("node:crypto");
const sessions = new Map();
const SESSION_LENGTH_MS = 8 * 60 * 60 * 1000;

function createSession(user) {
  const token = randomBytes(32).toString("hex");
  sessions.set(token, { user, expiresAt: Date.now() + SESSION_LENGTH_MS });
  return { token, expiresAt: new Date(Date.now() + SESSION_LENGTH_MS).toISOString() };
}

function readToken(req) {
  const value = req.headers.authorization || "";
  return value.startsWith("Bearer ") ? value.slice(7) : null;
}

function requireAuth(req, res, next) {
  const token = readToken(req);
  const session = token && sessions.get(token);
  if (!session || session.expiresAt <= Date.now()) {
    if (token) sessions.delete(token);
    return res.status(401).json({ error: "Staff authentication is required" });
  }
  req.user = session.user;
  req.authToken = token;
  next();
}

function destroySession(token) { if (token) sessions.delete(token); }
module.exports = { createSession, requireAuth, destroySession, readToken };
