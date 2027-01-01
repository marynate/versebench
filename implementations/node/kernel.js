const [workload, raw] = process.argv.slice(2);
const n = Number(raw);
if (!Number.isInteger(n) || n < 1 || n > 1000000) throw Error("invalid size");
function run() {
let total = 0;
if (workload === "B01") {
    for (let i = 0; i < n; i++) {
        if (i % 2 === 0) total += i;
        else total -= i;
    }
} else if (workload === "B03") {
    const values = [];
    for (let i = 0; i < n; i++) values.push(i);
    for (let i = 0; i < n; i++) values[i] = 3 * values[i] + 1;
    for (const value of values) total += value;
} else if (workload === "B06") {
    const entities = [];
    for (let i = 0; i < n; i++) entities.push([i / 8, -i / 8, .25, -.125]);
    for (let tick = 0; tick < 60; tick++) {
        for (const e of entities) {
            e[0] += e[2];
            e[1] += e[3];
        }
    }
    for (const e of entities) total += e[0] - e[1];
} else throw Error("unknown workload");
return total;
}
if (process.argv.length === 6) {
    const warmups = Number(process.argv[4]), samples = Number(process.argv[5]);
    const records = [];
    for (let i = 0; i < warmups + samples; i++) {
        const start = process.hrtime.bigint();
        const value = run();
        records.push([Number(process.hrtime.bigint() - start), value]);
    }
    console.log(JSON.stringify(records));
} else console.log(JSON.stringify(run()));
