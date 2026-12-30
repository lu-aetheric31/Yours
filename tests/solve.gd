extends SceneTree
const Ice = preload("res://game/ice.gd")

func _initialize():
	var total := 0
	for i in Ice.BOOK.size():
		for mirror in range(1 if i < 40 else 4):
			var ice = Ice.new(i, mirror)
			var s = ice.start
			var answer = ice.route_from(s)
			if answer.length() != ice.par:
				push_error("Par mismatch for route %d" % i)
				quit(1)
				return
			for d in answer:
				var trace = []
				var after = ice.slide(s, int(d), trace)
				if trace.is_empty() or trace.back()!=after or (after.y & s.y)!=s.y or (after.z & s.z)!=s.z:
					push_error("Broken trace %d" % i)
					quit(1)
					return
				s = after
			if not ice.won(s):
				quit(1)
				return
			total+=1
	print("Optimal solutions traced on %d boards" % total)
	quit(0)
