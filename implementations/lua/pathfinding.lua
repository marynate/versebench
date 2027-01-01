local function less(a,b)
    if a[1]~=b[1] then return a[1]<b[1] end
    if a[2]~=b[2] then return a[2]<b[2] end
    return a[3]<b[3]
end
local function push(heap,e)
    local i=#heap+1
    while i>1 do
        local p=math.floor(i/2)
        if not less(e,heap[p]) then break end
        heap[i]=heap[p]; i=p
    end
    heap[i]=e
end
local function pop(heap)
    local first,last=heap[1],heap[#heap]
    heap[#heap]=nil
    local i=1
    while i*2<=#heap do
        local c=i*2
        if c+1<=#heap and less(heap[c+1],heap[c]) then c=c+1 end
        if not less(heap[c],last) then break end
        heap[i]=heap[c]; i=c
    end
    if #heap>0 then heap[i]=last end
    return first
end
local function search(w,h,blocked,start,goal)
    local function heuristic(id)
        return math.abs(id%w-goal%w)+math.abs(math.floor(id/w)-math.floor(goal/w))
    end
    local g,heap={[start]=0},{}
    local hs=heuristic(start)
    push(heap,{hs,hs,start,0})
    while #heap>0 do
        local e=pop(heap)
        local id,cost=e[3],e[4]
        if g[id]==cost then
            if id==goal then return cost end
            local x,y=id%w,math.floor(id/w)
            local function visit(nextid)
                local ng=cost+1
                if not blocked[nextid] and (g[nextid]==nil or ng<g[nextid]) then
                    g[nextid]=ng
                    local hn=heuristic(nextid)
                    push(heap,{ng+hn,hn,nextid,ng})
                end
            end
            if x+1<w then visit(id+1) end
            if y+1<h then visit(id+w) end
            if x>0 then visit(id-1) end
            if y>0 then visit(id-w) end
        end
    end
    return -1
end
local function path(mode)
if mode=="edges" then
    print(search(3,3,{},0,0),search(3,3,{[1]=true,[4]=true,[7]=true},0,2),search(3,3,{},0,8))
else
    local blocked={}
    for y=0,127 do for x=0,127 do
        if x%8==4 and y%16~=0 then blocked[y*128+x]=true end
    end end
    local total=0
    for q=0,31 do
        local d=search(128,128,blocked,(7*q%128)*128,( (11*q+17)%128)*128+127)
        total=total+d
        if mode=="distances" then io.write(d,"\n") end
    end
    return total
end
end
if BENCH_EMBEDDED then return function(id,n) return path("checksum") end end
local result=path(arg[1])
if result~=nil then print(result) end
