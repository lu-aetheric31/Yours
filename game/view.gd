extends "res://game/ink.gd"
const Ice=preload("res://game/ice.gd")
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
var page="menu"
var chapter=0
var clock=0.0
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

func _draw():
	if not book: return
	hits.clear()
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
	elif page not in ["map","letter","postcard"]: board(time)
	match page:
		"menu": main_menu(time)
		"play": play_hud()
		"map": atlas()
		"guide": guide()
		"credits": credits()
		"settings": settings()
		"pause": pause_panel()
		"complete": receipt()
		"postcard","letter": postcard()
	if book.failed:
		rect(0,0,640,14,NIGHT)
		label("Save unavailable. Progress will only last this session.",320,4,GOLD,1,1)

func title_scene(t):
	# Distant lightkeeper and a few freshly landed flakes.
	var beam=.5+.5*cos(t*1.7)
	star(334,147,4+roundi(beam*3),Color(SUN,.3+.6*beam))
	for i in 6:
		rect(294+i*16,294+sin(i*2)*3,8,3,Color("70add2"))
	slab(384,281,103,10,Color("76b0d6"),4)
	slab(507,282,63,7,Color("76b0d6"),3)
	blit(sprites.box,499,178,4)
	var bob=roundf(sin(t*2.65)*1.35)
	bird(431,285+bob,4,t)
	# An envelope, tilted on the breeze.
	draw_set_transform(Vector2(360,110+sin(t*2)*4),-.20+.08*sin(t*2))
	blit(sprites.mail,-17,-11,2)
	draw_set_transform(Vector2.ZERO)
	star(376,87+cos(2*t)*4,3,SUN)
	star(335,99+sin(2*t)*4,2,SNOW)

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
	var names=["Continue" if book.path or book.best[0] else "Start route","Route book","Daily post","Settings","Field guide","Quit"]
	for i in names.size():
		var y=164+i*29
		var active=i==cursor
		var x=62+(4 if active else 0)
		hits[i]=Rect2(56,y-1,203,27)
		if active:
			slab(x-2,y-2,193,28,NIGHT,4)
			slab(x,y,189,25,Color("c86434"),3)
			slab(x,y,189,22,GOLD,3)
			rect(x+3,y,183,2,SUN)
			blit(sprites.mail,x+10,y+6)
			label(names[i],x+35,y+4,NIGHT,2)
		else:
			slab(x,y,189,23,Color(NIGHT,.76),3)
			label(names[i],x+35,y+5,PALE,2)
			star(x+19,y+11,2,Color("5b9aca"))
	label("FLOE POST   /   1.0",622,343,PALE,1,2)

func tile_size():
	return mini(42,int(240.0/ice.height))

func center(i):
	var s=tile_size()
	return Vector2(320,172)+Vector2(ice.point(i))*s-Vector2((ice.width-1)*s,(ice.height-1)*s)*.5

func count_mail():
	var count=0
	for bit in ice.letters.values():
		if state.y & bit: count+=1
	return count

func warp_step():
	return trail.size()>0 and ice.cells[state.x]=="O" and ice.cells[trail[0].x]=="O"

func duration():
	if book.prefs[3]: return .022
	return .24 if warp_step() else .082

func board(t):
	var s=tile_size()
	for i in ice.cells.length():
		if ice.water(i,state.z): continue
		var p=center(i)
		var x=p.x-s*.5
		var y=p.y-s*.5
		slab(x-1,y+4,s+2,s+6,NIGHT)
		slab(x,y+3,s,s+5,Color("2174a0"))
		rect(x+3,y+s,4+i%4,6,Color("41bbd8"))
		rect(x+s-6,y+s,3,4,Color("65c7de"))
	for i in ice.cells.length():
		var p=center(i)
		if ice.water(i,state.z):
			if ice.cells[i]=="X":
				for k in 4: slab(p.x-12+k*7,p.y+sin(t+2*k)*5,5+k%3,3,Color("82cddf"),1)
			continue
		var x=p.x-s*.5
		var y=p.y-s*.5
		var terrain=ice.cells[i]
		var c=[Color("a2e8f6"),Color("afeaf8"),Color("abecfa")][(i*7+i/ice.width)%3]
		if terrain=="X": c=Color("66cada")
		if terrain=="O": c=Color("cebcff")
		if terrain=="B": c=Color("ffd997")
		if terrain=="M": c=Color("aaf4c6") if state.y==ice.all_mail else Color("ddf6ef")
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
				if not (state.y & ice.letters[i]):
					slab(p.x-10,p.y+8,20,4,Color("6eb8d6"))
					blit(sprites.mail,p.x-13,p.y-10+round(sin(t*3+i)*1.6),1.5)
					if sin(t*3+i)>.22: star(p.x+11,p.y-11,2,SNOW)
			"M":
				slab(p.x-13,p.y+8,26,5,Color("76b5c8"))
				if state.x!=i or not trail.is_empty():
					blit(sprites.box,p.x-12,p.y-22,1.25)
				else: blit(sprites.box,p.x+6,p.y-16,.85)
				if state.y==ice.all_mail:
					star(p.x-13,p.y-17,4,GOLD)
					star(p.x+12,p.y-9,3,SUN)
	var pos=center(state.x)
	var scale_b=1.0
	if not trail.is_empty():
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
		var glide=not trail.is_empty() and not warp_step() and not book.prefs[3]
		if glide:
			var lean=[.16,0,-.16,0][heading]
			draw_set_transform((pos+Vector2(0,11)).round(),lean)
			bird(0,0,scale_b,t,facing,true)
			draw_set_transform(Vector2.ZERO)
		else:
			bird(pos.x,pos.y+11,scale_b,t,facing,false)
	if hint>=0 and trail.is_empty():
		var to=pos+Vector2(Ice.DIR[hint])*(24+roundf(sin(t*6)*2))
		arrow(to,hint)
	elif number==0 and inputs=="" and page=="play":
		for d in [0,3]: arrow(pos+Vector2(Ice.DIR[d])*(27+roundf(sin(t*5)*2)),d)
	for fx in particles:
		star(fx[0].x,fx[0].y,1 if fx[3]>.18 else 0,fx[2])

func arrow(pos,d):
	draw_set_transform(pos,d*PI/2)
	for j in range(-5,6):
		rect(2-abs(j),j-1,6,3,NIGHT)
	for j in range(-5,6):
		rect(3-abs(j),j,4,1,GOLD)
	draw_set_transform(Vector2.ZERO)

func play_hud():
	slab(10,8,302,30,Color(NIGHT,.88),4)
	label(Ice.DISTRICTS[chapter] if not daily else day,22,12,CYAN,1,0,2)
	label(("%02d "%(number+1) if not daily else "")+ice.title,22,21,SNOW,2)
	slab(323,8,256,30,Color(NIGHT,.88),4)
	blit(sprites.mail,334,17)
	label("%d/%d"%[count_mail(),ice.letters.size()],357,16,GOLD,2)
	rect(400,14,1,18,BLUE)
	label("Slides",409,20,PALE)
	label(str(inputs.length()),453,16,SNOW,2 if inputs.length()<4 else 1)
	blit(sprites.stamp,502,17)
	label("Par",520,20,SUN)
	label(str(ice.par),555,16,GOLD,2,1)
	hits[3]=Rect2(585,8,44,30)
	slab(585,8,44,30,NIGHT,4)
	for x in [601,610]: rect(x,17,4,12,SNOW)
	var help=notice
	if help=="":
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
		label(["Slide","Undo","Restart","Hint","Pause"][i],x+w+7,334,SNOW)
		if i in [1,2,3]: hits[i-1]=Rect2(x-4,324,82 if i==1 else 95,26)
	hits[4]=Rect2(477,324,106,26)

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
		["Stamps","Match par for gold. Earn new hat colors."],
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
	panel(191,64,258,232)
	title_text("Paused",320,89,SNOW,2,1)
	for i in 5:
		option(i,["Resume","Restart route","Settings","Route book","Main menu"][i],219,124+i*30,202)

func receipt():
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
