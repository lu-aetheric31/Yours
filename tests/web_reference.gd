## Reference data for the optional browser comparison. No save files are used.
extends SceneTree
const Stamps=preload("res://game/stamps.gd")
const Swing=preload("res://game/swing.gd")
const Air=preload("res://game/wings.gd")

func view_state(g,s):
	if g is Swing: return [s.x,s.y,str(g.pivot(s)),g.turn(s)]
	if g is Stamps:
		var mask=0
		for i in g.cells.length():
			if s.z & g.bits[i]: mask|=1<<i
		return [s.x,s.y,str(mask),g.roll(s)]
	return [s.x, s.y, str(g.bridge(s.z)), s.z & Air.PLAN]

func _initialize():
	var results=[]
	for n in Air.CHARTS.size():
		var g
		if n>=Air.SWING_START: g=Swing.new(n)
		elif n>=Air.DRIFT_START: g=Stamps.new(n)
		else: g=Air.new(n)
		var s=g.start
		var path=g.route_from(s)
		var steps=[]
		for action in path:
			var alternatives=[]
			for d in g.actions:
				alternatives.append(view_state(g,g.slide(s,d)))
			if g is Swing:
				steps.append([view_state(g,s),g.takeoffs(s),g.projection(s),g.landing(s),alternatives])
			elif g is Stamps:
				var reach=[]
				for d in 4: reach.append(g.preview(s,d))
				steps.append([view_state(g,s),reach,alternatives])
			else:
				var forecast=g.flight(s.z,s.y)
				steps.append([view_state(g,s),forecast.paths,forecast.clipped,forecast.bells,forecast.lights,forecast.flames,str(forecast.mask),alternatives])
			s=g.slide(s,int(action))
		results.append([path,steps])
	print("FLIGHT_REFERENCE ",JSON.stringify(results))
	quit()
