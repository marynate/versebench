import sys

def push(heap,e):
    i=len(heap); heap.append(e)
    while i:
        p=(i-1)//2
        if not e<heap[p]: break
        heap[i]=heap[p]; i=p
    heap[i]=e

def pop(heap):
    first=heap[0]; last=heap.pop(); i=0
    while 2*i+1<len(heap):
        c=2*i+1
        if c+1<len(heap) and heap[c+1]<heap[c]: c+=1
        if not heap[c]<last: break
        heap[i]=heap[c]; i=c
    if heap: heap[i]=last
    return first

def search(w,h,blocked,start,goal):
    def heuristic(i): return abs(i%w-goal%w)+abs(i//w-goal//w)
    g=[-1]*(w*h); g[start]=0; hs=heuristic(start); heap=[(hs,hs,start,0)]
    while heap:
        _,_,i,cost=pop(heap)
        if g[i]!=cost: continue
        if i==goal: return cost
        x,y=i%w,i//w
        for j,ok in ((i+1,x+1<w),(i+w,y+1<h),(i-1,x>0),(i-w,y>0)):
            if ok and not blocked[j] and (g[j]<0 or cost+1<g[j]):
                g[j]=cost+1; hn=heuristic(j); push(heap,(cost+1+hn,hn,j,cost+1))
    return -1

def path(mode):
    if mode=='edges':
        empty=[False]*9; wall=empty.copy()
        for i in (1,4,7): wall[i]=True
        return [search(3,3,empty,0,0),search(3,3,wall,0,2),search(3,3,empty,0,8)]
    blocked=[x%8==4 and y%16!=0 for y in range(128) for x in range(128)]
    ds=[search(128,128,blocked,(7*q%128)*128,((11*q+17)%128)*128+127) for q in range(32)]
    return ds+[sum(ds)] if mode=='distances' else [sum(ds)]

def mesh(n):
    vertices=[[i%256,(i//256)%256,i%17] for i in range(n)]
    triangles=[(0,i,i+1) for i in range(1,n-1)]
    for v in vertices: v[0]=2*v[0]+1; v[1]=v[1]/2-2; v[2]+=3
    total=0
    for tri in triangles:
        for i in tri:
            x,y,z=vertices[i]; total+=x+2*y+z
    return total

if __name__=='__main__':
    wid,arg=sys.argv[1:]
    if wid=='B07' and arg in ('edges','distances','checksum'): print(*path(arg))
    elif wid=='B08' and 3<=int(arg)<=1000000: print(mesh(int(arg)))
    else: raise SystemExit(2)
