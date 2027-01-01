'use strict';
function fib(n) { return n < 2 ? n : fib(n-1)+fib(n-2); }
class Node { constructor(i) { this.id=i; this.a=null; this.b=null; } }
function graph(n) {
  const nodes=Array.from({length:n},(_,i)=>new Node(i));
  for(let i=0;i<n;i++){nodes[i].a=nodes[(i+1)%n];nodes[i].b=nodes[(i+7)%n];}
  let total=0; for(const v of nodes) total+=v.a.id+v.b.id; return total;
}
function strings(n) {
  let total=0; for(let i=0;i<n;i++){
    const [tag,a,b]=`item:${i%1000}:${i%97}`.split(':');
    if(tag!=='item') throw Error('tag'); total+=Number(a)+Number(b)+1;
  } return total;
}
class R0 { apply(i){return i;} } class R1 { apply(i){return i+1;} }
class R2 { apply(i){return i+2;} } class R3 { apply(i){return i+3;} }
function dispatch(n){const r=[new R0(),new R1(),new R2(),new R3()];let total=0;for(let i=0;i<n;i++)total+=r[i%4].apply(i);return total;}
function events(n){const totals=Array(8).fill(0);const callbacks=totals.map((_,k)=>i=>{totals[k]+=i+k;});for(let i=0;i<n;i++)for(const cb of callbacks)cb(i);return totals.reduce((a,b)=>a+b,0);}
function spatial(n,trace=null){
  const buckets=new Map();
  for(let i=0;i<n;i++){const x=i%256,y=Math.floor(i/256)%256,k=Math.floor(x/8)*32+Math.floor(y/8);if(!buckets.has(k))buckets.set(k,[]);buckets.get(k).push([i,x,y]);}
  let total=0;
  for(let q=0;q<32;q++){
    const x=13*q%256,y=29*q%256,matches=trace?[]:null;
    for(let bx=Math.max(0,Math.floor((x-12)/8));bx<=Math.min(31,Math.floor((x+12)/8));bx++)
      for(let by=Math.max(0,Math.floor((y-12)/8));by<=Math.min(31,Math.floor((y+12)/8));by++)
        for(const [i,a,b] of buckets.get(bx*32+by)||[])if((a-x)**2+(b-y)**2<=144){total+=i+1;if(matches)matches.push(i);}
    if(trace)trace.push(matches.sort((a,b)=>a-b));
  } return total;
}
function behavior(n,trace=null){const agents=Array.from({length:n},(_,i)=>[i%101,0]);for(let t=0;t<60;t++){for(const a of agents){if(a[0]<20)a[1]=2;else if(a[0]>=80)a[1]=1;a[0]=Math.max(0,Math.min(100,a[0]+[-1,-3,5][a[1]]));}if(trace)trace.push(agents.map(a=>a.slice()));}return agents.reduce((s,a)=>s+a[0]+101*a[1],0);}
function inventory(n,trace=null){
  const bags=Array.from({length:n},(_,i)=>new Map(Array.from({length:16},(_,k)=>[k,(i+k)%8])));
  const quantity=()=>bags.reduce((s,b)=>s+Array.from(b.values()).reduce((a,v)=>a+v,0),0),initial=quantity();
  for(let r=0;r<32;r++){const k=r%16;for(let i=0;i<n;i++){const a=bags[i],b=bags[(i+1)%n];if(a.get(k)>0){a.set(k,a.get(k)-1);b.set(k,b.get(k)+1);}}if(trace)trace.push(bags.map(b=>Array.from(b.values())));}
  if(quantity()!==initial)throw Error('conservation');let total=0;for(let i=0;i<n;i++)for(const [k,v] of bags[i])total+=v*(1+i%17)*(1+k);return total;
}
const kernels={B09:fib,B10:graph,B11:strings,B12:dispatch,B13:events,B14:spatial,B15:behavior,B16:inventory};
if(require.main===module){
  const [w,size,...extra]=process.argv.slice(2),n=Number(size);
  if(!Object.hasOwn(kernels,w)||!/^\d+$/.test(size)||!Number.isSafeInteger(n)||n<1||n>(w==='B09'?24:1000000))process.exit(2);
  if(!extra.length)console.log(kernels[w](n));
  else if(extra.length===1&&extra[0]==='trace'){if(!['B14','B15','B16'].includes(w))process.exit(2);const trace=[];kernels[w](n,trace);console.log(JSON.stringify(trace));}
  else if(extra.length===2&&extra.every(x=>/^\d+$/.test(x))){
    const [warm,samples]=extra.map(Number);
    if(samples<1||warm+samples>10000)process.exit(2);
    const records=[];
    for(let i=0;i<warm+samples;i++){const start=process.hrtime.bigint(),value=kernels[w](n);records.push([Number(process.hrtime.bigint()-start),value]);}
    console.log(JSON.stringify(records));
  }else process.exit(2);
}
module.exports=kernels;
