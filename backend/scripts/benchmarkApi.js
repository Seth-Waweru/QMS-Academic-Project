const { performance } = require("node:perf_hooks");

const URL = process.env.TEST_API_URL || "http://localhost:5000/api/dashboard/overview";
const RUNS = 20;

async function benchmark() {
  const durations = [];
  for (let run = 0; run < RUNS; run += 1) {
    const start = performance.now();
    const response = await fetch(URL);
    if (!response.ok) throw new Error(`Request failed with HTTP ${response.status}`);
    await response.json();
    durations.push(performance.now() - start);
  }
  const sorted = [...durations].sort((a, b) => a - b);
  const average = durations.reduce((total, value) => total + value, 0) / RUNS;
  console.log(JSON.stringify({ runs: RUNS, averageMs: Number(average.toFixed(2)), minimumMs: Number(sorted[0].toFixed(2)), maximumMs: Number(sorted.at(-1).toFixed(2)) }, null, 2));
}

benchmark().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
