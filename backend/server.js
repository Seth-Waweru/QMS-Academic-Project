require("./appServer");
return;
require("dotenv").config();

const express = require("express");
const cors = require("cors");
const pool = require("./config/db");
const customerRoutes = require("./routes/customerRoutes");
const workflowRoutes = require("./routes/workflowRoutes");
const reportRoutes = require("./routes/reportRoutes");
const authRoutes = require("./routes/authRoutes");

const app = express();

app.use(cors());
app.use(express.json());

app.use("/api/customers", customerRoutes);
app.use("/api", workflowRoutes);
app.use("/api/reports", reportRoutes);
app.use("/api/auth", authRoutes);

// ----------------------------
// TEST DATABASE CONNECTION
// ----------------------------

app.get("/", (req, res) => {
    res.send("Queue Management System Backend Running");
});

app.get("/api/test-db", async (req, res) => {

    try {

        const result = await pool.query("SELECT NOW()");

        res.json({
            success: true,
            serverTime: result.rows[0]
        });

    } catch (err) {

        console.error(err);

        res.status(500).json({
            success: false,
            error: err.message
        });

    }

});

// ----------------------------
// GET ALL SERVICES
// ----------------------------

app.get("/api/services", async (req, res) => {

    try {

        const result = await pool.query(`
            SELECT *
            FROM services
            WHERE status='active'
            ORDER BY service_name
        `);

        res.json(result.rows);

    } catch (err) {

        res.status(500).json({
            error: err.message
        });

    }

});

// ----------------------------
// GET WAITING TICKETS
// ----------------------------

app.get("/api/tickets/waiting", async (req, res) => {

    try {

        const result = await pool.query(`

        SELECT
            t.ticket_id,
            t.ticket_number,
            c.full_name,
            s.service_name,
            t.priority,
            t.status,
            t.issued_at

        FROM tickets t

        JOIN customers c
            ON t.customer_id=c.customer_id

        JOIN services s
            ON t.service_id=s.service_id

        WHERE t.status='waiting'

        ORDER BY t.issued_at;

        `);

        res.json(result.rows);

    } catch (err) {

        res.status(500).json({
            error: err.message
        });

    }

});

// ----------------------------
// CREATE NEW TICKET
// ----------------------------

app.post("/api/tickets", async (req, res) => {

    try {

        const {

            customer_id,
            service_id

        } = req.body;

        const next = await pool.query(`
            SELECT COUNT(*)+1 AS next_number
            FROM tickets
        `);

        const number = "A" + String(next.rows[0].next_number).padStart(3, "0");

        const insert = await pool.query(

        `

        INSERT INTO tickets
        (
            ticket_number,
            customer_id,
            service_id,
            priority,
            status,
            issued_at
        )

        VALUES
        (
            $1,
            $2,
            $3,
            1,
            'waiting',
            NOW()
        )

        RETURNING *;

        `,

        [
            number,
            customer_id,
            service_id
        ]

        );

        res.json(insert.rows[0]);

    } catch (err) {

        res.status(500).json({
            error: err.message
        });

    }

});

// ----------------------------
// CALL NEXT CUSTOMER
// ----------------------------

app.post("/api/tickets/:id/call", async (req, res) => {

    try {

        const id = req.params.id;

        const result = await pool.query(

        `
        UPDATE tickets

        SET

            status='called',
            called_at=NOW()

        WHERE ticket_id=$1

        RETURNING *;
        `,

        [id]

        );

        res.json(result.rows[0]);

    } catch (err) {

        res.status(500).json({
            error: err.message
        });

    }

});

// ----------------------------
// COMPLETE CUSTOMER
// ----------------------------

app.post("/api/tickets/:id/complete", async (req, res) => {

    try {

        const id = req.params.id;

        const result = await pool.query(

        `
        UPDATE tickets

        SET

            status='completed',
            completed_at=NOW()

        WHERE ticket_id=$1

        RETURNING *;
        `,

        [id]

        );

        res.json(result.rows[0]);

    } catch (err) {

        res.status(500).json({
            error: err.message
        });

    }

});

// ----------------------------
// DASHBOARD STATISTICS
// ----------------------------

app.get("/api/dashboard", async (req, res) => {

    try {

        const waiting = await pool.query(
            "SELECT COUNT(*) FROM tickets WHERE status='waiting'"
        );

        const called = await pool.query(
            "SELECT COUNT(*) FROM tickets WHERE status='called'"
        );

        const completed = await pool.query(
            "SELECT COUNT(*) FROM tickets WHERE status='completed'"
        );

        res.json({

            waiting: waiting.rows[0].count,
            called: called.rows[0].count,
            completed: completed.rows[0].count

        });

    } catch (err) {

        res.status(500).json({
            error: err.message
        });

    }

});

// ----------------------------

app.listen(process.env.PORT, () => {

    console.log(`Server running on port ${process.env.PORT}`);

});
