"""B09–B16 workload kernels."""
import sys
from collections import defaultdict

def fib(n):
    return n if n < 2 else fib(n-1)+fib(n-2)

class Node:
    def __init__(self,i): self.id=i; self.a=self.b=None

def graph(n):
    nodes=[Node(i) for i in range(n)]
    for i,v in enumerate(nodes): v.a=nodes[(i+1)%n]; v.b=nodes[(i+7)%n]
    return sum(v.a.id+v.b.id for v in nodes)

def strings(n):
    total=0
    for i in range(n):
        tag,a,b=f'item:{i%1000}:{i%97}'.split(':')
        if tag!='item': raise ValueError(tag)
        total+=int(a)+int(b)+1
    return total

class R0:
    def apply(self,i): return i
class R1:
    def apply(self,i): return i+1
class R2:
    def apply(self,i): return i+2
class R3:
    def apply(self,i): return i+3

def dispatch(n):
    receivers=[R0(),R1(),R2(),R3()]
    return sum(receivers[i%4].apply(i) for i in range(n))

def events(n):
    totals=[0]*8
    def listener(k):
        def callback(i): totals[k]+=i+k
        return callback
    callbacks=[listener(k) for k in range(8)]
    for i in range(n):
        for callback in callbacks: callback(i)
    return sum(totals)

def spatial(n, trace=None):
    buckets=defaultdict(list)
    for i in range(n):
        x,y=i%256,(i//256)%256
        buckets[x//8,y//8].append((i,x,y))
    total=0
    for q in range(32):
        matches=[] if trace is not None else None
        x,y=13*q%256,29*q%256
        for bx in range((x-12)//8,(x+12)//8+1):
            for by in range((y-12)//8,(y+12)//8+1):
                for i,a,b in buckets.get((bx,by),()):
                    if (a-x)**2+(b-y)**2<=144:
                        total+=i+1
                        if matches is not None: matches.append(i)
        if trace is not None: trace.append(sorted(matches))
    return total

def behavior(n, trace=None):
    agents=[[i%101,0] for i in range(n)]
    for _ in range(60):
        for a in agents:
            if a[0]<20: a[1]=2
            elif a[0]>=80: a[1]=1
            a[0]=max(0,min(100,a[0]+(-1,-3,5)[a[1]]))
        if trace is not None: trace.append(tuple(map(tuple,agents)))
    return sum(e+101*s for e,s in agents)

def inventory(n, trace=None):
    bags=[{k:(i+k)%8 for k in range(16)} for i in range(n)]
    initial=sum(sum(b.values()) for b in bags)
    for r in range(32):
        k=r%16
        for i in range(n):
            if bags[i][k]>0:
                bags[i][k]-=1; bags[(i+1)%n][k]+=1
        if trace is not None: trace.append(tuple(tuple(b[j] for j in range(16)) for b in bags))
    if sum(sum(b.values()) for b in bags)!=initial: raise ValueError('conservation')
    return sum(v*(1+i%17)*(1+k) for i,b in enumerate(bags) for k,v in b.items())

KERNELS=dict(zip(('B09','B10','B11','B12','B13','B14','B15','B16'),(fib,graph,strings,dispatch,events,spatial,behavior,inventory)))
if __name__=='__main__':
    wid,n,*repeat=sys.argv[1:]; n=int(n)
    if n<1: raise ValueError('positive size required')
    if not repeat:
        print(KERNELS[wid](n))
    else:
        import json,time
        warmups,samples=map(int,repeat)
        if warmups<0 or samples<1 or warmups+samples>10000: raise ValueError('invalid repeat counts')
        records=[]
        for _ in range(warmups+samples):
            start=time.perf_counter_ns()
            value=KERNELS[wid](n)
            records.append([time.perf_counter_ns()-start,value])
        print(json.dumps(records,allow_nan=False))
