extends "res://game/story_view.gd"
const MENU_ORDER=[6,7,8,9,10,11,0,2,1,3,4,5]
const CAMPAIGN_STARTS=[0,Wings.NIGHT_START,Wings.DRIFT_START,Wings.COPY_START,Wings.SWING_START,Wings.POCKET_START]
const Coast=preload("res://game/coast.gd")
const LOGO={
	"F":["1111111","1111111","1100000","1111110","1111110","1100000","1100000","1100000"],
	"L":["1100000","1100000","1100000","1100000","1100000","1100000","1111111","1111111"],
	"O":["0111110","1111111","1100011","1100011","1100011","1100011","1111111","0111110"],
	"E":["1111111","1111111","1100000","1111110","1111110","1100000","1111111","1111111"],
	"P":["1111110","1111111","1100011","1100011","1111111","1111110","1100000","1100000"],
	"S":["0111111","1111111","1100000","1111110","0111111","0000011","1111111","1111110"],
	"T":["1111111","1111111","0011100","0011100","0011100","0011100","0011100","0011100"]
}
const CARDS=[
	["A lamp in the fog","I lit the lamp early today. For weeks","I thought I was guiding ships. Then a tiny","red hat came skimming out of the mist.","Tomorrow I'll leave a fish on the step.","Nell, the keeper"],
	["An extra bowl","The recipe arrived just as the pot boiled.","Grandma's handwriting still leans to the","left. I forgot the salt, just like she did.","There's a bowl by the stove for you.","Kit, the cook"],
	["Soundings","Your bundle of drawings made it through!","I've pinned them up above my bunk. The","children got every detail of the ship right,","even the socks drying from the mast.","Bo, aboard the Petrel"],
	["For the courier","This one is for you. We sent it from lamp","to kitchen to ship so we could all sign.","Look across the bay. See those lights?","Every single one is a home you reached.","With love, the whole coast"]
]
func _draw():
	if not book: return
	hits.clear()
	if page=="world":
		world_map(clock if not book.prefs[3] else 1.0)
		return
	var title=page in ["menu","guide","credits"] or (page=="settings" and get("return_to")=="menu")
	var backdrop=-1 if title else chapter
	if not plates.has(backdrop):
		plates[backdrop]=Coast.new().paint(2 if title else chapter,title)
	blit(plates[backdrop],0,0)
	var time=clock if not book.prefs[3] else 1.0
	for i in 29:
		var x=posmod(73*i+70,620)+10
		var y=posmod(i*53+21,110 if title else 75)
		var a=sin(time*1.8+7*i)
		if a>.8: star(x,y,1 if a<.97 else 2,Color(SNOW,(a-.7)*2.5))
	for i in 72:
		var x=posmod(197*i+int(sin(time+i)*6),640)
		var y=(215 if title else 128)+posmod(119*i,71 if title else 223)
		rect(x,y,4+i%8,1,Color(CYAN,.12+.09*sin(time*2.5+i)))
	for i in 86:
		var x=posmod(int(i*269+time*(5+i%8)+12*cos(i+time*.55)),640)
		var y=posmod(int(i*61+time*(8+i%12)),360)
		rect(x,y,2 if i%7==0 else 1,1+i%2,Color(SNOW,.26+(i%5)*.12))
	if title: title_scene(time)
	elif page=="winter": story_page(time)
	elif page not in ["map","letter","postcard","brief","flights","airletter","reread"]: board(time)
	match page:
		"menu": main_menu(time)
		"brief": briefing(time)
		"how": instructions()
		"flights": flights()
		"airletter","reread": wing_letter()
		"play","replay": play_hud()
		"map": atlas()
		"guide": guide()
		"credits": credits()
		"settings": settings()
		"pause":
			pause_panel()
			if episode<0: map_button(40,"Y  World map" if pad else "M  World map",16,164,130,25)
		"complete":
			receipt()
			if episode>=0: story_postmark(time)
			elif not daily: world_badge(time)
			if not book.prefs[3]:
				var hop=sin(PI*minf(1,page_age/.48))*9
				bird(199,120-hop,1.5,time,false,false,"cheer" if page_age<.9 else "wave")
				for k in 8:
					var a=k*TAU/8+page_age*.5
					star(320+cos(a)*54,98+sin(a)*28,2 if k%2 else 3,GOLD)
		"postcard","letter": postcard()
	if book.failed:
		rect(0,0,640,14,NIGHT)
		label("Save unavailable. Progress will only last this session.",320,4,GOLD,1,1)

func title_scene(t,flight_drop=0):
	harbor(t)
	# Distant lightkeeper and a few freshly landed flakes.
	var beam=.5+.5*cos(t*1.7)
	star(334,147,4+roundi(beam*3),Color(SUN,.3+.6*beam))
	for i in 6:
		rect(294+i*16,294+sin(i*2)*3,8,3,Color("70add2"))
	slab(384,281,103,10,Color("76b0d6"),4)
	slab(507,282,63,7,Color("76b0d6"),3)
	blit(sprites.box,499,178,4)
	var bob=roundf(sin(t*2.65)*1.35)
	var pose="rest"
	var cycle=fmod(t,11.0)
	if not book.prefs[3]:
		if greeting>0 or cycle<1.6: pose="high" if int(t*6)%2 else "wave"
		elif cycle>6 and cycle<8.8: pose="read"
	if greeting>0:
		var lift=0 if book.prefs[3] else round((1.1-greeting)*21)
		for j in 5:
			var w=[4,6,5,3,1][j]
			rect(464-w,141+j*2-lift,w*2,2,CORAL)
		rect(463,141-lift,2,2,NIGHT)
	bird(431,285+bob,4,t,false,false,pose)
	# An origami courier and the little sky trail it unfolded from.
	for i in 16:
		var u=i/16.0
		var p=Vector2(263+109*u,122-(31-flight_drop)*u+12*sin(5*u+t*.7))
		rect(p.x,p.y,3,2,Color(SUN,.23+.7*u))
	glider(Vector2(386,88+flight_drop+sin(t*2)*5),3,t,false,0)
	star(421,56+flight_drop+cos(t*2)*3,3,SUN)
	star(345,62+flight_drop+sin(t*2)*3,2,SNOW)

func logo(word,x,y,s,second):
	for layer in 4:
		for k in word.length():
			var rows=LOGO[word[k]]
			for j in rows.size():
				for i in rows[j].length():
					if rows[j][i]!="1": continue
					var a=x+(k*8+i)*s
					var b=y+j*s
					match layer:
						0: rect(a-3,b-3,s+6,s+11,NIGHT)
						1: rect(a,b+5,s,s,Color("bb4b36") if second else Color("3379ac"))
						2: rect(a,b+2,s,s,Color("f09835") if second else Color("7bd3ed"))
						3:
							rect(a,b,s,s,(SUN.lerp(GOLD,j*.13) if second else SNOW.lerp(PALE,j*.10)))
							if j==0 or rows[j-1][i]=="0":
								rect(a,b,s,2,SNOW)
	for k in 4:
		var xx=x+k*8*s
		var yy=y
		if not second:
			slab(xx+(7 if k==2 else 1),yy-4,12 if k==1 else 25,5,SNOW,2)
			slab(xx+(4 if k==1 else 10),yy-6,6 if k==1 else 11,6,SNOW)
			rect(xx+8,yy+s*2-1,3,3+k%3,SNOW)

func main_menu(t):
	logo("FLOE",66,32,6,false)
	logo("POST",66,90,6,true)
	star(54,49,4,SNOW)
	star(260,131,4,SUN)
	star(271,117,2,SNOW)
	var names=["Coast route","Coast book","Daily post","Settings","Field guide","Quit","Paper wings","Night shift","Stamp drift","Carbon copy","Spool swing","Pocket coast"]
	# Seven campaign rows and a daily delivery. Small controls have their own rows.
	var order=MENU_ORDER.slice(0,-4)
	for j in order.size():
		var i=order[j]
		var active=i==cursor
		var x=55+(4 if active else 0)
		var y=146+j*19
		hits[i]=Rect2(51,y-1,227,19)
		slab(x,y,218,18,GOLD if active else Color(NIGHT,.85),3)
		if active: rect(x+3,y,212,2,SUN)
		match i:
			6: glider(Vector2(x+17,y+11),.85,t,false,0)
			7: lantern(Vector2(x+17,y+11),true,.70)
			8: postage(Vector2(x+17,y+10),.47,-.1)
			9: ink_pad(Vector2(x+17,y+10),false,1,.46,.08)
			10: spool(Vector2(x+17,y+9),false,.5)
			11: satchel(Vector2(x+17,y+9),.44)
			0: blit(sprites.mail,x+9,y+6)
			2: star(x+17,y+10,5,NIGHT if active else GOLD)
		label(names[i],x+33,y+3,NIGHT if active else SNOW,2)
		if i!=2:
			var completed=40-book.best.count(0)
			var total=40
			if i>=6:
				var begin=CAMPAIGN_STARTS[i-6]
				total=Wings.last_chart(begin)-begin+1
				completed=total-book.wing_best.slice(begin,begin+total).count(0)
			label("%02d/%02d"%[completed,total],x+210,y+6,PETROL if active else (GOLD if completed==total else CYAN),1,2)
	for k in 4:
		var i=[1,3,4,5][k]
		option(i,names[i],55+(k%2)*112,301+(k/2)*25,106,21)
	var blurb=["40 classic deliveries","Replay a coast route","One puzzle a day","Sound, motion and colors","Learn the ice","Save and exit","Fold your slides into a bird","Carry sparks across the sea","Peel up your own path","One stamp makes two prints","Swing on a moving spool","Pack a row of the coast","Visit the islands","The Last Winter Post   /   %02d of 12"%book.winter_page()]
	map_button(13,"X   Story campaign" if pad else "T   Story campaign",290,294,170,23,GOLD if cursor==13 else PETROL)
	map_button(12,"Y   World map" if pad else "M   World map",468,294,147,23,GOLD if cursor==12 else BLUE)
	slab(290,324,325,24,Color(NIGHT,.9),3)
	label(blurb[cursor],302,333,PALE)
	if cursor in order and cursor!=2:
		var medals=book.gold() if cursor==0 else book.wing_gold(CAMPAIGN_STARTS[cursor-6])
		blit(sprites.stamp,557,330)
		label("%02d"%medals,583,333,GOLD)
	if cursor==11:
		satchel(Vector2(347,234+sin(t*2)*2),2.18,-.1)
	elif cursor==10:
		var pivot=Vector2(347,235)
		for i in 12:
			var p=pivot+Vector2(0,-49).rotated(-i*PI/23)
			rect(p.x-2,p.y-2,5,5,NIGHT)
			rect(p.x-1,p.y-1,3,3,GOLD)
		arrow(Vector2(298,235),1)
		spool(pivot,false,2.12,.16*sin(t*2))
	elif cursor==9:
		ink_pad(Vector2(336,218+sin(t*2)*4),false,1,1.38,-.2)
		ink_pad(Vector2(361,246+cos(t*2)*4),true,1,1.30,.18)
	elif cursor==8: postage(Vector2(346,224+sin(t*2)*3),1.82,-.17)
	elif cursor==7: lantern(Vector2(354,248),true,2.2)

func board(t):
	if not daily:
		var home=region_id()
		var stage=World.info(book,home).stage
		paint_island(home,stage,34,235,.84)
		if stage==3: star(43,212+2*sin(t*2),2,GOLD)
	var s=tile_size()
	var pocket=pocket_mode()
	var order=ice.layout(state.z) if pocket else PackedInt32Array()
	var tiles=range(ice.cells.length())
	if pocket:
		pocket_base()
		if sending():
			tiles=tiles.filter(func(i): return not pocket_motion(i))+tiles.filter(pocket_motion)
	var ready=state.y==ice.all_mail and (not drift_mode() or (state.z & ice.pins)==ice.pins)
	for i in tiles:
		if wing_mode and ice.sea & (1 << i): continue
		if ice.water(i,state.z): continue
		var p=pocket_center(i) if pocket else center(i)
		if pocket and pocket_motion(i): pocket_transform(i,p)
		var x=p.x-s*.5
		var y=p.y-s*.5
		slab(x-1,y+4,s+2,s+6,NIGHT)
		slab(x,y+3,s,s+5,Color("2174a0"))
		rect(x+3,y+s,4+i%4,6,Color("41bbd8"))
		rect(x+s-6,y+s,3,4,Color("65c7de"))
		if pocket and pocket_motion(i): draw_set_transform(Vector2.ZERO)
	for i in tiles:
		var p=pocket_center(i) if pocket else center(i)
		if wing_mode and ice.sea & (1 << i): continue
		if ice.water(i,state.z):
			if ice.cells[i]=="X":
				for k in 4: slab(p.x-12+k*7,p.y+sin(t+2*k)*5,5+k%3,3,Color("82cddf"),1)
			continue
		var x=p.x-s*.5
		var y=p.y-s*.5
		if pocket and pocket_motion(i): pocket_transform(i,p)
		var source=order[i] if pocket else i
		var terrain=ice.cells[source]
		var c=[Color("a2e8f6"),Color("afeaf8"),Color("abecfa")][(i*7+i/ice.width)%3]
		if pocket:
			var row=i/ice.width
			if row==ice.bag: c=Color("91f0dd")
			elif ice.seams & (1<<row): c=Color("ffdf93") if row==state.x/ice.width else Color("d3c6fa")
		if terrain=="X": c=Color("66cada")
		if terrain=="O": c=Color("cebcff")
		if terrain=="B": c=Color("ffd997")
		if terrain=="M": c=Color("aaf4c6") if ready else Color("ddf6ef")
		slab(x,y,s,s,Color("5ebdd7"),2)
		slab(x+1,y,s-2,s-2,c,2)
		rect(x+3,y,s-6,2,Color("e2feff"))
		rect(x+1,y+2,1,s-6,Color("cbf8ff"))
		for n in 3:
			var u=x+4+posmod(i*31+n*11,s-13)
			var v=y+5+posmod(i*17+n*23,s-10)
			rect(u,v,2+n*2,1,Color(SNOW,.47))
			if n==2: rect(u+2,v-2,5,1,Color(SNOW,.31))
		match terrain:
			"X":
				var pts=[Vector2(0,6),Vector2(9,15),Vector2(14,12),Vector2(21,20),Vector2(17,25),Vector2(s-1,s-4)]
				for line in [pts,[pts[3],Vector2(26,11),Vector2(s-3,10)],[pts[1],Vector2(6,s-4)]]:
					for j in range(1,line.size()):
						draw_line(Vector2(x,y+2)+line[j-1],Vector2(x,y+2)+line[j],PALE,2)
						draw_line(Vector2(x,y)+line[j-1],Vector2(x,y)+line[j],BLUE,2)
			"B":
				for j in 5:
					slab(x+3,y+4+j*(s-8)/5,s-6,int((s-9)*.2),Color("c3753c"),1)
					rect(x+4,y+4+j*(s-8)/5,s-8,2,Color("f7b85d"))
				for u in [x+6,x+s-8]:
					rect(u,y+6,2,2,NIGHT)
					rect(u,y+s-9,2,2,NIGHT)
				slab(p.x-9,p.y-8,18,16,Color("854536"),3)
				rect(p.x-5,p.y-5,3,10,SUN)
				rect(p.x+2,p.y-5,3,10,SUN)
			"O":
				for k in 4:
					var size=14-k*3+roundi(sin(t*4+i))
					slab(p.x-size,p.y-size,2*size,2*size,[Color("8659dd"),Color("f4caff"),Color("6947b7"),Color("47338e")][k],4)
				star(p.x,p.y,5,SNOW)
			"#":
				slab(p.x-14,p.y+5,29,7,Color("64b1d1"))
				blit(sprites.rock,p.x-15,p.y-11,1.25)
			"L":
				if not (state.y & ice.letters[source]):
					slab(p.x-10,p.y+8,20,4,Color("6eb8d6"))
					blit(sprites.mail,p.x-13,p.y-10+round(sin(t*3+i)*1.6),1.5)
					if sin(t*3+i)>.22: star(p.x+11,p.y-11,2,SNOW)
			"M":
				slab(p.x-13,p.y+8,26,5,Color("76b5c8"))
				if state.x!=i or not trail.is_empty():
					blit(sprites.box,p.x-12,p.y-22,1.25)
				else: blit(sprites.box,p.x+6,p.y-16,.85)
				if ready:
					star(p.x-13,p.y-17,4,GOLD)
					star(p.x+12,p.y-9,3,SUN)
		if pocket and pocket_motion(i): draw_set_transform(Vector2.ZERO)
	if pocket: pocket_layer()
	elif swing_mode(): swing_layer(t)
	elif drift_mode(): stamp_layer(t)
	elif wing_mode: air_layer(t)
	var pos=center(state.x)
	var scale_b=1.0
	if pocket and sending():
		pos.y-=sin(PI*pocket_progress())*21
	elif swing_mode() and sending():
		pos=swing_courier()
	elif not trail.is_empty() and not sending():
		var part=clampf(step_time/duration(),0,1)
		if warp_step():
			if part>.5: pos=center(trail[0].x)
			scale_b=absf(2*part-1)
		else:
			pos=pos.lerp(center(trail[0].x),part)
			for k in 3:
				var pt=pos-Vector2(Ice.DIR[heading])*(12+k*4)
				rect(pt.x,pt.y+8+3*sin(k+t*25),4,2,SNOW)
	elif not book.prefs[3]:
		pos.y+=roundf(.75*sin(t*3))
		pos.x+=sin(bump*65)*bump*16
	slab(pos.x-12,pos.y+9,24,5,Color("539fc5"))
	if scale_b>.1:
		var glide=not trail.is_empty() and not sending() and not warp_step() and not book.prefs[3]
		var pose="rest"
		if not book.prefs[3]:
			if ice.won(state) and trail.is_empty():
				pose="cheer"
				pos.y-=sin(clampf(resting/.39,0,1)*PI)*11
			elif sending(): pose="reach"
			elif landing_time>0 and not trail: pose="brake"
			elif resting>3 and fmod(resting,8.0)>5.8 and not trail: pose="read"
		if glide:
			pose="kick" if int(t*9)%2 else "glide"
			var lean=[.16,0,-.16,0][heading]
			draw_set_transform((pos+Vector2(0,11)).round(),lean)
			bird(0,0,scale_b,t,facing,true,pose)
			draw_set_transform(Vector2.ZERO)
		else:
			bird(pos.x,pos.y+11,scale_b,t,facing,false,pose)
	if not book.prefs[3]:
		for arrival in letters_in_flight:
			var u=arrival[1]/.42
			var loc=arrival[0].lerp(Vector2(342,22),u*u)
			loc.y-=sin(PI*u)*31
			blit(sprites.mail,loc.x-8,loc.y-5,1)
			star(loc.x-10,loc.y+6,2,GOLD)
	if not aiming and hint>=0 and hint<4 and trail.is_empty():
		var to=pos+Vector2(Ice.DIR[hint])*(24+roundf(sin(t*6)*2))
		arrow(to,hint)
	elif wing_mode and (episode==0 or (episode<0 and number in [0,32,48,64,72,80,104])) and page=="play" and trail.is_empty() and hint<0 and inputs in ["","04"]:
		arrow(pos+Vector2(20+roundf(sin(t*5)*2),0),0)
	elif not wing_mode and number==0 and inputs=="" and page=="play":
		for d in [0,3]: arrow(pos+Vector2(Ice.DIR[d])*(27+roundf(sin(t*5)*2)),d)
	for fx in particles:
		star(fx[0].x,fx[0].y,1 if fx[3]>.18 else 0,fx[2])

func play_hud():
	slab(10,8,302,30,Color(NIGHT,.88),4)
	label("The Last Winter Post" if episode>=0 else Wings.REGIONS[chapter] if wing_mode else (Ice.DISTRICTS[chapter] if not daily else day),22,12,CYAN,1,0,2)
	label(("%02d "%(local_number()+1) if not daily else "")+ice.title,22,21,SNOW,2)
	slab(323,8,256,30,Color(NIGHT,.88),4)
	blit(sprites.mail,334,17)
	label("%d/%d"%[count_mail(),ice.letters.size()],357,16,GOLD,2)
	rect(400,14,1,18,BLUE)
	label("Moves" if wing_mode else "Slides",409,20,PALE)
	label(str(inputs.length()),453,16,SNOW,2 if inputs.length()<4 else 1)
	blit(sprites.stamp,502,17)
	label("Par",520,20,SUN)
	label(str(ice.par),555,16,GOLD,2,1)
	hits[3]=Rect2(585,8,44,30)
	slab(585,8,44,30,NIGHT,4)
	for x in [601,610]: rect(x,17,4,12,SNOW)
	var help=notice
	if wing_mode:
		if pocket_mode(): pocket_card()
		elif swing_mode(): swing_card()
		elif drift_mode(): roll_card()
		else: flight_plan()
		if page=="replay":
			slab(116,314,408,34,Color(NIGHT,.94),4)
			if pocket_mode(): satchel(Vector2(138,331),.59)
			elif swing_mode(): spool(Vector2(138,331),ice.turn(state)<0,.65)
			elif carbon(): ink_pad(Vector2(138,331),chapter==9,1,.55)
			elif drift_mode(): postage(Vector2(138,331),.55)
			else: glider(Vector2(138,333),1,0)
			label("Your delivery   /   Replay",161,328,SNOW)
			option(0,"End replay",386,320,129)
			return
		if help=="" and pocket_mode(): help=pocket_tip()
		elif help=="" and swing_mode(): help=swing_tip()
		elif help=="": help=roll_tip() if drift_mode() else wing_tip()
	elif help=="":
		if state.y==ice.all_mail: help="All letters aboard! Slide to the red mailbox."
		elif number==0: help="Slide over both letters, then reach the red mailbox."
		elif number==1: help="Ice edges and rocks stop you. Use them to turn."
		elif number==2: help="Finish at par to earn a gold stamp."
		elif number==10: help="Wooden docks stop your slide. Push again to move."
		elif number==20: help="Cracked ice sinks as soon as you leave it."
		elif number==30: help="Step on a star to pop out at its twin."
		elif daily: help="Daily post  /  "+day
		elif book.best[number]: help="Best   "+str(book.best[number])+" slides"
		else: help="Collect the letters, then reach the mailbox."
	slab(320-width_of(help)*.5-12,302,width_of(help)+24,17,Color(NIGHT,.89),2)
	label(help,320,307,SUN if notice or state.y==ice.all_mail else SNOW,1,1)
	slab(57,324,526,26,Color(NIGHT,.92),4)
	var commands=["D-pad","X","Back","Y","Start"] if pad else ["WASD","Z","R","H","Esc"]
	for i in 5:
		var x=[71,201,282,391,482][i]
		var w=width_of(commands[i])+10
		slab(x,330,w,14,BLUE)
		label(commands[i],x+5,334,CYAN)
		label(["Unroll" if aiming else "Slide","Cancel" if aiming else "Undo","Restart","Hint","Cancel" if aiming else "Pause"][i],x+w+7,334,SNOW)
		if i in [1,2,3]: hits[i-1]=Rect2(x-4,324,82 if i==1 else 95,26)
	hits[4]=Rect2(477,324,106,26)

func atlas():
	panel(77,36,486,284)
	label("Route book",320,54,CYAN,1,1,3)
	title_text(Ice.DISTRICTS[chapter],320,76,SNOW,2,1)
	option(11,"<",102,70,33)
	option(12,">",505,70,33)
	for j in 4: slab(295+j*14,101,8,3,GOLD if j==chapter else BLUE,1)
	for j in 10:
		var n=chapter*10+j
		var x=104+(j%5)*88
		var y=118+(j/5)*54
		var active=j==cursor
		var locked=n>book.unlocked()
		hits[j]=Rect2(x,y,78,46)
		slab(x-2,y-2,82,51,GOLD if active else NIGHT,4)
		slab(x,y,78,46,BLUE if not locked else Color("1b315e"),3)
		if locked:
			slab(x+33,y+12,12,13,FADE)
			rect(x+35,y+14,8,11,DEEP)
			slab(x+30,y+19,18,12,FADE)
			rect(x+38,y+22,2,6,DEEP)
		else:
			label("%02d"%(n+1),x+39,y+9,SNOW,2,1)
			if book.best[n]:
				if book.best[n]<=Ice.BOOK[n][2]: blit(sprites.stamp,x+33,y+28)
				else: blit(sprites.mail,x+31,y+28)
			else: label("Next",x+39,y+30,CYAN,1,1)
	var desc="Choose a route"
	if cursor<10:
		var n=chapter*10+cursor
		desc=Ice.BOOK[n][0]+"    /    Par "+str(Ice.BOOK[n][2])
		if book.best[n]: desc+="    /    Best "+str(book.best[n])
		if n>book.unlocked(): desc="Deliver route %02d to unlock"%(n)
	label(desc,320,234,SUN,1,1)
	option(10,"Back",104,260,88)
	if book.best[chapter*10+9]: option(13,"Postcard",395,260,141)
	blit(sprites.stamp,274,265)
	label("%02d / 40"%book.gold(),297,268,GOLD)
	label(("LB / RB" if pad else "Q / E")+"  Change coast",320,298,FADE,1,1)

func guide():
	panel(92,28,456,304)
	title_text("Field guide",320,47,SNOW,2,1)
	var tips=[
		["Skate","D-pad or left stick" if pad else "Arrows, WASD or click toward a destination"],
		["Letters","Collect them all. The red mailbox stops you."],
		["Ice","You stop at a rock or the water's edge."],
		["Docks","Wooden planks stop you mid-slide."],
		["Cracks","This ice breaks when you leave it."],
		["Stars","Enter one to land on its twin."],
		["Wings","A sends the bird. Pause for flight rules." if pad else "Space sends a bird. Pause for flight rules."],
		["Tools","X undo   Y hint   Back restart   Start pause" if pad else "Z undo   H hint   R restart   Esc pause"]
	]
	for i in tips.size():
		var y=85+i*25
		if i%2==0: slab(111,y-7,418,21,Color(NIGHT,.4))
		label(tips[i][0],122,y,CYAN)
		label(tips[i][1],198,y,SNOW)
	option(0,"Credits",166,292,144)
	option(1,"Back",330,292,144)

func credits():
	panel(112,62,416,236)
	title_text("Floe Post",320,86,SNOW,2,1)
	blit(sprites.mail,303,114,2)
	for i in 5:
		label(["Game, code and pixel art by Codex","Original score made with OpenAI Sound","Built with Godot Engine","godotengine.org/license","Thank you for carrying the mail."][i],320,155+18*i,CYAN if i==3 else SNOW,1,1)
	option(0,"Back",250,254,140)

func settings():
	panel(133,30,374,300)
	title_text("Settings",320,51,SNOW,2,1)
	var vals=[str(20*book.prefs[0])+"%",str(20*book.prefs[1])+"%","Full" if book.prefs[2] else "Window","Reduced" if book.prefs[3] else "Normal",COATS[book.prefs[4]][3]]
	for i in 5:
		var y=85+32*i
		hits[i]=Rect2(158,y,324,25)
		var c=NIGHT if cursor==i else SNOW
		slab(158,y,324,25,GOLD if cursor==i else BLUE,3)
		label(["Music","Effects","Display","Motion","Hat and scarf"][i],176,y+9,c,1,0,2)
		label("<   "+vals[i]+"   >",405,y+9,c,1,1)
	var n=book.unlocked_coats()
	label("New color at %d gold stamps"%[3,10,20,40][n] if n<4 else "All colors unlocked",320,253,SUN,1,1)
	label("Left / right to change",320,267,FADE,1,1)
	option(5,"Back",235,286,170)

func pause_panel():
	if wing_mode:
		panel(191,48,258,264)
		title_text(flight_name(),320,73,SNOW,2,1)
		for i in 6:
			option(i,["Resume","Restart route","Settings",chart_book(),"Main menu","Pocket guide" if pocket_mode() else ("Swing guide" if swing_mode() else ("Stamp guide" if drift_mode() else "How to fly"))][i],219,106+i*32,202)
		return
	panel(191,64,258,232)
	title_text("Paused",320,89,SNOW,2,1)
	for i in 5:
		option(i,["Resume","Restart route","Settings","Route book","Main menu"][i],219,124+i*30,202)

func receipt():
	if wing_mode:
		wing_receipt()
		return
	panel(155,62,330,236)
	var perfect=inputs.length()<=ice.par
	blit(sprites.stamp if perfect else sprites.mail,300 if perfect else 294,80,3)
	title_text("Gold stamp!" if perfect else "Delivered!",320,132,GOLD if perfect else SNOW,2,1)
	label("Slides %d    /    Par %d    /    Best %d"%[inputs.length(),ice.par,book.daily[day] if daily else book.best[number]],320,162,PALE,1,1)
	var note_line="All letters delivered."
	if new_coat: note_line="New color in Settings!"
	elif not perfect: note_line="Try again for a gold stamp."
	elif daily: note_line="Come back tomorrow for a new route."
	label(note_line,320,180,SUN,1,1)
	option(0,"Main menu" if daily else ("Read postcard" if number%10==9 else "Next route"),189,207,262,27)
	option(1,"Retry",189,246,262 if daily else 123,26)
	if not daily: option(2,"Route book",324,246,127,26)

func postcard():
	var lines=CARDS[chapter]
	rect(0,0,640,360,Color(NIGHT,.4))
	slab(105,50,430,257,NIGHT,5)
	slab(109,54,422,244,Color("ffeac2"),3)
	for i in 22:
		for y in [59,287]:
			rect(115+i*19,y,11,5,Color("e36c51") if i%2 else BLUE)
	blit(sprites.stamp,458,78,3)
	label(Ice.DISTRICTS[chapter],143,82,BLUE,1,0,2)
	label(lines[0],143,105,NIGHT,2)
	for j in 4: label(lines[1+j],143,141+19*j,DEEP,1,0,2)
	label("- "+lines[5],492,224,BLUE,1,2,2)
	option(0,"Back" if page=="letter" else ("Journey complete" if chapter==3 else "Next coast"),230,250,180)

# The lighthouse beam sweeps behind the menu art, leaving a broken trail
# of warm light on the inlet. The little skiff bobs with its reflection.
func harbor(t):
	var sweep=cos(t*.76)
	var light=Color(SUN,.13*absf(sweep))
	for j in 86:
		var h=roundi(2+j*.19)
		rect(334+roundi(sweep*j*3),147-j*.18-h,3,h*2,light)
	for j in 16:
		var w=3+posmod(13*j,18)
		rect(334-w*.5+cos(t*2+j)*6,216+j*3,w,1,Color(SUN,.6-.03*j))
	var x=305+roundi(10*sin(t*.36))
	var y=235+roundi(1.4*cos(t*2))
	for k in 5:
		rect(x-14+k,y+k,29-2*k,1,NIGHT)
	rect(x-13,y,27,1,CORAL)
	rect(x-1,y-18,2,18,NIGHT)
	for k in 12:
		rect(x+1,y-17+k,k+1,1,PAGE if k<8 else GOLD)
		rect(x-2-k*.75,y-14+k,1+int(k*.75),1,Color("51c8c9"))
	for k in 4: rect(x-8+sin(t*2+k)*4,y+6+k*3,15-k*3,1,Color(CYAN,.62-k*.12))
