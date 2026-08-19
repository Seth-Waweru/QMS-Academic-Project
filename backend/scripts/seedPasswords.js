require("dotenv").config();
const pool = require("../config/db");
const { hashPassword } = require("../utils/passwordUtils");

async function seed() {
  const adminHash = await hashPassword("Admin@2026");
  const staffHash = await hashPassword("Staff@2026");
  await pool.query(`UPDATE users u SET password_hash=CASE WHEN LOWER(r.role_name)='administrator' THEN $1 ELSE $2 END FROM roles r WHERE r.role_id=u.role_id`, [adminHash, staffHash]);
  console.log("Academic demo passwords updated for active administrator and staff accounts.");
  await pool.end();
}
seed().catch((error) => { console.error(error.message); process.exitCode = 1; });
