require("dotenv").config();
const fs = require("node:fs");
const path = require("node:path");
const pool = require("../config/db");

async function applyOptimizations() {
  const sqlPath = path.join(__dirname, "..", "database", "optimization.sql");
  const sql = fs.readFileSync(sqlPath, "utf8");
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    await client.query(sql);
    await client.query("ANALYZE tickets");
    await client.query("ANALYZE queue_events");
    await client.query("ANALYZE service_records");
    await client.query("COMMIT");
    const result = await client.query(`SELECT indexname FROM pg_indexes WHERE schemaname='public' AND indexname LIKE 'idx_%' ORDER BY indexname`);
    console.log(`Database optimization complete. ${result.rowCount} performance indexes available.`);
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
    await pool.end();
  }
}

applyOptimizations().catch((error) => {
  console.error("Database optimization failed:", error.message);
  process.exitCode = 1;
});
