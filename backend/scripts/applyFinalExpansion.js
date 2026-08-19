require("dotenv").config();
const fs = require("node:fs");
const path = require("node:path");
const pool = require("../config/db");

(async () => {
  try {
    const sql = fs.readFileSync(path.join(__dirname, "../database/final-expansion.sql"), "utf8");
    await pool.query(sql);
    console.log("Final database expansion applied successfully.");
  } catch (error) {
    console.error("Expansion failed:", error.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
