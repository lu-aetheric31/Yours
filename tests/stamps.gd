extends SceneTree
const Stamps=preload("res://game/stamps.gd")
const Wings=preload("res://game/wings.gd")
var failures=0

func check(ok,message):
	if not ok:
		failures+=1
		push_error(message)

func _initialize():
	var turns=0
	var prints=0
	var pins=0
	var alternatives=0
	var worst=0
	for i in range(Wings.DRIFT_START,Stamps.CHARTS.size()):
		var g=Stamps.new(i)
		var s=g.start
		var begin=Time.get_ticks_usec()
		var path=g.route_from(s)
		worst=maxi(worst,Time.get_ticks_usec()-begin)
		check(path.length()==g.par,g.title+" par mismatch")
		check(g.roll(s)==0 and not g.can_print(s),g.title+" initial stamps")
		for c in path:
			for d in 8:
				var t=[]
				var n=g.slide(s,d,t)
				check((t.is_empty() and n==s) or (not t.is_empty() and t.back()==n),g.title+" trace")
				check(n.z & s.z & g.pins == s.z & g.pins,g.title+" lost pin")
				check(g.roll(n)>=0 and g.roll(n)<=g.stock and not g.water(n.x,n.z),g.title+" supply")
				if d>=4:
					var preview=g.preview(s,d-4)
					check(n.x==s.x and t.size()==preview.size(),g.title+" preview length")
					for j in t.size():
						check(t[j].z & g.bits[preview[j]],g.title+" preview tile")
						check(g.roll(t[j])==g.roll(s)-j-1,g.title+" print cost")
				alternatives+=1
			if int(c)>=4: prints+=1
			s=g.slide(s,int(c))
		check(g.won(s),g.title+" unsolved")
		pins+=g.count(s.z & g.pins)
		var grounded=Stamps.new(i)
		grounded.actions=4
		check(not grounded.route_from(grounded.start),g.title+" free crossing")
		var dry=Stamps.new(i,false)
		var from_land=dry.route_from(dry.start)
		if not from_land or from_land.length()>g.par: turns+=1
	check(turns>=8,"Too few routes require printing from the water")
	print("Stamp Drift: ",prints," strips, ",pins," pins, ",turns," routes require mid-water printing at par. Checked ",alternatives," actions, worst search ",worst*.001," ms. Failures: ",failures)
	quit(1 if failures else 0)
