extends "res://game/world_view.gd"

const Portraits=preload("res://game/portraits.gd")
var cast_sheet:ImageTexture

func portrait_stamp(person,x,y,scale_px,t):
	if not cast_sheet: cast_sheet=ImageTexture.create_from_image(Portraits.new().render())
	var side=64*scale_px
	var blink=fmod(t+person*.83,4.6)>4.42
	slab(x-7,y-7,side+14,side+14,SNOW,2)
	for j in range(0,side,10):
		for edge in [-7,side+4]:
			rect(x+j,y+edge,4,3,DEEP)
			rect(x+edge,y+j,3,4,DEEP)
	draw_texture_rect_region(cast_sheet,Rect2(x,y,side,side),Rect2(person*64,64 if blink else 0,64,64))

func story_postmark(t):
	var who=Winter.SCENES[episode][1]
	slab(16,92,128,166,DEEP,4)
	portrait_stamp(who,48,111,1,t)
	label(Winter.CAST[who][0],80,196,SUN,1,1)
	for j in 2: label(Winter.DISPATCHES[episode][j],80,217+j*14,SNOW,1,1)

func story_line(line):
	if not line.begins_with("@"): return line
	var i=int(line.substr(1))
	return Winter.ANSWERS[i][maxi(0,book.replies[i%3])]

func story_page(t):
	var scene=Winter.SCENES[episode]
	var who=scene[1]
	var reply=scene[4]
	var last=episode==Winter.ROUTES.size()
	var unlocked=book.winter_page()
	slab(16,13,608,42,NIGHT,5)
	label("The Last Winter Post",31,27,SUN,2)
	for n in Winter.SCENES.size():
		var x=298+n*24
		if n<=unlocked: hits[50+n]=Rect2(x,21,23,27)
		var active=n==episode
		slab(x,21,21,25,GOLD if active else PETROL if n<unlocked else BLUE if n==unlocked else DEEP,2)
		if n<=unlocked: label("%02d"%(n+1) if n<12 else "*",x+11,30,NIGHT if active else SNOW,1,1)
		else: rect(x+9,32,4,3,BLUE)
	slab(16,67,608,230,NIGHT,6)
	slab(16,64,608,230,DEEP,6)
	portrait_stamp(who,36,82,3,t)
	slab(40,238,184,32,NIGHT,3)
	label(Winter.CAST[who][0],132,243,SUN,2,1)
	label(Winter.CAST[who][1],132,260,CYAN,1,1)
	slab(249,71,368,216,PAGE,4)
	for j in 35:
		rect(258+j*10,75,7,3,RASPBERRY if j%2 else BLUE)
	label("Final letter" if last else "Chapter %02d   /   %s"%[episode+1,Wings.REGIONS[chapter]],267,90,PETROL)
	if not last and book.winter_best[episode]: label("Best %d"%book.winter_best[episode],598,90,RASPBERRY,1,2)
	label("For the courier" if last else Winter.ROUTES[episode][0],267,108,DEEP,2)
	for j in scene[2].size():
		var y=139+j*18
		rect(267,y+10,330,1,Color("ecdcb1"))
		label(story_line(scene[2][j]),267,y,RASPBERRY if last and j==6 else NIGHT)
	if not last:
		var status="Resume delivery" if book.winter_paths[episode] else "Replay delivery" if book.winter_best[episode] else "Start delivery"
		if reply>=0:
			label("Your reply   /   "+status,267,262,PETROL)
			for j in 2: option(j,Winter.REPLIES[reply][j],249+j*188,307,180,32)
		else: option(0,status,249,307,368,32)
		label("Par %d"%Winter.ROUTES[episode][2],598,262,WOOD_INK,1,2)
	else:
		label("12 of 12 delivered",267,267,PETROL)
		option(0,"Close letter",249,307,368,32)
	map_button(2,"Menu",16,307,72,32)
	if episode>0: map_button(3,"LB  <" if pad else "Q  <",96,307,65,32)
	if episode<unlocked: map_button(4,">  RB" if pad else ">  E",169,307,65,32)
