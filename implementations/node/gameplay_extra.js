function less(a,b){return a[0]!==b[0]?a[0]<b[0]:a[1]!==b[1]?a[1]<b[1]:a[2]<b[2];}
function push(heap,e){let i=heap.length;heap.push(e);while(i>0){const p=Math.floor((i-1)/2);if(!less(e,heap[p]))break;heap[i]=heap[p];i=p;}heap[i]=e;}
function pop(heap){const first=heap[0],last=heap.pop();let i=0;while(2*i+1<heap.length){let c=2*i+1;if(c+1<heap.length&&less(heap[c+1],heap[c]))c++;if(!less(heap[c],last))break;heap[i]=heap[c];i=c;}if(heap.length)heap[i]=last;return first;}
function search(w,h,blocked,start,goal){
    const heuristic=i=>Math.abs(i%w-goal%w)+Math.abs(Math.floor(i/w)-Math.floor(goal/w));
    const g=Array(w*h).fill(-1),heap=[];g[start]=0;const hs=heuristic(start);push(heap,[hs,hs,start,0]);
    while(heap.length){const [,,i,cost]=pop(heap);if(g[i]!==cost)continue;if(i===goal)return cost;const x=i%w,y=Math.floor(i/w);
        for(const [j,ok] of [[i+1,x+1<w],[i+w,y+1<h],[i-1,x>0],[i-w,y>0]])if(ok&&!blocked[j]&&(g[j]<0||cost+1<g[j])){g[j]=cost+1;const hn=heuristic(j);push(heap,[cost+1+hn,hn,j,cost+1]);}
    }return -1;
}
function path(mode){if(mode==='edges'){const empty=Array(9).fill(false),wall=empty.slice();for(const i of [1,4,7])wall[i]=true;return [search(3,3,empty,0,0),search(3,3,wall,0,2),search(3,3,empty,0,8)];}
    const blocked=[];for(let y=0;y<128;y++)for(let x=0;x<128;x++)blocked.push(x%8===4&&y%16!==0);
    const ds=[];let total=0;for(let q=0;q<32;q++){const d=search(128,128,blocked,(7*q%128)*128,((11*q+17)%128)*128+127);ds.push(d);total+=d;}return mode==='distances'?[...ds,total]:[total];}
function mesh(n){const vertices=[],triangles=[];for(let i=0;i<n;i++)vertices.push([i%256,Math.floor(i/256)%256,i%17]);for(let i=1;i<n-1;i++)triangles.push([0,i,i+1]);for(const v of vertices){v[0]=2*v[0]+1;v[1]=v[1]/2-2;v[2]+=3;}let total=0;for(const tri of triangles)for(const i of tri){const [x,y,z]=vertices[i];total+=x+2*y+z;}return total;}
const [wid,arg]=process.argv.slice(2),n=Number(arg);
if(process.argv.length===6){
    const run=wid==='B07'&&arg==='checksum'?()=>path(arg)[0]:wid==='B08'&&Number.isInteger(n)&&n>=3&&n<=1000000?()=>mesh(n):null;
    if(!run)process.exit(2);
    const records=[];
    for(let i=0;i<Number(process.argv[4])+Number(process.argv[5]);i++){
        const start=process.hrtime.bigint(),value=run();
        records.push([Number(process.hrtime.bigint()-start),value]);
    }
    console.log(JSON.stringify(records));
}else if(wid==='B07'&&['edges','distances','checksum'].includes(arg))console.log(path(arg).join(' '));else if(wid==='B08'&&Number.isInteger(n)&&n>=3&&n<=1000000)console.log(mesh(n));else process.exit(2);
