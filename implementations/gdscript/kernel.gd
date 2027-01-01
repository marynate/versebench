extends SceneTree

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
			var value = run(args[0], n)
			records.append([(Time.get_ticks_usec() - start) * 1000, value])
		print(JSON.stringify(records))
	else:
		print(JSON.stringify(run(args[0], n)))
	quit()

func run(workload: String, n: int) -> Variant:
	var total = 0
	match workload:
		"B01":
			for i in range(n):
				if i % 2 == 0:
					total += i
				else:
					total -= i
		"B03":
			var values := []
			for i in range(n):
				values.append(i)
			for i in range(n):
				values[i] = 3 * values[i] + 1
			for value in values:
				total += value
		"B06":
			var entities := []
			for i in range(n):
				entities.append([i / 8.0, -i / 8.0, 0.25, -0.125])
			for tick in range(60):
				for e in entities:
					e[0] += e[2]
					e[1] += e[3]
			total = 0.0
			for e in entities:
				total += e[0] - e[1]
		_:
			quit(2)
			return null
	return total
