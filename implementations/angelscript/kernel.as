int64 f(int i) { return 3 * int64(i) + 1; }
class Record { int a,b,c,d; }
class Entity { double x,y,vx,vy; }
class Vertex { double x,y,z; }
class Triangle { int a,b,c; }
double run(const string &in id, int n) {
    int64 sum=0;
    if(id=="B01") {
        for(int i=0;i<n;i++) { if(i%2==0) sum+=i; else sum-=i; }
    } else if(id=="B02") {
        for(int i=0;i<n;i++) sum+=f(i);
    } else if(id=="B03") {
        array<int64> a(n);
        for(int i=0;i<n;i++) a[i]=i;
        for(int i=0;i<n;i++) a[i]=3*a[i]+1;
        for(int i=0;i<n;i++) sum+=a[i];
    } else if(id=="B04") {
        dictionary m;
        for(int i=0;i<n;i++) m.set(""+i, int64(3)*i+1);
        for(int i=0;i<n;i++) { if(i%2==0) m.set(""+i,int64(i)); else m.delete(""+i); }
        array<string>@ keys=m.getKeys();
        for(uint i=0;i<keys.length();i++) { int64 v; m.get(keys[i],v); sum+=v+1; }
    } else if(id=="B05") {
        for(int base=0;base<n;base+=1000) {
            int end=base+1000; if(end>n) end=n;
            array<Record@> batch;
            for(int i=base;i<end;i++) { Record@ r=Record(); r.a=i; r.b=i+1; r.c=i+2; r.d=i+3; batch.insertLast(r); }
            for(uint i=0;i<batch.length();i++) { Record@ r=batch[i]; sum+=int64(r.a)+r.b+r.c+r.d; }
        }
    } else if(id=="B06") {
        array<Entity@> a(n);
        for(int i=0;i<n;i++) { Entity@ e=Entity(); e.x=i/8.0; e.y=-i/8.0; e.vx=0.25; e.vy=-0.125; @a[i]=e; }
        for(int step=0;step<60;step++) for(int i=0;i<n;i++) { Entity@ e=a[i]; e.x+=e.vx; e.y+=e.vy; }
        double total=0; for(int i=0;i<n;i++) total+=a[i].x-a[i].y; return total;
    } else if(id=="B08") {
        array<Vertex@> vertices(n); array<Triangle@> triangles(n-2);
        for(int i=0;i<n;i++) { Vertex@ v=Vertex(); v.x=i%256; v.y=(i/256)%256; v.z=i%17; @vertices[i]=v; }
        for(int i=0;i<n;i++) { Vertex@ v=vertices[i]; v.x=2*v.x+1; v.y=v.y/2-2; v.z+=3; }
        for(int i=1;i<n-1;i++) { Triangle@ t=Triangle(); t.a=0; t.b=i; t.c=i+1; @triangles[i-1]=t; }
        double total=0; for(uint i=0;i<triangles.length();i++) { Triangle@ t=triangles[i]; total+=scalar(vertices[t.a])+scalar(vertices[t.b])+scalar(vertices[t.c]); } return total;
    }
    return double(sum);
}
double scalar(Vertex@ v) { return v.x+2*v.y+v.z; }
int main() {
    array<string>@ args=getCommandLineArgs();
    if(args.length()!=2) return 2;
    string id=args[0]; int n=int(parseInt(args[1]));
    if(n<1 || n>1000000 || (id=="B08" && n<3)) return 2;
    if(id!="B01" && id!="B02" && id!="B03" && id!="B04" && id!="B05" && id!="B06" && id!="B08") return 2;
    print(formatFloat(run(id,n),"",0,3)+"\n"); return 0;
}
