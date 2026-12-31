## Keep the pocket strip directly below the board at the same scale.
extends "res://game/swing_view.gd"

func pocket_progress():
	return 1.0 if book.prefs[3] else clampf(step_time/duration(),0,1)

# Lift the two strips above the other rows. They shrink into separate lanes as
# they pass. In Purl Inlet the packed strip turns edge-on halfway across.
func pocket_motion(i):
	if not sending(): return false
	var row=i/ice.width
	return row==ice.bag or row==state.x/ice.width

func pocket_scale(i):
	var u=smoothstep(0,1,pocket_progress())
	var scale_factor=1.0-.48*sin(PI*u)
	var face=absf(cos(PI*u)) if ice.mirror and i/ice.width!=ice.bag else 1.0
	return scale_factor*Vector2(maxf(.035,face),1)

func pocket_center(i):
	var p=center(i)
	if not pocket_motion(i): return p
	var incoming=i/ice.width==ice.bag
	var finish=state.x/ice.width if incoming else ice.bag
	var u=smoothstep(0,1,pocket_progress())
	var half_turn=ice.mirror and not incoming
	var offset=(p.x-267)*(1.0-.48*sin(PI*u))
	p.x=267+offset*(cos(PI*u) if half_turn else 1.0)+sin(PI*u)*(-101 if incoming else 101)
	p.y=lerpf(p.y,center(finish*ice.width).y,u)
	return p

func pocket_transform(i,p):
	var zoom=pocket_scale(i)
	draw_set_transform(p-p*zoom,0,zoom)

func pocket_base():
	var left=center(0).x-18
	var span=ice.width*37
	var bag_y=center(ice.bag*ice.width).y
	slab(left-41,bag_y-25,span+49,51,NIGHT,5)
	slab(left-39,bag_y-23,span+45,47,PETROL,4)
	slab(left-3,bag_y-21,span+6,43,DEEP)
	for k in range(1,span,9):
		rect(left+k,bag_y-24,5,2,SUN)
		rect(left+k,bag_y+22,5,2,SUN)
	satchel(Vector2(left-21,bag_y),.76,-.12)
	if page=="play": hits[6]=Rect2(left-41,bag_y-25,span+49,51)
	for row in ice.bag:
		if not ice.seams & (1<<row): continue
		var y=center(row*ice.width).y
		var selected=row==state.x/ice.width
		var ink=GOLD if selected else VIOLET
		slab(left-32,y-13,31,26,NIGHT,4)
		slab(left-30,y-11,30,22,ink,3)
		slab(left-27,y-5,14,10,NIGHT,2)
		rect(left-24,y-2,6,4,ink)
		for k in 3:
			rect(left-14+k*4,y-3+k%2*3,4,4,NIGHT)
		if selected: slab(left-3,y-19,span+6,38,Color(GOLD,.28))
		for j in range(0,span,8):
			rect(left+j,y+15,4,2,ink)

func pocket_layer():
	if sending(): return
	var pos=center(ice.bag*ice.width+state.x%ice.width)
	var dry=not ice.water(ice.bag*ice.width+state.x%ice.width,state.z)
	var hue=FOAM if dry else CORAL
	for dx in [-1,1]:
		for dy in [-1,1]:
			var x=pos.x+dx*16
			var y=pos.y+dy*16
			rect(x-(8 if dx==1 else 1),y-2,10,5,NIGHT)
			rect(x-2,y-(8 if dy==1 else 1),5,10,NIGHT)
			rect(x-(7 if dx==1 else 1),y-1,9,3,hue)
			rect(x-1,y-(7 if dy==1 else 1),3,9,hue)
	if not dry:
		for k in range(-6,7):
			rect(pos.x+k-1,pos.y+k-1,3,3,CORAL)
			rect(pos.x+k-1,pos.y-k-1,3,3,CORAL)
	arrow(pos+Vector2(0,-26),1)

# A small forecast of the next bag contents, including mirrored pickups.
func pocket_preview(order,row,y,flip):
	for j in ice.width:
		var x=554+(j-(ice.width-1)*.5)*13
		var source=order[row*ice.width+(ice.width-1-j if flip else j)]
		var c=ice.cells[source]
		slab(x-6,y-6,13,14,NIGHT)
		if c=="~":
			rect(x-3,y,7,1,BLUE)
			continue
		slab(x-5,y-5,11,11,GOLD if c=="B" else CYAN,1)
		if c=="M": blit(sprites.box,x-5,y-9,.53)
		if c=="L" and not state.y & ice.letters[source]: blit(sprites.mail,x-6,y-4,.72)

func pocket_card():
	var x=484
	var y=61
	var row=state.x/ice.width
	var active=ice.seams & (1<<row)
	var ready=ice.reason(state)=="" and not trail and not ice.won(state)
	var order=ice.layout(state.z)
	slab(x-2,y-2,144,221,NIGHT,4)
	slab(x,y,140,215,PAGE,3)
	for j in 13: rect(x+6+j*10,y+4,6,3,RASPBERRY if j%2 else PETROL)
	label("Mailbag",554,y+16,DEEP,1,1,2)
	satchel(Vector2(554,y+50),1.06,.08)
	label("Onto ice",554,y+80,PETROL,1,1)
	pocket_preview(order,ice.bag,y+98,false)
	label("Into bag" if not ice.mirror else "Into bag - flip",554,y+117,PETROL,1,1)
	if active: pocket_preview(order,row,y+136,ice.mirror)
	else: label("Find a zip",554,y+133,BLUE,1,1)
	slab(x+9,y+162,122,29,NIGHT,3)
	slab(x+9,y+160,122,28,GOLD if hint==4 else (FOAM if ready else Color("c4c6c6")),3)
	var action="A   Swap" if pad else "Space  Swap"
	if page=="replay": action="Replay"
	if sending(): action="Packing..."
	label(action,554,y+171,NIGHT,1,1,2)
	if page=="play": hits[5]=Rect2(x+5,y+155,130,39)
	var foot="Find a zip" if not active else ("Ready" if ready else "Over water")
	if trail: foot="Swapping" if sending() else "Skating"
	if ice.won(state): foot="Delivered!"
	label(foot,554,y+198,PETROL,1,1)

func pocket_tip():
	if ice.won(state): return "Delivered!"
	if sending(): return "The row you pack flips left to right." if ice.mirror else "The gold strip goes into the bag."
	if number==Wings.POCKET_START:
		match inputs:
			"": return "Slide right to line up with ice in your bag."
			"0": return "Press A to swap the gold row with your bag." if pad else "Press Space or click Swap to trade the gold row with your bag."
			"04": return "You packed the gap! Skate right across the new ice."
			"040": return "Slide up through the letter to the mailbox."
	if ice.reason(state): return ice.reason(state)
	if ice.mirror: return "The row you pack flips left to right. Check the lower preview."
	if ice.layout(state.z).find(ice.post)>=ice.bag*ice.width: return "Your mailbox is in the bag. Swap it onto the ice."
	if state.y==ice.all_mail: return "All letters aboard! Bring the mailbox to you or skate to it."
	return "Swap this row with the strip in your bag. You stay put."
