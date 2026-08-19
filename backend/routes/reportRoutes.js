const router = require("express").Router();
const { getSummaryReport } = require("../controllers/reportController");
const { requireAuth } = require("../middleware/auth");
router.use(requireAuth);
router.get("/summary", getSummaryReport);
module.exports = router;
