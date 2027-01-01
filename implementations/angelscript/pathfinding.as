class Entry { int f,h,id,g; }
bool less(Entry@ a, Entry@ b) {
    if(a.f!=b.f) return a.f<b.f;
    if(a.h!=b.h) return a.h<b.h;
    return a.id<b.id;
}
void push(array<Entry@> &inout heap, Entry@ e) {
    int i=int(heap.length()); heap.insertLast(e);
    while(i>0) { int p=(i-1)/2; if(!less(e,heap[p])) break; @heap[i]=heap[p]; i=p; }
    @heap[i]=e;
}
Entry@ pop(array<Entry@> &inout heap) {
    Entry@ first=heap[0]; Entry@ last=heap[heap.length()-1]; heap.removeLast();
    int i=0, n=int(heap.length());
    while(2*i+1<n) { int c=2*i+1; if(c+1<n && less(heap[c+1],heap[c])) c++; if(!less(heap[c],last)) break; @heap[i]=heap[c]; i=c; }
    if(n>0) @heap[i]=last;
    return first;
}
int magnitude(int x) { return x<0?-x:x; }
int heuristic(int id,int goal,int w) { return magnitude(id%w-goal%w)+magnitude(id/w-goal/w); }
void visit(int id,int cost,int goal,int w,const array<bool> &in blocked,array<int> &inout g,array<Entry@> &inout heap) {
    int ng=cost+1;
    if(blocked[id] || (g[id]>=0 && ng>=g[id])) return;
    g[id]=ng; Entry@ e=Entry(); e.h=heuristic(id,goal,w); e.f=ng+e.h; e.id=id; e.g=ng; push(heap,e);
}
int search(int w,int h,const array<bool> &in blocked,int start,int goal) {
    array<int> g(w*h,-1); array<Entry@> heap; g[start]=0;
    Entry@ initial=Entry(); initial.h=heuristic(start,goal,w); initial.f=initial.h; initial.id=start; initial.g=0; push(heap,initial);
    while(heap.length()>0) {
        Entry@ e=pop(heap); int id=e.id,cost=e.g;
        if(g[id]!=cost) continue;
        if(id==goal) return cost;
        int x=id%w,y=id/w;
        if(x+1<w) visit(id+1,cost,goal,w,blocked,g,heap);
        if(y+1<h) visit(id+w,cost,goal,w,blocked,g,heap);
        if(x>0) visit(id-1,cost,goal,w,blocked,g,heap);
        if(y>0) visit(id-w,cost,goal,w,blocked,g,heap);
    }
    return -1;
}
int pathfinding(bool distances=false) {
    array<bool> blocked(128*128,false);
    for(int y=0;y<128;y++) for(int x=0;x<128;x++) if(x%8==4 && y%16!=0) blocked[y*128+x]=true;
    int total=0;
    for(int q=0;q<32;q++) { int d=search(128,128,blocked,(7*q%128)*128,((11*q+17)%128)*128+127); total+=d; if(distances) print(""+d+"\n"); }
    return total;
}
int main() {
    array<string>@ args=getCommandLineArgs(); if(args.length()!=1) return 2;
    if(args[0]=="edges") { array<bool> empty(9,false),wall(9,false); wall[1]=true; wall[4]=true; wall[7]=true; print(""+search(3,3,empty,0,0)+" "+search(3,3,wall,0,2)+" "+search(3,3,empty,0,8)+"\n"); }
    else if(args[0]=="distances" || args[0]=="checksum") print(""+pathfinding(args[0]=="distances")+"\n");
    else return 2;
    return 0;
}
