## The board and roll card use the same reach calculation as placement.
extends "res://game/air_view.gd"

func stamp_layer(t):
	var s=tile_size()
	var preview=aiming or (page=="play" and hint>=4 and trail.is_empty())
	for i in ice.cells.length():
		var bit=ice.bits[i]
		if not bit: continue
		var p=center(i)
		var bound=bit & ice.pins
		var solid=bit & state.z
		if i in ice.partners:
			var waiting=(ice.impressions[i] & state.z)!=0
			ink_pad(p,ice.cells[i]=="V",1 if solid else (2 if waiting else 0),s/42.0)
		elif solid:
			postage(p,s/42.0)
		else:
			for j in [-1,1]:
				for k in [-1,1]:
					var x=p.x+j*(s*.5-5)
					var y=p.y+k*(s*.5-5)
					rect(x,y,3,2,Color(CYAN,.5))
					rect(x+(2 if j==1 else 0),y-k*2,1,3,Color(CYAN,.5))
			rect(p.x-4,p.y,8,1,Color(CYAN,.5))
		if bound:
			tack(p+Vector2(0,-3 if solid else 0),solid,.85 if solid else 1.0)
	if preview:
		for d in 4:
			if not aiming and d!=hint-4: continue
			var color=GOLD if hint==d+4 else FOAM
			var cells=ice.preview(state,d)
			for i in cells.duplicate():
				if i in ice.partners: cells.append(ice.partners[i])
			for i in cells:
				var p=center(i)
				if i in ice.partners: ink_pad(p,ice.cells[i]=="V",1,.8)
				slab(p.x-18,p.y-18,36,36,Color(color,.28),3)
				for j in 5:
					for k in [-1,1]:
						rect(p.x-15+j*7,p.y+16*k,4,2,color)
						rect(p.x+16*k,p.y-15+j*7,2,4,color)
				if not (ice.bits[i] & ice.pins) and i not in ice.partners: arrow(p,d)
			if not cells.is_empty():
				arrow(center(state.x)+Vector2(Ice.DIR[d])*(21+sin(t*4)*2),d)
	if trail and heading>=4:
		var idx=ice.print_origin(state,trail[0],heading-4)
		var u=clampf(step_time/duration(),0,1)
		var dir=Vector2(Ice.DIR[heading-4])
		var p=center(idx)-dir*s*(1-u)*.65
		p.y-=sin(u*PI)*7
		if idx in ice.partners:
			ink_pad(p,ice.cells[idx]=="V",1,(.54+.46*u)*s/42.0,(u-1)*.38)
			ink_pad(center(ice.partners[idx]),ice.cells[idx]=="V",1,(.36+.64*u)*s/42.0,(1-u)*.38)
		else: postage(p,(.54+.46*u)*s/42.0,(u-1)*.38)

func roll_card():
	var n=ice.roll(state)
	var ready=ice.can_print(state) and not trail and page=="play"
	var x=484
	var y=61
	slab(x-2,y-2,144,221,NIGHT,4)
	slab(x,y,140,215,PAGE,3)
	for j in 13: rect(x+6+j*10,y+4,6,3,RASPBERRY if j%2 else PETROL)
	label("Stamp roll",x+70,y+17,DEEP,1,1,2)
	for i in ice.stock:
		var p=Vector2(x+70+(i-(ice.stock-1)*.5)*36,y+51)
		if i<n: postage(p,.78)
		else:
			slab(p.x-15,p.y-15,30,30,Color("d8cbaa"))
			slab(p.x-13,p.y-13,26,26,Color("eee1c5"))
			label("-",p.x,p.y-4,Color("ad9575"),1,1)
	label("%d / %d ready"%[n,ice.stock],x+70,y+76,PETROL,1,1)
	for j in 16: rect(x+7+j*8,y+91,4,1,Color("b79d81"))
	if carbon():
		var kinds=ice.pairs.keys()
		if ice.pins: kinds.append("A")
		for j in kinds.size():
			var kind=kinds[j]
			var pp=Vector2(x+61+(j-(kinds.size()-1)*.5)*43,y+107)
			if kind=="A":
				var filled=ice.count(state.z & ice.pins)
				tack(pp,filled==ice.count(ice.pins),.64)
				label("%d/%d"%[filled,ice.count(ice.pins)],pp.x+11,pp.y-3,DEEP)
			else:
				ink_pad(pp,kind=="V",0,.68)
				label("x%d"%ice.count(state.z & ice.pairs[kind]),pp.x+12,pp.y-3,DEEP)
	elif ice.pins:
		var full=ice.count(state.z & ice.pins)
		tack(Vector2(x+26,y+107),full==ice.count(ice.pins),.72)
		label("Posts  %d/%d"%[full,ice.count(ice.pins)],x+46,y+104,DEEP)
	else: label("Unroll toward",x+70,y+104,DEEP,1,1)
	for j in 4:
		var d=[2,3,1,0][j]
		var ok=ready and not ice.preview(state,d).is_empty()
		var xx=x+9+j*31
		slab(xx,y+122,28,28,(PETROL if hint!=4+d else BLUE) if ok else Color("d8cbaa"),2)
		if ok:
			arrow(Vector2(xx+13,y+136),d)
			hits[20+d]=Rect2(xx-1,y+120,30,32)
		else: label("-",xx+14,y+132,Color("9c8466"),1,1)
	slab(x+9,y+164,122,28,NIGHT,3)
	slab(x+9,y+162,122,27,GOLD if aiming or hint>=4 else (FOAM if ready else Color("c4c6c6")),3)
	var action="A   Unroll" if pad else "Space  Unroll"
	if aiming: action="Cancel"
	if page=="replay": action="Replay"
	if trail and heading>=4: action="Unrolling..."
	label(action,x+70,y+172,NIGHT,1,1,2)
	if page=="play": hits[5]=Rect2(x+5,y+158,130,37)
	var foot="Choose direction" if aiming else ("Ready" if ready else ("Find water" if n else "Peel a stamp"))
	if page=="replay": foot=flight_name()
	label(foot,x+70,y+199,PETROL,1,1)

func roll_tip():
	if ice.won(state): return "Delivered!"
	if aiming: return "Choose a direction to unroll. Press Space again to cancel." if not pad else "Choose a direction to unroll. Press A again to cancel."
	if carbon(): return copy_tip()
	if local_number()==0:
		if inputs=="": return "Slide right. The whale stamp peels off as you leave it."
		if inputs=="0": return "Press A then right to lay your stamp." if pad else "Press Space then right, or tap the right arrow on the ticket."
		if inputs=="04": return "Skate right across your stamp and deliver the letter."
	if local_number()==1: return "One strip uses as many stamps as will fit in the gap."
	if local_number()==2: return "Cross the first gap, then use the same stamp again."
	if local_number()==3: return "At the end of the strip, unroll again while standing on a stamp."
	if local_number()==8: return "Cover the brass post with a stamp. It stays there and stops your slide."
	if ice.pins and (ice.pins & state.z)!=ice.pins: return "Cover every post. Each keeps a stamp for the rest of this delivery."
	if ice.water_origin(state): return "You can unroll from a stamp, even around a corner."
	if state.y==ice.all_mail: return "All letters aboard. Reach the red mailbox."
	return "Skate off a whale stamp to collect it. Unroll it across water."

func copy_tip():
	var n=local_number()
	if n in [0,8]:
		if inputs=="": return "Slide right to collect the whale stamp." if not n else "Slide right. Two stamps can make four prints."
		if inputs=="0": return "Press A then right to print on matching pads." if pad else "Press Space then right, or tap the right arrow to print."
		if inputs=="04": return "Both pads are solid. Skate right to cross." if not n else "Two pairs in one strip! Skate right across all four."
	if n==1 and inputs=="04": return "Skate right, then turn down onto the other diamond."
	if n==2 and inputs=="040": return "Both prints peeled. Use your stamp again to reach the mailbox."
	if ice.pins and (state.z & ice.pins)!=ice.pins: return "Cover every brass post. Each keeps a stamp and stops your slide."
	for kind in ice.pairs:
		if ice.count(state.z & ice.pairs[kind])==1:
			return "Skate off the other flower to recover the stamp." if kind=="V" else "Skate off the other diamond to recover the stamp."
	if state.y==ice.all_mail: return "All letters aboard. Reach the red mailbox."
	if ice.roll(state)>0: return "Aim at a pad to print on both matching shapes."
	if ice.water_origin(state): return "You can turn here. Follow the white borders."
	return "Skate off both matching prints to get your stamp back."
