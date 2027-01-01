local function run(id,n)
    local sum=0
    if id=="B01" then
        for i=0,n-1 do if i%2==0 then sum=sum+i else sum=sum-i end end
    elseif id=="B02" then
        local function f(i) return 3*i+1 end
        for i=0,n-1 do sum=sum+f(i) end
    elseif id=="B03" then
        local a={}
        for i=1,n do a[i]=i-1 end
        for i=1,n do a[i]=3*a[i]+1 end
        for i=1,n do sum=sum+a[i] end
    elseif id=="B04" then
        local m={}
        for i=0,n-1 do m[i]=3*i+1 end
        for i=0,n-1 do if i%2==0 then m[i]=i else m[i]=nil end end
        for _,v in pairs(m) do sum=sum+v+1 end
    elseif id=="B05" then
        for base=0,n-1,1000 do
            local batch={}
            for i=base,math.min(base+999,n-1) do
                batch[#batch+1]={a=i,b=i+1,c=i+2,d=i+3}
            end
            for _,r in ipairs(batch) do sum=sum+r.a+r.b+r.c+r.d end
        end
    elseif id=="B06" then
        local a={}
        for i=0,n-1 do a[i+1]={i/8,-i/8,.25,-.125} end
        for step=1,60 do
            for i=1,n do local e=a[i]; e[1]=e[1]+e[3]; e[2]=e[2]+e[4] end
        end
        for i=1,n do sum=sum+a[i][1]-a[i][2] end
    elseif id=="B08" then
        assert(n>=3)
        local vertices,triangles={},{}
        for i=0,n-1 do vertices[i+1]={i%256,math.floor(i/256)%256,i%17} end
        for _,v in ipairs(vertices) do v[1]=2*v[1]+1; v[2]=v[2]/2-2; v[3]=v[3]+3 end
        for i=1,n-2 do triangles[i]={1,i+1,i+2} end
        for _,t in ipairs(triangles) do
            for j=1,3 do local v=vertices[t[j]]; sum=sum+v[1]+2*v[2]+v[3] end
        end
    else error("unknown workload") end
    return sum
end

if BENCH_EMBEDDED then return run end
local n=assert(tonumber(arg[2]))
assert(n>=1 and n<=1000000 and n==math.floor(n))
print(string.format("%.17g",run(arg[1],n)))
