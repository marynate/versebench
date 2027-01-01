const [wid, raw] = process.argv.slice(2);
const n = Number(raw);
if (!Number.isInteger(n) || n < 1 || n > 1000000) throw Error("invalid size");
function f(x) { return 3*x+1; }
class Record {
    constructor(i) { this.a=i; this.b=i+1; this.c=i+2; this.d=i+3; }
}
function run() {
let total = 0;
if (wid === "B02") {
    for (let i=0; i<n; i++) total += f(i);
} else if (wid === "B04") {
    const values = new Map();
    for (let i=0; i<n; i++) values.set(i,3*i+1);
    for (let i=0; i<n; i+=2) values.set(i,i);
    for (let i=1; i<n; i+=2) values.delete(i);
    for (const value of values.values()) total += value+1;
} else if (wid === "B05") {
    for (let start=0; start<n; start+=1000) {
        const batch=[];
        for (let i=start; i<Math.min(start+1000,n); i++) batch.push(new Record(i));
        for (const r of batch) total += r.a+r.b+r.c+r.d;
    }
} else throw Error("unknown workload");
return total;
}
if (process.argv.length === 6) {
    const records=[];
    for(let i=0;i<Number(process.argv[4])+Number(process.argv[5]);i++) {
        const start=process.hrtime.bigint(), value=run();
        records.push([Number(process.hrtime.bigint()-start),value]);
    }
    console.log(JSON.stringify(records));
} else console.log(JSON.stringify(run()));
