## Reference data for the optional browser comparison. No save files are used.
extends SceneTree
const Air=preload("res://game/wings.gd")

func view_state(g,s):
	return [s.x, s.y, str(g.bridge(s.z)), s.z & Air.PLAN]

func _initialize():
	var results=[]
	for n in 32:
		var g=Air.new(n)
		var s=g.start
		var path=g.route_from(s)
		var steps=[]
		for action in path:
			var forecast=g.flight(s.z)
			var alternatives=[]
			for d in 5:
				alternatives.append(view_state(g,g.slide(s,d)))
			steps.append([view_state(g,s),forecast.paths,forecast.clipped,forecast.bells,str(forecast.mask),alternatives])
			s=g.slide(s,int(action))
		results.append([path,steps])
	print("FLIGHT_REFERENCE ",JSON.stringify(results))
	quit()
