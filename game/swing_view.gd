## The preview and motion share the same pivot, radius and signed quarter turn.
extends "res://game/stamp_view.gd"

func swing_progress():
	return 1.0 if book.prefs[3] else clampf(step_time/duration(),0,1)

func swing_courier():
	var anchor=center(ice.pivot(state))
	var offset=center(state.x)-anchor
	var u=smoothstep(0,.79,swing_progress())
	return anchor+offset.rotated(ice.turn(state)*u*PI*.5)

func twine(a,b):
	var length=a.distance_to(b)
	var count=maxi(1,ceil(length*.5))
	for j in count:
		var p=a.lerp(b,float(j)/count)
		rect(p.x-2,p.y-2,5,5,NIGHT)
	for j in count:
		var p=a.lerp(b,float(j)/count)
		rect(p.x-1,p.y-1,3,3,SNOW if j%5<3 else CORAL)

func swing_ring(p,tint):
	for i in 28:
		var a=TAU*i/28
		var q=p+Vector2(cos(a),sin(a))*17
		rect(q.x-2,q.y-2,5,5,NIGHT)
		rect(q.x-1,q.y-1,3,3,tint)

func swing_layer(t):
	var origin=center(state.x)
	var pivot=ice.pivot(state)
	var anchor=center(pivot)
	var dest=ice.landing(state)
	var blue=ice.turn(state)<0
	var ink=CYAN if blue else GOLD
	var scale_factor=tile_size()/42.0
	for i in ice.seals:
		if i==pivot: continue
		var under=i==state.x
		wax_seal(center(i)+(Vector2(12,9) if under else Vector2.ZERO),state.y & ice.seals[i],.55 if under else 1.0)
	if sending():
		var settle=smoothstep(.78,1,swing_progress())
		var reel=anchor.lerp(origin,settle)
		reel.y-=sin(PI*settle)*8
		if settle<.96: twine(anchor,swing_courier().lerp(anchor,settle))
		spool(reel,blue if settle<.85 or not ice.reversing else not blue,scale_factor,settle*TAU*ice.turn(state))
		return
	if trail.is_empty() and page in ["play","replay"] and not ice.won(state):
		for i in ice.takeoffs(state):
			if i==state.x or i==dest: continue
			var m=center(i)+Vector2(-13,12)
			slab(m.x-4,m.y-4,9,9,NIGHT,2)
			rect(m.x-2,m.y-2,5,5,FOAM)
			rect(m.x-1,m.y-1,2,2,SNOW)
		if dest>=0:
			twine(anchor,origin)
			var delta=origin-anchor
			var count=ice.radius(state)*7
			for j in range(2,count-2):
				var u=(j+fmod(t*2.8,1))/count
				var p=anchor+delta.rotated(u*PI*.5*ice.turn(state))
				rect(p.x-2,p.y-2,5,5,NIGHT)
				rect(p.x-1,p.y-1,3,3,ink if j%3 else SNOW)
			swing_ring(center(dest),FOAM if hint==4 else ink)
		elif ice.projection(state)>=0:
			var stop=center(ice.projection(state))
			for side in [-1,1]:
				for j in range(-9,10):
					rect(stop.x+j-2,stop.y+side*j-2,5,5,NIGHT)
					rect(stop.x+j-1,stop.y+side*j-1,3,3,CORAL)
	spool(anchor,blue,scale_factor)
	if pivot in ice.seals: wax_seal(anchor+Vector2(12,10),true,.58)
	if pivot==ice.post: blit(sprites.box,anchor.x+5,anchor.y-1,.72)

func swing_card():
	var x=484
	var y=61
	var mid=x+70
	var reverse=ice.turn(state)<0
	var ready=ice.landing(state)>=0 and trail.is_empty() and not ice.won(state)
	var hue=Color("1362a2") if reverse else Color("ab451e")
	slab(x-2,y-2,144,221,NIGHT,4)
	slab(x,y,140,215,PAGE,3)
	for j in 13: rect(x+6+j*10,y+4,6,3,RASPBERRY if j%2 else PETROL)
	label("Parcel twine",mid,y+17,DEEP,1,1,2)
	var dial=Vector2(mid,y+63)
	for k in 39:
		var a=k*TAU/44
		var v=Vector2(sin(a)*(1 if reverse else -1),cos(a))*28
		rect(dial.x+v.x-1,dial.y+v.y-1,3,3,hue)
	arrow(dial+Vector2(0,28),0 if reverse else 2)
	spool(dial,reverse,1.09)
	label("Counterclockwise" if reverse else "Clockwise",mid,y+106,hue,1,1)
	for j in 16: rect(x+7+j*8,y+120,4,1,Color("b79d81"))
	if ice.seals:
		var n=0
		for bit in ice.seals.values():
			if bit & state.y: n+=1
		wax_seal(Vector2(x+26,y+140),n==ice.seals.size(),.8)
		label("Seals  %d/%d"%[n,ice.seals.size()],x+46,y+137,DEEP)
	elif ice.radius(state):
		label("Radius  %d"%ice.radius(state),mid,y+137,PETROL,1,1)
	else: label("Find a mint dot",mid,y+137,PETROL,1,1)
	slab(x+9,y+164,122,28,NIGHT,3)
	slab(x+9,y+162,122,27,GOLD if hint==4 else (FOAM if ready else Color("c4c6c6")),3)
	var action="A   Swing" if pad else "Space  Swing"
	if page=="replay": action="Replay"
	if sending(): action="Swinging..."
	label(action,mid,y+172,NIGHT,1,1,2)
	if page=="play": hits[5]=Rect2(x+5,y+158,130,37)
	var foot="Line up" if not ice.radius(state) else "No landing"
	if ready: foot="Ready"
	if ice.reversing and ready: foot="Reverses next"
	if sending(): foot="Reeling in"
	if ice.won(state): foot="Delivered!"
	label(foot,mid,y+199,PETROL,1,1)

func swing_tip():
	if ice.won(state): return "Delivered!"
	if sending(): return "The spool moves to your takeoff tile."
	var n=local_number()
	if n==0:
		if inputs=="": return "Slide right to the mint dot. That puts you in range of the spool."
		if inputs=="0": return "Press A to swing along the dotted arc." if pad else "Press Space or click Swing to land on the letter."
		if inputs=="04": return "The spool moved to your old tile. Slide right to deliver."
	if n==1: return "The spool blocks a slide. Stop beside it for a short swing."
	if n==2: return "A longer line swings you farther. Try the mint dot by the letter."
	if n==3 and not inputs: return "Swing first. Your starting spot becomes the next pivot."
	if n==8 and not inputs.contains("4"): return "The spool reverses after each swing. Gold goes clockwise."
	if ice.seals.has(state.x) and not (state.y & ice.seals[state.x]): return "Swing from this seal to press it with the spool."
	if ice.landing(state)>=0:
		if ice.turn(state)<0: return "The blue spool swings counterclockwise. Check the landing ring."
		return "The dotted arc leads to the ring. Your takeoff tile becomes the new pivot."
	if ice.seals and state.y!=ice.all_mail: return "Start a swing on every red seal. A green check means it is pressed."
	if state.y==ice.all_mail: return "All letters aboard. Reach the red mailbox."
	return "Stop on a mint dot to swing. The line can cross water and rocks."
