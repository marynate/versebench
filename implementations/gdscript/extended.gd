extends SceneTree

class BenchGraphNode extends RefCounted:
	var id:int
	var a:BenchGraphNode
	var b:BenchGraphNode
	func _init(i:int): id=i
class R0:
	func apply(i:int)->int: return i
class R1:
	func apply(i:int)->int: return i+1
class R2:
	func apply(i:int)->int: return i+2
class R3:
	func apply(i:int)->int: return i+3
func fib(n:int)->int:
	if n<2: return n
	return fib(n-1)+fib(n-2)
func graph(n:int)->int:
	var nodes:Array[BenchGraphNode]=[]
	for i in range(n): nodes.append(BenchGraphNode.new(i))
	for i in range(n):
		nodes[i].a=nodes[(i+1)%n]
		nodes[i].b=nodes[(i+7)%n]
	var s:int=0
	for v in nodes: s+=v.a.id+v.b.id
	# RefCounted cannot collect cycles; explicitly release links.
	for v in nodes:
		v.a=null
		v.b=null
	return s
func strings(n:int)->int:
	var s:int=0
	for i in range(n):
		var p=("item:%d:%d" % [i%1000,i%97]).split(":")
		assert(p[0]=="item")
		s+=p[1].to_int()+p[2].to_int()+1
	return s
func dispatch(n:int)->int:
	var r=[R0.new(),R1.new(),R2.new(),R3.new()]
	var s:int=0
	for i in range(n): s+=r[i%4].apply(i)
	return s
func events(n:int)->int:
	var sums:Array[int]=[0,0,0,0,0,0,0,0]
	var callbacks:Array[Callable]=[]
	for k in range(8):
		callbacks.append(func(i:int): sums[k]+=i+k)
	for i in range(n):
		for cb in callbacks: cb.call(i)
	var s:int=0
	for v in sums: s+=v
	return s
@warning_ignore("integer_division")
func spatial(n:int)->int:
	var buckets:Dictionary={}
	for i in range(n):
		var x:int=i%256
		var y:int=(i/256)%256
		var k:int=(x/8)*32+y/8
		if not buckets.has(k): buckets[k]=[]
		buckets[k].append([i,x,y])
	var s:int=0
	for q in range(32):
		var x:int=13*q%256
		var y:int=29*q%256
		for bx in range(maxi(0,x-12)/8,mini(255,x+12)/8+1):
			for by in range(maxi(0,y-12)/8,mini(255,y+12)/8+1):
				for p in buckets.get(bx*32+by,[]):
					var dx:int=p[1]-x
					var dy:int=p[2]-y
					if dx*dx+dy*dy<=144: s+=p[0]+1
	return s
func behavior(n:int)->int:
	var agents:Array=[]
	for i in range(n): agents.append([i%101,0])
	var delta:Array[int]=[-1,-3,5]
	for t in range(60):
		for a in agents:
			if a[0]<20: a[1]=2
			elif a[0]>=80: a[1]=1
			a[0]=clampi(a[0]+delta[a[1]],0,100)
	var s:int=0
	for a in agents: s+=a[0]+101*a[1]
	return s
func quantity(bags:Array)->int:
	var s:int=0
	for b in bags:
		for v in b.values(): s+=v
	return s
func inventory(n:int)->int:
	var bags:Array=[]
	for i in range(n):
		var b:Dictionary={}
		for k in range(16): b[k]=(i+k)%8
		bags.append(b)
	var initial:int=quantity(bags)
	for r in range(32):
		var k:int=r%16
		for i in range(n):
			if bags[i][k]>0:
				bags[i][k]-=1
				bags[(i+1)%n][k]+=1
	if quantity(bags)!=initial: return -1
	var s:int=0
	for i in range(n):
		for k in range(16): s+=bags[i][k]*(1+i%17)*(1+k)
	return s
func _initialize():
	var args=OS.get_cmdline_user_args()
	var kernels={"B09":fib,"B10":graph,"B11":strings,"B12":dispatch,"B13":events,"B14":spatial,"B15":behavior,"B16":inventory}
	if args.size() not in [2,4] or not kernels.has(args[0]) or not args[1].is_valid_int():
		quit(2)
		return
	var n:int=args[1].to_int()
	if n<1 or n>(24 if args[0]=="B09" else 1000000):
		quit(2)
		return
	if args.size()==2:
		print(kernels[args[0]].call(n))
	else:
		if not args[2].is_valid_int() or not args[3].is_valid_int():
			quit(2)
			return
		var warmups:int=args[2].to_int()
		var samples:int=args[3].to_int()
		if warmups<0 or samples<1 or warmups+samples>10000:
			quit(2)
			return
		var records:Array=[]
		for i in range(warmups+samples):
			var start:int=Time.get_ticks_usec()
			var value:int=kernels[args[0]].call(n)
			records.append([(Time.get_ticks_usec()-start)*1000,value])
		print(JSON.stringify(records))
	quit()
