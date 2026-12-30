extends SceneTree
const Wings = preload("res://game/wings.gd")
var failures=0

func check(ok, message):
	if not ok:
		failures+=1
		push_error(message)

func _initialize():
	var casts=0
	var replacements=0
	var worst=0
	for i in Wings.CHARTS.size():
		var sky=Wings.new(i)
		var s=sky.start
		var begin=Time.get_ticks_usec()
		var path=sky.route_from(s)
		worst=maxi(worst,Time.get_ticks_usec()-begin)
		check(path.length()==sky.par,"Wrong par on "+sky.title)
		check(path.contains("4"),"No flight needed on "+sky.title)
		var crossed=false
		for c in path:
			var trace=[]
			var after=sky.slide(s,int(c),trace)
			check(not trace.is_empty() and trace.back()==after,"Animation diverged")
			check((after.y & s.y)==s.y,"Lost a bell or letter")
			if c=="4":
				casts+=1
				var trip=sky.flight(s.z)
				check(s.x==after.x and sky.strokes(after.z).is_empty(),"A send must stay put and clear the plan")
				check(sky.bridge(after.z)==trip.mask and after.y==(s.y|trip.bells),"Forecast mismatch")
				if sky.bridge(s.z)&~trip.mask: replacements+=1
			else:
				for frame in trace:
					if sky.sea & (1 << frame.x):
						crossed=true
						check(not sky.water(frame.x,frame.z),"Skated through open water")
			s=after
		check(crossed and sky.won(s),"No successful crossing on "+sky.title)
		var grounded=Wings.new(i)
		grounded.actions=4
		check(grounded.route_from(grounded.start).is_empty(),"Can finish without sending on "+sky.title)
		for variant in [0,1]:
			if not sky.cells.contains("+" if variant==0 else "Q"): continue
			var without=Wings.new(i,variant!=0,variant!=1)
			var answer=without.route_from(without.start)
			check(answer.is_empty() or answer.length()>sky.par,"Unused wind or twin on "+sky.title)
	print("Checked %d wing charts, %d launches, %d replacements, longest search %.1f ms, %d failures" % [Wings.CHARTS.size(),casts,replacements,worst*.001,failures])
	quit(1 if failures else 0)
