extends SceneTree
@warning_ignore("integer_division")
func push(heap: Array, e: Array) -> void:
	var i := heap.size()
	heap.append(e)
	while i > 0:
		var p := (i-1)/2
		if not less(e,heap[p]): break
		heap[i]=heap[p]
		i=p
	heap[i]=e

func less(a: Array,b: Array) -> bool:
	if a[0]!=b[0]: return a[0]<b[0]
	if a[1]!=b[1]: return a[1]<b[1]
	return a[2]<b[2]

func pop(heap: Array) -> Array:
	var first: Array=heap[0]
	var last: Array=heap.pop_back()
	var i:=0
	while 2*i+1<heap.size():
		var c:=2*i+1
		if c+1<heap.size() and less(heap[c+1],heap[c]): c+=1
		if not less(heap[c],last): break
		heap[i]=heap[c]
		i=c
	if not heap.is_empty(): heap[i]=last
	return first

@warning_ignore("integer_division")
func heuristic(i: int,goal: int,w: int) -> int:
	return absi(i%w-goal%w)+absi(i/w-goal/w)

@warning_ignore("integer_division")
func search(w: int,h: int,blocked: Array,start: int,goal: int) -> int:
	var g: Array[int]=[]
	g.resize(w*h)
	g.fill(-1)
	g[start]=0
	var hs:=heuristic(start,goal,w)
	var heap: Array=[[hs,hs,start,0]]
	while not heap.is_empty():
		var e:=pop(heap)
		var i: int=e[2]
		var cost: int=e[3]
		if g[i]!=cost: continue
		if i==goal: return cost
		var x:=i%w
		var y:=i/w
		for pair in [[i+1,x+1<w],[i+w,y+1<h],[i-1,x>0],[i-w,y>0]]:
			var j: int=pair[0]
			if pair[1] and not blocked[j] and (g[j]<0 or cost+1<g[j]):
				g[j]=cost+1
				var hn:=heuristic(j,goal,w)
				push(heap,[cost+1+hn,hn,j,cost+1])
	return -1

func path(mode: String) -> Array:
	if mode=="edges":
		var empty: Array=[]
		empty.resize(9)
		empty.fill(false)
		var wall:=empty.duplicate()
		for i in [1,4,7]: wall[i]=true
		return [search(3,3,empty,0,0),search(3,3,wall,0,2),search(3,3,empty,0,8)]
	var blocked: Array=[]
	for y in range(128):
		for x in range(128): blocked.append(x%8==4 and y%16!=0)
	var ds: Array=[]
	var total:=0
	for q in range(32):
		var d:=search(128,128,blocked,(7*q%128)*128,((11*q+17)%128)*128+127)
		ds.append(d)
		total+=d
	if mode=="distances":
		ds.append(total)
		return ds
	return [total]

@warning_ignore("integer_division")
func mesh(n: int) -> float:
	var vertices: Array=[]
	var triangles: Array=[]
	for i in range(n): vertices.append([i%256,(i/256)%256,i%17])
	for i in range(1,n-1): triangles.append([0,i,i+1])
	for v in vertices:
		v[0]=2*v[0]+1
		v[1]=v[1]/2.0-2
		v[2]+=3
	var total:=0.0
	for tri in triangles:
		for i in tri:
			var v: Array=vertices[i]
			total+=v[0]+2*v[1]+v[2]
	return total

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	if args.size() not in [2,4]:
		quit(2)
		return
	if args.size()==4:
		if not ((args[0]=="B07" and args[1]=="checksum") or (args[0]=="B08" and args[1].is_valid_int() and int(args[1])>=3 and int(args[1])<=1000000)):
			quit(2)
			return
		var records := []
		for i in range(int(args[2])+int(args[3])):
			var start := Time.get_ticks_usec()
			var value: Variant = path("checksum")[0] if args[0]=="B07" else mesh(int(args[1]))
			records.append([(Time.get_ticks_usec()-start)*1000,value])
		print(JSON.stringify(records))
		quit()
		return
	if args[0]=="B07" and args[1] in ["edges","distances","checksum"]:
		for d in path(args[1]): print(d)
	elif args[0]=="B08" and args[1].is_valid_int() and int(args[1])>=3 and int(args[1])<=1000000:
		print(mesh(int(args[1])))
	else:
		quit(2)
		return
	quit()
