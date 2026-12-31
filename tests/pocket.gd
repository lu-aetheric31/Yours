extends SceneTree
const Pocket=preload("res://game/pocket.gd")
const Wings=preload("res://game/wings.gd")
var failures=0

# Disable one rule at a time to catch new shortcuts in the campaign.
class FixedPost extends "res://game/pocket.gd":
	func reason(s:Vector3i)->String:
		if layout(s.z)[s.x]/width==post/width: return "No packing the post"
		return super.reason(s)

class SingleUse extends "res://game/pocket.gd":
	func reason(s:Vector3i)->String:
		if s.z!=start.z: return "No reuse"
		return super.reason(s)

func check(ok:bool,desc:String):
	if not ok:
		failures+=1
		push_error(desc)

func required(game,rule):
	var alt=game.route_from(game.start)
	check(alt.is_empty() or alt.length()>game.par,game.title+" bypassed "+rule)

func _initialize():
	var checks=0
	var total=0
	var swaps=0
	var moves=0
	var worst=0
	for n in range(Wings.POCKET_START,Pocket.CHARTS.size()):
		var g=Pocket.new(n)
		var s=g.start
		var begin=Time.get_ticks_usec()
		var path=g.route_from(s)
		worst=maxi(worst,Time.get_ticks_usec()-begin)
		check(path.length()==g.par,g.title+" par")
		total+=path.length()
		var fixed=Pocket.new(n)
		fixed.actions=4
		required(fixed,"swap")
		if n-Wings.POCKET_START not in [0,1,8,9]:
			required(SingleUse.new(n),"reuse")
		if n>=Wings.POCKET_START+10:
			required(FixedPost.new(n),"mailbox")
		if g.mirror:
			var flat=Pocket.new(n)
			flat.mirror=false
			required(flat,"mirror")
		for action in path:
			var order=g.layout(s.z)
			var row=s.x/g.width
			var col=s.x%g.width
			var safe=(g.seams & (1<<row))!=0 and g.cells[order[g.bag*g.width+col]] not in "~#"
			for d in 5:
				var trace=[]
				var v=g.slide(s,d,trace)
				check((v==s and trace.is_empty()) or (v!=s and trace.back()==v),g.title+" trace")
				var seen=s.y
				for step in trace:
					var tile=g.layout(step.z)[step.x]
					check(step.x<g.bag*g.width and g.cells[tile] not in "~#",g.title+" collision")
					seen|=g.letters.get(tile,0)
					check(step.y==seen,g.title+" letter identity")
				if d<4: check(s.z==v.z,g.title+" slide moved a row")
				else:
					check((v!=s)==safe and (g.reason(s)=="")==safe,g.title+" advice")
					if safe:
						check(s.x==v.x and trace.size()==1,g.title+" anchor")
						var after=g.layout(v.z)
						for i in order.size():
							var expected=i
							if i/g.width==row: expected=g.bag*g.width+i%g.width
							if i/g.width==g.bag: expected=row*g.width+(g.width-1-i%g.width if g.mirror else i%g.width)
							check(after[i]==order[expected],g.title+" strip order")
				checks+=1
			if action=="4":
				swaps+=1
				if order[s.x]/g.width==g.post/g.width: moves+=1
			s=g.slide(s,int(action))
		check(g.won(s) and g.layout(s.z)[s.x]==g.post,g.title+" delivery")
	print("Pocket Coast: ",total," moves, ",swaps," swaps, ",moves," mailbox pickups. ",checks," alternatives. Worst search ",worst/1000.0," ms. Failures: ",failures)
	quit(1 if failures else 0)
