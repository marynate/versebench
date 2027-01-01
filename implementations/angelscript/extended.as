int64 fib(int n){if(n<2)return n;return fib(n-1)+fib(n-2);}
class BenchNode {int id; BenchNode@ a,b;}
interface Receiver {int64 apply(int i);}
class R0:Receiver {int64 apply(int i){return i;}}
class R1:Receiver {int64 apply(int i){return int64(i)+1;}}
class R2:Receiver {int64 apply(int i){return int64(i)+2;}}
class R3:Receiver {int64 apply(int i){return int64(i)+3;}}
funcdef void Callback(int);
class Listener {int id;int64 total=0;void onEvent(int i){total+=int64(i)+id;}}
class Point {int id,x,y;}
class Bucket {array<Point@> points;}
class Agent {int energy,state;}
int64 quantity(array<dictionary@> &in bags){int64 s=0;for(uint i=0;i<bags.length();i++){array<string>@ keys=bags[i].getKeys();for(uint k=0;k<keys.length();k++){int64 v;bags[i].get(keys[k],v);s+=v;}}return s;}
double run(const string &in w,int n){int64 s=0;
 if(w=="B09")return double(fib(n));
 if(w=="B10") {array<BenchNode@> a(n);for(int i=0;i<n;i++){@a[i]=BenchNode();a[i].id=i;}for(int i=0;i<n;i++){@a[i].a=a[(i+1)%n];@a[i].b=a[(i+7)%n];}for(int i=0;i<n;i++)s+=int64(a[i].a.id)+a[i].b.id;}
 else if(w=="B11"){for(int i=0;i<n;i++){string t="item:"+(i%1000)+":"+(i%97);array<string>@ p=t.split(":");if(p.length()!=3||p[0]!="item")return -1;s+=parseInt(p[1])+parseInt(p[2])+1;}}
 else if(w=="B12"){array<Receiver@> a={R0(),R1(),R2(),R3()};for(int i=0;i<n;i++)s+=a[i%4].apply(i);}
 else if(w=="B13"){array<Listener@> a(8);array<Callback@> callbacks(8);for(int k=0;k<8;k++){@a[k]=Listener();a[k].id=k;@callbacks[k]=Callback(a[k].onEvent);}for(int i=0;i<n;i++)for(int k=0;k<8;k++)callbacks[k](i);for(int k=0;k<8;k++)s+=a[k].total;}
 else if(w=="B14"){dictionary buckets;for(int i=0;i<n;i++){Point@ p=Point();p.id=i;p.x=i%256;p.y=(i/256)%256;string key=""+((p.x/8)*32+p.y/8);Bucket@ b;if(!buckets.get(key,@b)){@b=Bucket();buckets.set(key,@b);}b.points.insertLast(p);}for(int q=0;q<32;q++){int x=13*q%256,y=29*q%256;int lx=x<12?0:(x-12)/8,hx=x>243?31:(x+12)/8,ly=y<12?0:(y-12)/8,hy=y>243?31:(y+12)/8;for(int bx=lx;bx<=hx;bx++)for(int by=ly;by<=hy;by++){Bucket@ b;if(buckets.get(""+(bx*32+by),@b)){for(uint j=0;j<b.points.length();j++){Point@ p=b.points[j];int dx=p.x-x,dy=p.y-y;if(dx*dx+dy*dy<=144)s+=int64(p.id)+1;}}}}}
 else if(w=="B15"){array<Agent@> a(n);array<int> delta={-1,-3,5};for(int i=0;i<n;i++){@a[i]=Agent();a[i].energy=i%101;a[i].state=0;}for(int t=0;t<60;t++)for(int i=0;i<n;i++){Agent@ v=a[i];if(v.energy<20)v.state=2;else if(v.energy>=80)v.state=1;int e=v.energy+delta[v.state];v.energy=e<0?0:(e>100?100:e);}for(int i=0;i<n;i++)s+=a[i].energy+101*a[i].state;}
 else if(w=="B16"){array<dictionary@> a(n);for(int i=0;i<n;i++){@a[i]=dictionary();for(int k=0;k<16;k++)a[i].set(""+k,int64((i+k)%8));}int64 initial=quantity(a);for(int r=0;r<32;r++){string k=""+(r%16);for(int i=0;i<n;i++){int64 v;a[i].get(k,v);if(v>0){a[i].set(k,v-1);int j=(i+1)%n;int64 other;a[j].get(k,other);a[j].set(k,other+1);}}}if(quantity(a)!=initial)return -1;for(int i=0;i<n;i++)for(int k=0;k<16;k++){int64 v;a[i].get(""+k,v);s+=v*(1+i%17)*(1+k);}}
 else return -1;return double(s);
}
int main(){array<string>@ args=getCommandLineArgs();if(args.length()!=2)return 2;string w=args[0];int n=int(parseInt(args[1]));if(n<1||n>(w=="B09"?24:1000000))return 2;double v=run(w,n);if(v<0)return 2;print(formatFloat(v,"",0,0)+"\n");return 0;}
