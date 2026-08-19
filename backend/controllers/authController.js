const pool = require("../config/db");
const { verifyPassword } = require("../utils/passwordUtils");
const { createSession, destroySession, readToken } = require("../middleware/auth");
const { hashPassword } = require("../utils/passwordUtils");
const { randomBytes } = require("node:crypto");
const resetTokens = new Map();

function validPassword(password) {
  return password.length >= 8 && /[A-Z]/.test(password) && /[a-z]/.test(password) && /\d/.test(password);
}

async function register(req, res) {
  const fullName=String(req.body.full_name||"").trim(),username=String(req.body.username||"").trim(),email=String(req.body.email||"").trim().toLowerCase(),phone=String(req.body.phone_number||"").trim(),password=String(req.body.password||"");
  if(!fullName||!username||!email||!password)return res.status(400).json({error:"Full name, username, email, and password are required"});
  if(!/^[a-zA-Z0-9._-]{3,50}$/.test(username))return res.status(400).json({error:"Username must be 3–50 characters and use letters, numbers, dots, underscores, or hyphens"});
  if(!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))return res.status(400).json({error:"A valid email address is required"});
  if(!validPassword(password))return res.status(400).json({error:"Password must contain at least 8 characters, uppercase, lowercase, and a number"});
  try{const duplicate=await pool.query("SELECT 1 FROM users WHERE LOWER(username)=LOWER($1) OR LOWER(email)=LOWER($2)",[username,email]);if(duplicate.rowCount)return res.status(409).json({error:"Username or email is already registered"});const role=await pool.query("SELECT role_id FROM roles WHERE LOWER(role_name)='staff'");if(!role.rowCount)return res.status(500).json({error:"Staff role is not configured"});const passwordHash=await hashPassword(password);const result=await pool.query(`INSERT INTO users(full_name,username,password_hash,role_id,phone_number,email,status) VALUES($1,$2,$3,$4,$5,$6,'pending') RETURNING user_id,full_name,username,email,status,created_at`,[fullName,username,passwordHash,role.rows[0].role_id,phone||null,email]);res.status(201).json({...result.rows[0],message:"Account created and awaiting administrator approval."});}catch(error){console.error(error);res.status(500).json({error:"Unable to create staff account"});}
}

async function forgotPassword(req,res){
  const username=String(req.body.username||"").trim(),email=String(req.body.email||"").trim().toLowerCase();
  if(!username||!email)return res.status(400).json({error:"Username and email are required"});
  try{const result=await pool.query("SELECT user_id FROM users WHERE LOWER(username)=LOWER($1) AND LOWER(email)=LOWER($2) AND status='active'",[username,email]);const response={message:"If the account details match, a reset token has been created."};if(result.rowCount){const token=randomBytes(24).toString("hex");resetTokens.set(token,{userId:result.rows[0].user_id,expiresAt:Date.now()+15*60*1000});if(process.env.NODE_ENV!=="production")response.demo_reset_token=token;}res.json(response);}catch(error){console.error(error);res.status(500).json({error:"Unable to process password recovery"});}
}

async function resetPassword(req,res){
  const token=String(req.body.token||""),password=String(req.body.password||"");const record=resetTokens.get(token);
  if(!record||record.expiresAt<=Date.now()){resetTokens.delete(token);return res.status(400).json({error:"Reset token is invalid or has expired"});}
  if(!validPassword(password))return res.status(400).json({error:"Password must contain at least 8 characters, uppercase, lowercase, and a number"});
  try{await pool.query("UPDATE users SET password_hash=$1 WHERE user_id=$2",[await hashPassword(password),record.userId]);resetTokens.delete(token);res.json({success:true,message:"Password updated. You can now sign in."});}catch(error){console.error(error);res.status(500).json({error:"Unable to reset password"});}
}

async function login(req, res) {
  const username = String(req.body.username || "").trim();
  const password = String(req.body.password || "");
  if (!username || !password) return res.status(400).json({ error: "Username and password are required" });
  try {
    const result = await pool.query(`SELECT u.user_id,u.full_name,u.username,u.password_hash,r.role_name FROM users u JOIN roles r ON r.role_id=u.role_id WHERE LOWER(u.username)=LOWER($1) AND u.status='active'`, [username]);
    const user = result.rows[0];
    if (!user || !(await verifyPassword(password, user.password_hash))) return res.status(401).json({ error: "Invalid username or password" });
    if (["admin","administrator"].includes(String(user.role_name).toLowerCase())) return res.status(403).json({error:"Administrators must use the Administrator Portal"});
    const safeUser = { user_id: user.user_id, full_name: user.full_name, username: user.username, role_name: user.role_name };
    res.json({ ...createSession(safeUser), user: safeUser });
  } catch (error) { console.error(error); res.status(500).json({ error: "Unable to sign in" }); }
}

async function adminLogin(req,res){
  const username=String(req.body.username||"").trim(),password=String(req.body.password||"");
  if(!username||!password)return res.status(400).json({error:"Username and password are required"});
  try{const result=await pool.query(`SELECT u.user_id,u.full_name,u.username,u.password_hash,r.role_name FROM users u JOIN roles r ON r.role_id=u.role_id WHERE LOWER(u.username)=LOWER($1) AND u.status='active'`,[username]);const user=result.rows[0],isAdmin=["admin","administrator"].includes(String(user?.role_name||"").toLowerCase());if(!user||!isAdmin||!(await verifyPassword(password,user.password_hash)))return res.status(401).json({error:"Invalid administrator credentials"});const safeUser={user_id:user.user_id,full_name:user.full_name,username:user.username,role_name:user.role_name};res.json({...createSession(safeUser),user:safeUser});}catch(error){console.error(error);res.status(500).json({error:"Unable to sign in to the administrator portal"});}
}

function me(req, res) { res.json(req.user); }
function logout(req, res) { destroySession(readToken(req)); res.json({ success: true }); }
module.exports = { login, adminLogin, register, forgotPassword, resetPassword, me, logout };
