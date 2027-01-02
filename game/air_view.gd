## Shared view state and the charts, overlay and briefing for Paper Wings.
extends "res://game/folds.gd"
const Ice=preload("res://game/ice.gd")
const Wings=preload("res://game/wings.gd")
const Pocket=preload("res://game/pocket.gd")
const Swing=preload("res://game/swing.gd")
const Stamps=preload("res://game/stamps.gd")
const Winter=preload("res://game/winter.gd")
var episode=-1
var aiming=false
var wing_mode=false
var page="menu"
var chapter=0
var clock=0.0
var resting=0.0
var greeting=0.0
var landing_time=0.0
var letters_in_flight=[]
var page_age=0.0
var hits={}
var cursor=0
var pad=false
var book
var sound
var ice
var number=0
var daily=false
var day=""
var inputs=""
var past=[]
var state=Vector3i.ZERO
var trail=[]
var heading=0
var bump=0.0
var step_time=0.0
var facing=false
var hint=-1
var notice=""
var note_time=0
var new_coat=false
var particles=[]
var plates={}

func pocket_mode():
	return wing_mode and chapter>=13

func swing_mode():
	return wing_mode and chapter in [10,11,12]

func chart_pages():
	return (Wings.last_chart(chart_start())-chart_start()+1)/8

func chart_book():
	if episode>=0: return "Story book"
	if pocket_mode(): return "Pocket book"
	if swing_mode(): return "Swing book"
	return "Stamp book" if drift_mode() else "Flight book"

func drift_mode():
	return wing_mode and chapter in [6,7,8,9]

func carbon():
	return wing_mode and chapter in [8,9]

func night_shift():
	return wing_mode and chapter in [4,5]

func chart_start():
	return Wings.chapter_start(chapter*8) if wing_mode else 0

func chart_menu():
	if pocket_mode(): return 11
	if swing_mode(): return 10
	if carbon(): return 9
	return 8 if drift_mode() else (7 if night_shift() else 6)

func flight_name():
	if pocket_mode(): return "Pocket Coast"
	if swing_mode(): return "Spool Swing"
	if carbon(): return "Carbon Copy"
	if drift_mode(): return "Stamp Drift"
	return "Night shift" if night_shift() else "Paper wings"

func local_number():
	if episode>=0: return episode
	return number-chart_start()

func burst(pos,tint,count,strength=1.0):
	if book.prefs[3]: return
	for i in count:
		var v=Vector2(randf_range(-45,45),randf_range(-72,-9))*strength
		particles.append([pos,v,tint,randf_range(.2,.55)])

func update_particles(dt):
	for i in range(particles.size()-1,-1,-1):
		var p=particles[i]
		p[0]+=p[1]*dt
		p[1].y+=125*dt
		p[3]-=dt
		if p[3]<=0: particles.remove_at(i)

func tile_size():
	if pocket_mode(): return 37
	return mini(42,int(240.0/ice.height))

func center(i):
	var s=tile_size()
	if pocket_mode():
		var tile=ice.point(i)
		return Vector2(267+(tile.x-(ice.width-1)*.5)*s,65+tile.y*s+(23 if tile.y==ice.bag else 0))
	return Vector2(267 if wing_mode else 320,172)+Vector2(ice.point(i))*s-Vector2((ice.width-1)*s,(ice.height-1)*s)*.5

func count_mail():
	var count=0
	for bit in ice.letters.values():
		if state.y & bit: count+=1
	return count

func warp_step():
	return trail.size()>0 and ice.cells[state.x]=="O" and ice.cells[trail[0].x]=="O"

func duration():
	if book.prefs[3]: return .022
	if sending() and pocket_mode(): return .54
	if sending() and swing_mode(): return .48+.085*ice.radius(state)
	if sending() and drift_mode(): return .14
	if sending(): return .18+.115*ice.flight(state.z,state.y).length
	return .24 if warp_step() else .082

func arrow(pos,d):
	draw_set_transform(pos,d*PI/2)
	for j in range(-5,6):
		rect(2-abs(j),j-1,6,3,NIGHT)
	for j in range(-5,6):
		rect(3-abs(j),j,4,1,GOLD)
	draw_set_transform(Vector2.ZERO)

func panel(x,y,w,h):
	rect(0,0,640,360,Color(NIGHT,.52))
	slab(x-3,y-3,w+6,h+9,NIGHT,7)
	slab(x-1,y-1,w+2,h+3,Color("4c7ca6"),5)
	slab(x,y,w,h,DEEP,5)
	rect(x+5,y,w-10,1,CYAN)
	for a in [x+11,x+w-12]:
		for b in [y+11,y+h-12]:
			star(a,b,2,BLUE)

func option(id,t,x,y,w,h=23):
	var on=cursor==id
	hits[id]=Rect2(x,y,w,h)
	slab(x,y+2,w,h,NIGHT,3)
	slab(x,y,w,h,GOLD if on else BLUE,3)
	if on: rect(x+3,y,w-6,1,SUN)
	label(t,x+w*.5,y+floor((h-7)*.5),NIGHT if on else SNOW,1,1,2)

func sending():
	return wing_mode and heading>=4 and not trail.is_empty()

# The dotted forecast, time-sliced bridge and final result use the same
# flight paths. Both birds start together, even when one hits the edge.
func air_layer(t):
	var trip=ice.flight(state.z,state.y)
	var s=tile_size()
	var active=sending()
	var preview=not active and trail.is_empty() and page in ["play","replay"] and not ice.won(state)
	var ready=preview and ice.reason(state)==""
	var elapsed=clampf((step_time-.05)/.115,0,trip.length) if active else 0.0
	var previous=ice.bridge(state.z)
	var mask=previous
	var marks=state.y
	if active:
		mask=previous & trip.mask
		for path in trip.paths:
			for j in range(1,mini(int(elapsed)+1,path.size())):
				mask|=ice.sea & (1 << path[j])
				marks|=ice.bells.get(path[j],0)
	# Ocean references make distance readable without a full checkerboard.
	for i in ice.cells.length():
		var bit=1 << i
		var p=center(i)
		if ice.sea & bit:
			if mask & bit:
				paper_tile(p,s,ready and not (trip.mask & bit))
				search_stamp(p.x-10,p.y+10)
			elif active and previous & bit and step_time<.24 and not book.prefs[3]:
				var u=step_time/.24
				draw_set_transform(p+Vector2(sin(u*PI)*6,-u*20),u*.75,Vector2.ONE*(1.0-u))
				paper_tile(Vector2.ZERO,s)
				draw_set_transform(Vector2.ZERO)
			else:
				rect(p.x-1,p.y-1,3,3,Color(CYAN,.45))
				for dx in [-1,1]:
					for dy in [-1,1]:
						rect(p.x+dx*(s*.5-4),p.y+dy*(s*.5-4),2,2,Color(CYAN,.36))
		elif i in ice.perches:
			roost(p,i==ice.perches.back() and ice.perches.size()>1)
	for k in trip.paths.size():
		var path=trip.paths[k]
		var base=VIOLET if k else FOAM
		if preview or active:
			for j in range(1,path.size()):
				var hot=ice.goals and trip.flames[k][j-1]
				var accent=GOLD if hot else base
				var a=center(path[j-1])
				var b=center(path[j])
				var d=(b-a).normalized()
				var offset=Vector2(3,3) if k else Vector2(-3,-3)
				for n in range(2,s,8):
					var pos=a+offset+d*n
					if active and j<=elapsed: continue
					rect(pos.x-2,pos.y-2,5,5,Color(NIGHT,.8))
					rect(pos.x-1,pos.y-1,3,3,accent if ice.full(state.z) else FADE)
					if hot and ice.full(state.z): star(pos.x,pos.y,2,SUN)
				if (j in trip.marks[k] or j==path.size()-1) and j>elapsed:
					var tip=b-d*11+offset
					draw_set_transform(tip.round(),d.angle())
					facet([-4,-6,4,0,-4,6],NIGHT)
					facet([-3,-4,2,0,-3,4],accent)
					draw_set_transform(Vector2.ZERO)
	for i in ice.lanterns:
		var p=center(i)
		var lamp=ice.lanterns[i]
		var lit=not lamp or (state.y & lamp)
		if active and not lit:
			for k in trip.paths.size():
				var path=trip.paths[k]
				for j in range(1,mini(int(elapsed)+1,path.size())):
					if path[j]==i and trip.flames[k][j-1]: lit=true
		var shifted=mask & (1<<i)
		lantern(p+Vector2(0,-4 if shifted else 0),lit,.78 if shifted else 1.0)
		if ready and (trip.lights & lamp):
			star(p.x+11,p.y-12,4,GOLD)
			star(p.x+11,p.y-12,2,SNOW)
		if lit and not book.prefs[3]:
			star(p.x+sin(t*4+i)*4,p.y-14-fmod(t*9+i,9),1,SUN)
	for i in ice.bells:
		var p=center(i)
		if marks & ice.bells[i] and mask & (1<<i):
			star(p.x+10,p.y-10,3,PETROL)
		else:
			buoy(p,marks & ice.bells[i])
			if ready and trip.bells & ice.bells[i] and not marks & ice.bells[i]:
				star(p.x+10,p.y-10,3,SUN)
	for i in ice.cells.length():
		if ice.cells[i]=="+":
			var p=center(i)
			if mask & (1<<i): p+=Vector2(0,-5)
			spinner(p,t)
	for k in trip.paths.size():
		var path=trip.paths[k]
		var p=center(path[0])
		var left=k==1
		var tilt=0.0
		if active:
			var at=mini(int(elapsed),path.size()-1)
			var a=center(path[at])
			var b=center(path[mini(at+1,path.size()-1)])
			p=a.lerp(b,fmod(elapsed,1.0))
			if b.x!=a.x: left=b.x<a.x
			tilt=signf(b.y-a.y)*(.45 if not left else -.45)
			p.y-=14+sin(PI*step_time/duration())*7
			star(p.x-10,p.y+7,2,SUN)
			if ice.goals and trip.flames[k][at]:
				slab(p.x-6,p.y+3,13,12,Color(GOLD,.4),4)
				star(p.x,p.y+9,5,GOLD)
				star(p.x,p.y+9,3,SNOW)
		else:
			p.y-=7+roundf(sin(t*2.9)*2)
			if state.x==path[0]: p+=Vector2(0,-24)
		glider(p,1.13 if active else 1.0,t*(2.5 if active else 1.0),left,tilt)

func flight_plan():
	var strokes=ice.strokes(state.z)
	var trip=ice.flight(state.z,state.y)
	var ready=ice.reason(state)=="" and trail.is_empty()
	var x=484
	var y=61
	var w=140
	slab(x-2,y-2,w+4,221,NIGHT,4)
	slab(x,y,w,215,PAGE,3)
	for j in 13:
		rect(x+6+j*10,y+4,6,3,RASPBERRY if j%2 else PETROL)
	label("Flight plan",x+70,y+16,DEEP,1,1,2)
	if ice.slots==1:
		label("Last slide",x+70,y+45,PETROL,1,1)
		label("Tiles",x+110,y+100,PETROL,1,1)
	for j in ice.slots:
		var yy=y+36+30*j+(3-ice.slots)*15
		var filled=j<strokes.size()
		slab(x+10,yy,120,25,PETROL if filled else Color("dfd5b9"),2)
		label(str(j+1),x+18,yy+9,FOAM if filled else BLUE)
		if filled:
			var step=strokes[j]
			arrow(Vector2(x+42,yy+12),step.x)
			label(["East","South","West","North"][step.x],x+58,yy+9,SNOW)
			label(str(step.y),x+111,yy+6,SUN,2,1)
		else:
			label("Slide",x+71,yy+9,BLUE,1,1,2)
	for j in 16: rect(x+7+j*8,y+126,4,1,Color("b79d81"))
	if ice.goals:
		var n=0
		var total=0
		for bit in ice.lanterns.values():
			if bit:
				total+=1
				if state.y & bit: n+=1
		lantern(Vector2(x+23,y+145),n==total,.76)
		if ice.bells:
			label("%d/%d"%[n,total],x+40,y+141,DEEP)
			var rung=bool(state.y & ice.bells.values()[0])
			buoy(Vector2(x+83,y+145),rung)
			label("1/1" if rung else "0/1",x+104,y+141,DEEP)
		else: label("Lamps  %d/%d"%[n,total],x+44,y+141,DEEP)
	elif ice.bells:
		var n=0
		for bit in ice.bells.values():
			if state.y & bit: n+=1
		buoy(Vector2(x+25,y+145),n==ice.bells.size())
		label("Bells  %d/%d"%[n,ice.bells.size()],x+46,y+141,DEEP)
	else:
		blit(sprites.mail,x+15,y+139)
		label("Paper bridge",x+42,y+141,DEEP)
	slab(x+9,y+164,122,28,NIGHT,3)
	var shade=GOLD if hint==4 else (FOAM if ready else Color("c4c6c6"))
	slab(x+9,y+162,122,27,shade,3)
	var action="A   Send" if pad else "Space  Send"
	if page=="replay": action="Replay"
	else: hits[5]=Rect2(x+5,y+158,130,37)
	label("Flying..." if sending() else action,x+70,y+172,NIGHT,1,1,2)
	var foot="Ready" if ready else "Keep sliding"
	if trip.clipped and ready: foot="Stops at edge"
	if ready and trip.lights: foot="Spark delivery"
	if ice.sea & (1<<state.x): foot="Find solid ice"
	if sending(): foot="Air mail"
	if ice.won(state): foot="Delivered!"
	label(foot,x+70,y+199,PETROL,1,1)

func wing_tip():
	var lesson=number if episode<0 else -1
	if episode>=0 and inputs.is_empty(): return Winter.SCENES[episode][3]
	if episode==0 and inputs=="0": return "Press A to send the bird." if pad else "Press Space or click Send to unfold the bridge."
	if episode==0 and inputs=="04": return "Skate right over your paper bridge to the red mailbox."
	if ice.won(state): return "Delivered!"
	if night_shift():
		if sending(): return "A spark lights the first dark lantern it reaches."
		if lesson==32:
			if inputs=="": return "Slide right. Your bird will copy the trip from its green perch."
			if inputs=="0": return "Send the bird. Gold dots show the spark moving between lanterns."
			if state.y==ice.all_mail: return "Lantern lit! Skate right across the bridge to deliver the mail."
		if lesson==34 and inputs=="04": return "One spark per bird. Skate right, then send again to light the last lamp."
		if ice.sea & (1<<state.x): return "Skate onto solid ice to fly again. Your lamps will stay lit."
		if state.y==ice.all_mail: return "All lights on. Deliver the mail to the red mailbox."
		if (state.y & ice.goals)==ice.goals and ice.bells and not (state.y & ice.bells.values()[0]):
			return "Lanterns lit. Fly across the supper bell."
		if (state.y & ice.goals)==ice.goals: return "Lanterns lit. Pick up the remaining letters."
		if lesson==40: return "Purple mirrors green. Each can take a spark from the same lantern."
		if lesson==37: return "The pinwheel turns the rest of the flight clockwise."
		if ice.reason(state)=="" and ice.flight(state.z,state.y).lights:
			return "Gold dots carry a spark. A star marks the lantern about to light."
		if state.y & ice.goals: return "Your new lights can supply sparks on the next flight."
		return "Fly over a lit lantern first, then a dark one. Watch the gold dots."
	if sending():
		if ice.perches.size()==2: return "Two birds fold one bridge from your slides."
		return "The bird folds a bridge from your slides."
	if lesson==0:
		if inputs=="": return "Slide right to collect the letter and record two tiles."
		if inputs=="0": return "Press A to send the bird." if pad else "Press Space or click Send to unfold the bridge."
		if ice.bridge(state.z): return "Skate right across the paper bridge to deliver the mail."
	if lesson==1 and not ice.bridge(state.z): return "The bird starts at its green perch, wherever you skate."
	if lesson==2 and not ice.bridge(state.z):
		if inputs=="": return "Fill both slots. Try right, then up. The bird copies both."
		if inputs=="0": return "Skate up to the green perch to record your second slide."
		if inputs=="03": return "Send the bird. It will fly two tiles east, then two north."
		return "Keep sliding to change the plan. Only the last two slides count."
	if ice.sea & (1<<state.x): return "You can skate on paper. Send again from solid ice."
	if ice.reason(state)=="" and ice.bridge(state.z) & ~ice.flight(state.z,state.y).mask:
		return "A new flight lifts the old bridge. Red crosses mark lost tiles."
	if state.y==ice.all_mail and ice.bridge(state.z): return "Mail ready. Find a way to the red mailbox."
	if lesson==8: return "Fly over the gold bell to ring it. Then deliver your letter."
	if lesson==16: return "The pink pinwheel turns the rest of the flight clockwise."
	if lesson==24: return "Two birds. The purple perch swaps left and right."
	if ice.bridge(state.z): return "You can send again. Each new flight replaces the last bridge."
	if ice.slots==3: return "Your last three slides become one flight. Watch the dots."
	return "The bird copies each slide in order. Fly across water to make a bridge."

func letterhead(title,subtitle):
	rect(0,0,640,360,Color(NIGHT,.36))
	slab(99,32,442,299,NIGHT,6)
	slab(102,35,436,288,PAGE,5)
	for j in 34:
		for y in [41,313]: rect(112+j*12.6,y,8,4,RASPBERRY if j%2 else PETROL)
	label(subtitle,320,59,PETROL,1,1,2)
	label(title,320,79,NIGHT,2,1)

func briefing(t):
	var titles=["A bird made of mail","Wake the bells","A twist in the wind","The other wing","A spark in the fog","Lantern relay","A roll of whales","Brass tacks","One stamp, two prints","Orchid ink","A spool of twine","Back and forth","Leave your mark","A coast in your bag","A moving address","Inside out"]
	var lines=[
		["Slide to record a direction and distance.","Send the bird from its green perch. It copies","your slides, folding water into a paper bridge.","Skate over the bridge and deliver the mail."],
		["Nell can't see the post through the fog.","Fly over each gold bell to ring it.","A bell stays rung even if its bridge is gone.","Collect all the letters and reach the mailbox."],
		["The pinwheels turn a bird to its right.","The rest of its flight turns with it, even","in the middle of a slide. Follow the dots","to see exactly where it will land."],
		["Two birds share your flight plan.","The purple bird swaps left and right.","Both fly at once. One can ring a bell","while its twin builds your way across."],
		["The fishing boats have lost the shore.","Skate a path, then send your paper bird.","Fly over a lit lamp to take a spark.","Carry it to a dark one to light the way."],
		["The purple bird mirrors east and west.","Each bird can carry one spark at a time.","A lamp you light becomes a new source","on your next flight. Bring the fleet home."],
		["Skate off a whale stamp to peel it up.","Press Space or A, then choose a direction","to unroll your stamps across open water.","Cross the strip to collect the stamps again."],
		["A brass post keeps the stamp you put on it.","Cover every post and deliver the letters.","Skating onto a covered post stops you.","Save enough stamps to make it back."],
		["Skate off a whale stamp to collect it.","Press Space or A, then pick a direction.","Aim for a diamond to print on BOTH diamonds.","Skate off both to get your stamp back."],
		["The print shop has a second ink.","Diamonds print diamonds. Flowers print flowers.","Each pair borrows one stamp until you leave","both prints. Try printing two pairs at once."],
		["Line up in the same row or column as the spool.","Press Space or A to swing a quarter turn.","The spool rolls to the spot you jumped from.","Collect the letters and reach the mailbox."],
		["The spool now reverses after each swing.","Gold turns clockwise. Blue turns the other way.","Watch the dotted arc before you take off.","The spool still rolls back to your launch tile."],
		["Those red seals need the weight of a spool.","Start a swing on each one to press it flat.","A green check means the seal is done.","Press every seal and deliver the letters."],
		["The bottom strip is in your mailbag.","Stand on a row with a zip. Press Space or A","to swap it with the strip in your bag.","You stay put. Keep ice under your skates!"],
		["The mailbox is packed in your bag.","Swap it onto the ice to deliver the mail.","Letters and docks move with their strips too.","Try bringing the mailbox right to your feet."],
		["Your bag now flips each row you pack.","The left end comes out on the right.","The bottom strip shows what you will get.","Swap twice to turn a row around."]
	]
	letterhead(titles[chapter],flight_name()+"   /   %02d   %s"%[chapter-chart_start()/8+1,Wings.REGIONS[chapter]])
	if pocket_mode():
		bird(223,155,1.55,t)
		satchel(Vector2(317,140),1.48,-.08)
		arrow(Vector2(266,138),2)
		arrow(Vector2(368,138),0)
		for i in 3:
			var x=390+23*i
			slab(x-1,127,24,26,NIGHT)
			slab(x,128,22,22,Color("93deed"))
			rect(x+1,129,20,3,SNOW)
		if chapter>=14: blit(sprites.box,399,111,1.35)
		else: blit(sprites.mail,399,123,1.7)
	elif swing_mode():
		for j in 25: rect(235+3*j,140,3,3,RASPBERRY if j%4<2 else PETROL)
		bird(226,155,1.55,t)
		spool(Vector2(319,139),false,1.46)
		if chapter==12: wax_seal(Vector2(410,140),false,1.28)
		elif chapter==11: spool(Vector2(410,140),true,1.35)
		else: blit(sprites.mail,394,129,2)
		for i in 9: rect(343+i*5,136-11*sin(i*.32),3,3,PETROL)
		arrow(Vector2(388,133),0)
	elif carbon():
		postage(Vector2(214,137),.95,-.12)
		arrow(Vector2(257,137),0)
		for i in 2:
			ink_pad(Vector2(306+85*i,137+sin(t*2+i)*2),chapter==9,1,1.05,(i-.5)*.2)
		label("+",348,130,PETROL,2,1)
	elif drift_mode():
		for i in 3: postage(Vector2(265+i*55,137),1.05,sin(t*2+i)*.09)
		if chapter==7: tack(Vector2(375,137),true)
		arrow(Vector2(217,137),0)
		arrow(Vector2(423,137),0)
	else:
		for j in 4: paper_tile(Vector2(260+j*40,148),34)
		if chapter==1: buoy(Vector2(340,142),false)
		if chapter==2: spinner(Vector2(340,142),t)
		if chapter>=4:
			lantern(Vector2(300,140),true)
			lantern(Vector2(380,140),false)
			for j in 4: star(317+j*14,137,2,GOLD)
		if chapter in [3,5]: glider(Vector2(407,126),1.85,t,true)
		glider(Vector2(235+round(sin(t*1.5)*18),120+round(cos(t*2)*4)),2,t)
	for j in 4: label(lines[chapter][j],320,181+j*18,DEEP,1,1,2)
	option(0,"Start route" if pocket_mode() or swing_mode() or drift_mode() else "Take flight",141,267,174,28)
	option(1,chart_book(),325,267,174,28)

func instructions():
	panel(83,22,474,313)
	title_text(flight_name() if pocket_mode() or swing_mode() or drift_mode() else "Flight school",320,45,SNOW,2,1)
	var tips=[
		["Record","The plan keeps your most recent slides."],
		["Send","A or click Send. Start from solid ice." if pad else "Space or click Send. Start from solid ice."],
		["Perches","Birds start here. Perches stop your slide."],
		["Dots","Flight preview. Birds stop at the chart edge."],
		["Paper","A new bridge replaces the last. Watch for X."],
		["Bells","Fly over each one. It stays rung."],
		["Wind","Pinwheels turn the remaining path clockwise."],
		["Twins","Purple swaps east and west. Both fly at once."],
		["Gold","Each slide and each send counts as one move."]]
	if pocket_mode():
		tips=[
			["Bag","The bottom strip is in your mailbag."],
			["Zips","Stand on a row marked with a zip tab."],
			["Swap","Space, A or click Swap to trade strips."],
			["Stay","You keep the same spot when you swap."],
			["Water","Keep a solid tile under your skates."],
			["Mail","Pick up letters on ice or swap one in."],
			["Box","Pack the mailbox and put it on a zip row."],
			["Flip","In Purl Inlet, packed rows turn around."],
			["Gold","Each slide and swap counts as one move."]]
	elif swing_mode():
		tips=[
			["Line up","Share a row or column with the spool."],
			["Gaps","Twine reaches across water and rocks."],
			["Dots","Mint marks show possible launch tiles."],
			["Swing","Space, A or tap Swing to turn 90 degrees."],
			["Land","Stop on the ring. No pickups in midair."],
			["Spool","It moves to your launch tile and blocks it."],
			["Turns","Gold turns clockwise. Blue turns back."],
			["Wax","Swing FROM each red seal to press it."],
			["Gold","Each slide and each swing counts once."]]
	elif carbon():
		tips=[
			["Peel","Leave a whale stamp to add it to your roll."],
			["Unroll","Space or A then a direction, or tap an arrow."],
			["Print","One stamp covers both matching pads."],
			["Pairs","Flowers and diamonds use separate stamps."],
			["Cross","A white stamp border means you can skate."],
			["Slash","This pad waits for its twin to peel."],
			["Refund","Leave both prints to get the stamp back."],
			["Posts","Brass posts keep a stamp and stop you."],
			["Turns","You can unroll again from a stamp."]]
	elif drift_mode():
		tips=[
			["Peel","Leave a whale stamp to add it to your roll."],
			["Aim","Space or A, then point toward open water."],
			["Unroll","Tap a ticket arrow to lay a strip directly."],
			["Reach","Fill the gap or use up your roll."],
			["Cancel","Press Space or A again. It costs no moves."],
			["Reuse","Cross a strip to peel it up behind you."],
			["Turn","Unroll from a stamp to turn at sea."],
			["Posts","Each post keeps a stamp and stops your slide."],
			["Gold","One slide or one strip costs one move."]]
	elif night_shift():
		tips[5]=["Lamps","Fly from a lit lamp to a dark one."]
		tips[8]=["Sparks","New lamps supply sparks on later flights."]
	for i in tips.size():
		var y=78+i*23
		if i%2==0: slab(100,y-6,440,19,NIGHT)
		label(tips[i][0],111,y,FOAM)
		label(tips[i][1],188,y,SNOW)
	option(0,"Back",235,295,170)

func flights():
	panel(80,34,480,292)
	label(chart_book()+"   /   "+flight_name(),320,52,CYAN,1,1,2)
	title_text(Wings.REGIONS[chapter],320,73,SNOW,2,1)
	option(9,"<",108,67,33)
	option(10,">",499,67,33)
	var count=chart_pages()
	var offset=chart_start()
	for i in count: rect(323-count*7+i*14,99,9,3,GOLD if chapter-offset/8==i else BLUE)
	for j in 8:
		var idx=chapter*8+j
		var x=107+(j%4)*109
		var y=114+(j/4)*56
		var locked=idx>book.wing_unlocked(chart_start())
		hits[j]=Rect2(x,y,99,45)
		slab(x-2,y-2,103,50,GOLD if cursor==j else NIGHT,4)
		slab(x,y,99,45,DEEP if locked else BLUE,3)
		label("%02d"%(idx-offset+1),x+49,y+8,FADE if locked else SNOW,2,1)
		if locked: label("Sealed",x+49,y+29,FADE,1,1)
		elif book.wing_best[idx]:
			if book.wing_best[idx]<=Wings.CHARTS[idx][2]: blit(sprites.stamp,x+43,y+26)
			else: blit(sprites.mail,x+41,y+27)
		else: label("Next",x+49,y+29,FOAM,1,1)
	if cursor<8:
		var idx=chapter*8+cursor
		var line=Wings.CHARTS[idx][0]+"  /  Par "+str(Wings.CHARTS[idx][2])
		if book.wing_best[idx]: line+="  /  Best "+str(book.wing_best[idx])
		if idx>book.wing_unlocked(chart_start()): line="Finish route %02d to open this letter."%(idx-offset)
		label(line,320,231,SUN,1,1)
	option(8,"Main menu",108,259,124)
	if book.wing_best[chapter*8+7]: option(11,"Read reply",242,259,124)
	blit(sprites.stamp,393,265)
	label("%02d / %02d"%[book.wing_gold(chart_start()),count*8],420,268,GOLD)
	label(("LB / RB" if pad else "Q / E")+"  Change coast",320,300,PALE,1,1)

func wing_receipt():
	panel(155,54,330,265)
	var perfect=inputs.length()<=ice.par
	if pocket_mode(): satchel(Vector2(320,98),1.7,-.12)
	elif swing_mode(): spool(Vector2(320,98),ice.turn(state)<0,1.7,-.14)
	elif carbon():
		ink_pad(Vector2(301,99),chapter==9,1,1.15,-.14)
		ink_pad(Vector2(339,99),chapter==9,1,1.15,.14)
	elif drift_mode(): postage(Vector2(320,99),1.45,-.12)
	else: glider(Vector2(320,103),2.4,clock if not book.prefs[3] else 0)
	title_text("Gold stamp!" if perfect else "Delivered!",320,137,GOLD if perfect else SNOW,2,1)
	label("Moves %d   /   Par %d   /   Best %d"%[inputs.length(),ice.par,book.winter_best[episode] if episode>=0 else book.wing_best[number]],320,166,PALE,1,1)
	var launches=inputs.count("4")+inputs.count("5")+inputs.count("6")+inputs.count("7")
	var line="%d slides   /   %d flight%s"%[inputs.length()-launches,launches,"s" if launches!=1 else ""]
	if pocket_mode(): line=line.replace("flight","swap")
	elif swing_mode(): line=line.replace("flight","swing")
	elif drift_mode(): line=line.replace("flight","strip")
	label("New color in Settings!" if new_coat else line,320,184,SUN,1,1)
	var next="Open last letter" if episode==Winter.ROUTES.size()-1 else "Next chapter"
	option(0,next if episode>=0 else "Read reply" if number%8==7 else ("Next route" if pocket_mode() or swing_mode() or drift_mode() else "Next flight"),189,207,262,27)
	option(1,"Retry",189,246,123,26)
	option(2,chart_book(),324,246,127,26)
	option(3,"Watch replay",189,280,262,24)

func wing_letter():
	var mail=[
		["A crease in the sea","I sent a blank sheet to the island school.","By lunchtime the children had folded it","into a footpath. Everyone came home","with dry socks and very wet homework.","Nell"],
		["Supper bells","The second bell rang while I was chopping","onions. I set out another bowl. I had to","borrow six more before the birds stopped","coming. Bring a spoon next time.","Kit"],
		["A sailor's knot","I tied a ribbon to the wheel so you could","see the wind change. It came back to me","folded into the shape of my ship.","I have put it under glass.","Bo"],
		["Return address","Two birds arrived at opposite windows.","Each brought half a map. Fold them together","and the creases spell out your own address.","Come home. We've saved you a seat.","The whole coast"],
		["At the rail","I watched the lights come on one by one.","The crew cheered at the fourth. I asked","why that one. They said it was the first","light they could see from home.","Bo"],
		["The long table","We counted every boat into the harbour.","Then a paper bird landed in the butter.","We made room for one more. Hurry home","before it tries to fold the pancakes.","Kit and the night crew"],
		["Small migration","I drew a whale on each stamp so the mail","could swim. This morning I saw a whole","pod of them coming up the harbour wall","on the heels of a very small penguin.","Pip, the printmaker"],
		["Places to stay","I found the whales you left on the posts.","I marked each one on my chart. Now when","the fog comes in, I can steer home by","following the little red whales.","Bo, aboard the Petrel"],
		["The spare invitation","I printed one invitation to supper.","The second appeared in my sister's kitchen","across the bay. We both went to set the","table and met halfway with the same soup.","Pip, the printmaker"],
		["Pressed flowers","My sister sent a flower through the press.","I left mine on the sill all winter.","This morning she picked hers up, and mine","came loose. Is that how spring starts?","Pip, with ink on both flippers"],
		["A little further","I tied that spool to the pier to dry the","nets. When it came back, the nets were","dry, the pier was in the next bay and you","had delivered all the post. Keep it.","Nell, keeper of the traveling pier"],
		["Taking turns","We tried to wind your twine by hand.","Every other turn it came undone. Now I","hold one end and my brother holds the","other. We have to dance to make it work.","Moss, from the ropewalk"],
		["The seal of the sea","I held your letter to the light. Each","little seal has a print of the spool in it.","I can trace your whole way home with","the tip of one flipper. Nearly here.","Pip, waiting on the pier"],
		["A pinch of salt","I found a little pool of seawater in","the lining when I mended your mailbag.","There was a shrimp in it. I have sewn","a smaller pocket for him.","Mina, the tailor"],
		["Forwarding address","Our mailbox turned up by the bakery.","Every morning I have to pass the warm","rolls to get my paper. Please leave it","right where it is.","Kit, with crumbs"],
		["One last stitch","I sewed a star on the left of your bag.","It came back on the right. I sewed","another on the left, and now you have","a pair of eyes. The shrimp is delighted.","Mina and her assistant"]
	][chapter]
	letterhead(mail[0],"Reply from "+Wings.REGIONS[chapter])
	for i in 4: label(mail[i+1],320,127+21*i,DEEP,1,1,2)
	label("- "+mail[5],487,222,PETROL,1,2,2)
	var action="Journey complete" if number==Wings.last_chart(chart_start()) else "Next coast"
	option(0,"Back to book" if page=="reread" else action,225,267,190,28)

func search_stamp(x,y):
	var mark=book.replies[1]
	if episode<4 or mark<0: return
	var pattern=Winter.MARKS[mark]
	for j in pattern.size():
		for k in pattern[j].length():
			var ch=pattern[j][k]
			if ch!=" ": rect(x+k-5,y+j-4,1,1,NIGHT if ch=="." else Color("dd8225") if mark else RASPBERRY)
