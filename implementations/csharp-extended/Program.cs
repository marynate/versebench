class Program {
 static long Fib(int n)=>n<2?n:Fib(n-1)+Fib(n-2);
 class Node(int id){public int Id=id;public Node A=null!,B=null!;}
 interface IReceiver{long Apply(int i);}
 class R0:IReceiver{public long Apply(int i)=>i;}
 class R1:IReceiver{public long Apply(int i)=>i+1L;}
 class R2:IReceiver{public long Apply(int i)=>i+2L;}
 class R3:IReceiver{public long Apply(int i)=>i+3L;}
 static long Run(int w,int n){long total=0;
 if(w==9)return Fib(n);
 if(w==10){var a=new Node[n];for(int i=0;i<n;i++)a[i]=new Node(i);for(int i=0;i<n;i++){a[i].A=a[(i+1)%n];a[i].B=a[(i+7)%n];}foreach(var v in a)total+=(long)v.A.Id+v.B.Id;return total;}
 if(w==11){for(int i=0;i<n;i++){var p=$"item:{i%1000}:{i%97}".Split(':');if(p[0]!="item")throw new Exception("tag");total+=int.Parse(p[1])+int.Parse(p[2])+1;}return total;}
 if(w==12){IReceiver[] r=[new R0(),new R1(),new R2(),new R3()];for(int i=0;i<n;i++)total+=r[i%4].Apply(i);return total;}
 if(w==13){var sums=new long[8];var callbacks=new Action<int>[8];for(int k=0;k<8;k++){int j=k;callbacks[k]=i=>sums[j]+=(long)i+j;}for(int i=0;i<n;i++)foreach(var cb in callbacks)cb(i);return sums.Sum();}
 if(w==14){var buckets=new Dictionary<int,List<(int Id,int X,int Y)>>();for(int i=0;i<n;i++){int x=i%256,y=i/256%256,k=x/8*32+y/8;if(!buckets.TryGetValue(k,out var list))buckets[k]=list=new();list.Add((i,x,y));}for(int q=0;q<32;q++){int x=13*q%256,y=29*q%256;for(int bx=Math.Max(0,x-12)/8;bx<=Math.Min(255,x+12)/8;bx++)for(int by=Math.Max(0,y-12)/8;by<=Math.Min(255,y+12)/8;by++)if(buckets.TryGetValue(bx*32+by,out var list))foreach(var p in list){int dx=p.X-x,dy=p.Y-y;if(dx*dx+dy*dy<=144)total+=p.Id+1L;}}return total;}
 if(w==15){var a=new (int E,int S)[n];for(int i=0;i<n;i++)a[i]=(i%101,0);int[] delta=[-1,-3,5];for(int t=0;t<60;t++)for(int i=0;i<n;i++){ref var v=ref a[i];if(v.E<20)v.S=2;else if(v.E>=80)v.S=1;v.E=Math.Clamp(v.E+delta[v.S],0,100);}foreach(var v in a)total+=v.E+101*v.S;return total;}
 if(w==16){var bags=new Dictionary<int,int>[n];long initial=0,after=0;for(int i=0;i<n;i++){bags[i]=new();for(int k=0;k<16;k++){int v=(i+k)%8;bags[i][k]=v;initial+=v;}}for(int r=0;r<32;r++){int k=r%16;for(int i=0;i<n;i++)if(bags[i][k]>0){bags[i][k]--;bags[(i+1)%n][k]++;}}for(int i=0;i<n;i++)foreach(var p in bags[i]){after+=p.Value;total+=(long)p.Value*(1+i%17)*(1+p.Key);}if(after!=initial)throw new Exception("conservation");return total;}
 throw new Exception("workload");}
 static int Main(string[] args){
 if((args.Length!=2&&args.Length!=4)||args[0].Length!=3||args[0][0]!='B'||!int.TryParse(args[0][1..],out int w)||w<9||w>16||args[0]!=$"B{w:00}"||args[1].Length==0||args[1].Any(c=>c<'0'||c>'9')||!int.TryParse(args[1],out int n)||n<1||n>(w==9?24:1000000))return 2;
 if(args.Length==2){Console.WriteLine(Run(w,n));return 0;}
 if(!int.TryParse(args[2],out int warm)||!int.TryParse(args[3],out int samples)||warm<0||warm>10000||samples<1||samples>10000-warm)return 2;
 var records=new (long Ns,long Value)[warm+samples];
 for(int i=0;i<records.Length;i++){long start=System.Diagnostics.Stopwatch.GetTimestamp();long value=Run(w,n);long elapsed=System.Diagnostics.Stopwatch.GetTimestamp()-start;records[i]=((long)((double)elapsed*1e9/System.Diagnostics.Stopwatch.Frequency),value);}
 Console.Write('[');for(int i=0;i<records.Length;i++){if(i>0)Console.Write(',');Console.Write($"[{records[i].Ns},{records[i].Value}]");}Console.WriteLine("]");return 0;
 }
}
