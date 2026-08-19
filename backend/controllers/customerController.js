const pool = require("../config/db");

const createCustomer = async (req, res) => {
    try {
        const { full_name, phone_number, email } = req.body;

        if (!full_name || !full_name.trim()) {
            return res.status(400).json({
                error: "Customer full name is required"
            });
        }

        const result = await pool.query(
            `
                INSERT INTO customers (full_name, phone_number, email)
                VALUES ($1, $2, $3)
                RETURNING customer_id, full_name, phone_number, email, created_at
            `,
            [
                full_name.trim(),
                phone_number?.trim() || null,
                email?.trim() || null
            ]
        );

        return res.status(201).json(result.rows[0]);
    } catch (error) {
        console.error("Create customer error:", error);
        return res.status(500).json({ error: "Unable to create customer" });
    }
};

const getCustomerById = async (req, res) => {
    try {
        const { id } = req.params;

        if (!/^\d+$/.test(id)) {
            return res.status(400).json({ error: "Invalid customer ID" });
        }

        const result = await pool.query(
            `
                SELECT customer_id, full_name, phone_number, email, created_at
                FROM customers
                WHERE customer_id = $1
            `,
            [id]
        );

        if (result.rowCount === 0) {
            return res.status(404).json({ error: "Customer not found" });
        }

        return res.json(result.rows[0]);
    } catch (error) {
        console.error("Get customer error:", error);
        return res.status(500).json({ error: "Unable to retrieve customer" });
    }
};

module.exports = {
    createCustomer,
    getCustomerById
};
