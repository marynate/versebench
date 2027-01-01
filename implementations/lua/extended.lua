local function fib(n) if n<2 then return n end return fib(n-1)+fib(n-2) end
local function graph(n)
 local a={} for i=1,n do a[i]={id=i-1} end
 for i=1,n do a[i].a=a[i%n+1];a[i].b=a[(i+6)%n+1] end
 local s=0 for i=1,n do s=s+a[i].a.id+a[i].b.id end return s
end
local function strings(n)
 local s=0 for i=0,n-1 do local text='item:'..(i%1000)..':'..(i%97);local tag,a,b=text:match('^([^:]+):([^:]+):([^:]+)$');assert(tag=='item');s=s+tonumber(a)+tonumber(b)+1 end return s
end
local function dispatch(n)
 local r={{apply=function(self,i)return i end},{apply=function(self,i)return i+1 end},{apply=function(self,i)return i+2 end},{apply=function(self,i)return i+3 end}}
 local s=0 for i=0,n-1 do s=s+r[i%4+1]:apply(i) end return s
end
local function events(n)
 local sums,callbacks={},{} for k=1,8 do sums[k]=0;local j=k;callbacks[k]=function(i)sums[j]=sums[j]+i+j-1 end end
 for i=0,n-1 do for k=1,8 do callbacks[k](i) end end local s=0 for k=1,8 do s=s+sums[k] end return s
end
local function spatial(n)
 local buckets={} for i=0,n-1 do local x,y=i%256,math.floor(i/256)%256;local k=math.floor(x/8)*32+math.floor(y/8);local b=buckets[k];if not b then b={};buckets[k]=b end;b[#b+1]={i,x,y} end
 local s=0 for q=0,31 do local x,y=13*q%256,29*q%256
 for bx=math.max(0,math.floor((x-12)/8)),math.min(31,math.floor((x+12)/8)) do
 for by=math.max(0,math.floor((y-12)/8)),math.min(31,math.floor((y+12)/8)) do
 local b=buckets[bx*32+by];if b then for _,p in ipairs(b) do local dx,dy=p[2]-x,p[3]-y;if dx*dx+dy*dy<=144 then s=s+p[1]+1 end end end
 end end end return s
end
local function behavior(n)
 local a={} for i=1,n do a[i]={(i-1)%101,0} end local d={-1,-3,5}
 for t=1,60 do for i=1,n do local v=a[i];if v[1]<20 then v[2]=2 elseif v[1]>=80 then v[2]=1 end;v[1]=math.max(0,math.min(100,v[1]+d[v[2]+1])) end end
 local s=0 for i=1,n do s=s+a[i][1]+101*a[i][2] end return s
end
local function inventory(n)
 local a={} for i=1,n do local b={} for k=0,15 do b['item'..k]=(i-1+k)%8 end a[i]=b end
 local function quantity()local s=0 for i=1,n do for _,v in pairs(a[i]) do s=s+v end end return s end
 local initial=quantity()
 for r=0,31 do local k='item'..(r%16);for i=1,n do local b,c=a[i],a[i%n+1];if b[k]>0 then b[k]=b[k]-1;c[k]=c[k]+1 end end end
 assert(quantity()==initial);local s=0 for i=1,n do for k=0,15 do s=s+a[i]['item'..k]*(1+(i-1)%17)*(1+k) end end return s
end
local kernels={B09=fib,B10=graph,B11=strings,B12=dispatch,B13=events,B14=spatial,B15=behavior,B16=inventory}
local function run(w,n) assert(kernels[w] and n and n==math.floor(n) and n>=1 and n<=(w=='B09' and 24 or 1000000));return kernels[w](n) end
if BENCH_EMBEDDED then return run end
assert(#arg==2 and arg[2]:match('^%d+$'));print(string.format('%.0f',run(arg[1],tonumber(arg[2]))))
