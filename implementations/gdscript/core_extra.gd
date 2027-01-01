extends SceneTree

class Record extends RefCounted:
	var a: int
	var b: int
	var c: int
	var d: int
	func _init(i: int):
		a = i
		b = i+1
		c = i+2
		d = i+3

func f(x: int) -> int:
	return 3*x+1

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() not in [2, 4] or not args[1].is_valid_int():
		quit(2)
		return
	var n := int(args[1])
	if n < 1 or n > 1000000:
		quit(2)
		return
	if args.size() == 4:
		var records := []
		for i in range(int(args[2]) + int(args[3])):
			var start := Time.get_ticks_usec()
			var value := run(args[0], n)
			records.append([(Time.get_ticks_usec() - start) * 1000, value])
		print(JSON.stringify(records))
	else:
		print(JSON.stringify(run(args[0], n)))
	quit()

func run(wid: String, n: int) -> int:
	var total: int = 0
	match wid:
		"B02":
			for i in range(n):
				total += f(i)
		"B04":
			var values := {}
			for i in range(n):
				values[i] = 3*i+1
			for i in range(0,n,2):
				values[i] = i
			for i in range(1,n,2):
				values.erase(i)
			for key in values:
				total += values[key]+1
		"B05":
			for start in range(0,n,1000):
				var batch := []
				for i in range(start,mini(start+1000,n)):
					batch.append(Record.new(i))
				for r in batch:
					total += r.a+r.b+r.c+r.d
				batch.clear()
		_:
			quit(2)
			return 0
	return total
