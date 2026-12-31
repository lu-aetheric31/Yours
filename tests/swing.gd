extends SceneTree
const Swing=preload("res://game/swing.gd")
const Wings=preload("res://game/wings.gd")
var failures=0

func check(ok:bool,message:String):
	if not ok:
		failures+=1
		push_error(message)

func required(game,desc):
	var alt=game.route_from(game.start)
	check(alt.is_empty() or alt.length()>game.par,game.title+" bypassed "+desc)

func _initialize():
	var swings=0
	var sealed=0
	var reactions=0
	var total=0
	for n in range(Wings.SWING_START,Swing.CHARTS.size()):
		var g=Swing.new(n)
		var s=g.start
		var path=g.route_from(s)
		total+=path.length()
		check(path.length()==g.par,g.title+" par")
		var on_foot=Swing.new(n)
		on_foot.actions=4
		required(on_foot,"all swings")
		if n>=Wings.SWING_START+3:
			var fixed=Swing.new(n)
			fixed.traveling=false
			required(fixed,"traveling spool")
		if g.reversing:
			var same=Swing.new(n)
			same.reversing=false
			required(same,"reverse turn")
		check((n>=96)==(not g.seals.is_empty()),g.title+" seal region")
		for c in path:
			var launch=g.landing(s)
			check((launch>=0)==(s.x in g.takeoffs(s)),g.title+" preview")
			check((launch>=0)==g.reason(s).is_empty(),g.title+" advice")
			for d in 5:
				var trace=[]
				var next=g.slide(s,d,trace)
				check((trace.is_empty() and s==next) or (not trace.is_empty() and trace.back()==next),g.title+" motion")
				for step in trace:
					check(not g.blocks(step.x,step.z),g.title+" collision")
				if d<4:
					check(next.z==s.z and (next.y ^ s.y)<(1<<g.letters.size()),g.title+" invalid slide")
				elif launch<0: check(s==next,g.title+" blocked swing")
				else:
					var a=g.point(g.pivot(s))
					var v=g.point(s.x)-a
					var w=g.point(next.x)-a
					check(v.length_squared()==w.length_squared() and v.x*w.x+v.y*w.y==0,g.title+" arc")
					check((v.x*w.y-v.y*w.x)*g.turn(s)>0 and next.x==launch,g.title+" direction")
					check(g.pivot(next)==s.x and (g.turn(s)!=g.turn(next))==g.reversing,g.title+" pivot")
					check(next.y==(s.y | g.letters.get(next.x,0) | g.seals.get(s.x,0)),g.title+" pickup")
				reactions+=1
			if c=="4": swings+=1
			s=g.slide(s,int(c))
		check(g.won(s),g.title+" not delivered")
		sealed+=g.seals.size()
	print("Spool Swing: ",total," moves, ",swings," swings, ",sealed," seals. Checked ",reactions," alternatives, failures: ",failures)
	quit(1 if failures else 0)
