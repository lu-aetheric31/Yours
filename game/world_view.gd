extends "res://game/pocket_view.gd"
const World=preload("res://game/world.gd")
const Islands=preload("res://game/islands.gd")
const WATER=Color("16476c")
var island_sheet:ImageTexture
var island=0
var history_step=0
var map_return="menu"
var map_cursor=0
var previous_stage=-1

func region_id():
	return chapter if wing_mode else 16+chapter

func region_point(i):
	var xy=World.POINTS[i]
	return Vector2(xy[0],xy[1])

func paint_island(i,stage,x,y,zoom=1.0,tint=Color.WHITE):
	if not island_sheet: island_sheet=ImageTexture.create_from_image(Islands.new().render())
	draw_texture_rect_region(island_sheet,Rect2(x-36*zoom,y-30*zoom,72*zoom,60*zoom),Rect2(i*72,stage*60,72,60),tint)

func map_button(id,text,x,y,w,h,ink=BLUE):
	hits[id]=Rect2(x,y,w,h)
	slab(x,y+2,w,h,NIGHT,3)
	slab(x,y,w,h,ink,3)
	label(text,x+w*.5,y+floor((h-7)/2.0),NIGHT if ink==GOLD else SNOW,1,1)

func ocean(x,y,w,h,t):
	for k in 32:
		rect(x,y+floor(k*h/32.0),w,ceil(h/32.0),DEEP.lerp(WATER,sin(k*PI/32)))
	for k in 165:
		var px=x+6+posmod(k*97+int(4*sin(t*.54+k)),w-20)
		var py=y+4+posmod(k*71+k*k*3,h-8)
		rect(px,py,3+k%9,1,Color(CYAN,.09+.05*sin(k+t*1.7)))
		if k%4==0: rect(px-2,py+2,5,1,Color(CYAN,.09))

func world_map(t):
	rect(0,0,640,360,NIGHT)
	ocean(5,39,384,283,t)
	var total=0
	var towns=0
	var records=[]
	for i in 20:
		var r=World.info(book,i)
		records.append(r)
		total+=r.count
		if r.stage==3: towns+=1
		if i>0 and World.campaign(i-1)==r.campaign:
			var a=region_point(i-1)
			for j in range(3,10):
				var p=a.lerp(region_point(i),j/12.0)
				rect(p.x-1,p.y+4,3,2,Color("527499") if r.locked else GOLD)
	if towns==20: festival(t)
	label("World map",14,13,SNOW,2)
	blit(sprites.mail,164,14)
	label("%d / 168"%total,188,16,SUN)
	label("%d / 20 restored"%towns,376,16,FOAM,1,2)
	for i in 20:
		var p=region_point(i)
		var r=records[i]
		if i==island:
			for j in 48:
				var a=TAU*j/48
				var q=p+Vector2(35*cos(a),19*sin(a)+9)
				rect(q.x-1,q.y-1,3,3,GOLD)
			arrow(p+Vector2(0,-23+round(sin(t*4)*2)),1)
		paint_island(i,r.stage,p.x,p.y,1.0,Color("7293ac") if r.locked else Color.WHITE)
		var chip=GOLD if i==island else (FOAM if r.stage==3 else PALE)
		slab(p.x-17,p.y+19,34,11,NIGHT,2)
		if r.locked:
			slab(p.x-4,p.y+23,9,6,FADE,1)
			rect(p.x-3,p.y+20,7,4,FADE)
			rect(p.x-1,p.y+21,3,2,NIGHT)
		else: label("%d/%d"%[r.count,r.total],p.x,p.y+21,chip,1,1)
		hits[i]=Rect2(p.x-33,p.y-25,66,56)
	var r=records[island]
	var stage=posmod(r.stage-history_step,r.stage+1)
	slab(395,8,237,342,PAGE,5)
	for j in 17: rect(402+13*j,13,9,3,RASPBERRY if j%2 else PETROL)
	label(World.CAMPAIGNS[r.campaign],514,24,PETROL,1,1,2)
	label(World.name_of(island),514,39,NIGHT,2,1)
	slab(405,60,217,125,DEEP,3)
	ocean(407,62,213,121,t)
	paint_island(island,stage,514,119,2)
	if stage==3:
		for j in 6:
			star(427+j*34,80+posmod(j*37,20),2+int(sin(t*2+j)>.4),GOLD)
	var caption=["Before the mail","First parcel","Halfway","Restored"][stage]
	label(("Archive   /   "+caption) if history_step else caption+"   /   "+str(r.count)+" of "+str(r.total),514,194,PETROL,1,1)
	label(World.NOTES[island][stage],514,209,NIGHT,1,1)
	for k in r.total:
		var x=514+(k-(r.total-1)*.5)*18
		slab(x-7,225,14,8,PETROL if k<r.count else Color("d8cba9"),1)
		if k in [0,r.total/2-1,r.total-1]: rect(x-2,227,4,4,GOLD if k<r.count else WOOD_INK)
	var next=[1,r.total/2,r.total,r.total][r.stage]
	var line="Next change at %d deliveries"%next if next>1 else "First delivery brings supplies"
	if r.stage==3: line="All deliveries complete"
	if r.locked: line="Finish "+World.name_of(island-1)+" first"
	label(line,514,242,PETROL,1,1)
	if r.locked:
		label("Route locked",514,267,BLUE,1,1)
	else:
		var n=r.target+1-(World.STARTS[r.campaign]*8 if island<16 else 0)
		var travel="Open book" if r.stage==3 else "Sail to route %02d"%n
		map_button(20,("A  " if pad else "Enter  ")+travel,408,257,211,25,GOLD)
	if r.stage<3: map_button(21,("LB" if pad else "Q")+"  Book",408,291,101,22)
	if r.stage==3: label("Island log",457,299,PETROL,1,1)
	if r.stage:
		map_button(22,("X" if pad else "Z")+("  Earlier" if history_step<r.stage else "  Today"),517,291,102,22)
	else: label("No history yet",568,299,BLUE,1,1)
	map_button(23,"B  Back" if pad else "Esc  Back",408,320,211,21)
	label("Island festival" if towns==20 else "Select an island",15,337,SUN if towns==20 else SNOW)
	label("D-pad to explore" if pad else "Arrows to explore",379,337,CYAN,1,2)

const WOOD_INK=Color("927551")

func world_badge(t):
	var i=region_id()
	var r=World.info(book,i)
	var changed=previous_stage>=0 and previous_stage<r.stage
	var reveal=changed and page_age<.8 and not book.prefs[3]
	slab(10,97,134,157,NIGHT,4)
	slab(12,99,130,153,DEEP,4)
	label("Island changed" if changed else "Island post",77,109,GOLD if changed else CYAN,1,1)
	paint_island(i,r.stage if not reveal else previous_stage,77,158,1.5)
	if reveal:
		# Uncover the new skyline from the pier up, in whole pixel rows.
		var cut=60-2*roundi(30*smoothstep(.12,.8,page_age))
		var y=113+cut*1.5
		if cut<60:
			rect(23,y,108,203-y,DEEP)
			draw_texture_rect_region(island_sheet,Rect2(23,y,108,203-y),Rect2(i*72,r.stage*60+cut,72,60-cut),Color.WHITE)
			for k in 9: star(36+k*10,y+sin(t*12+k)*3,1+k%2,SUN)
	elif changed:
		for k in 5: star(34+21*k,132+sin(k*6.9+t)*5,2,GOLD)
	label(World.name_of(i),77,203,SNOW,1,1)
	map_button(40,"Y  World map" if pad else "M  World map",18,219,118,24)

func festival(t):
	for k in 4:
		var u=fmod(t*.63+k*.27,1.0)
		var origin=Vector2([84,226,307,159][k],[140,221,87,283][k])
		for j in 10:
			var angle=j*PI*.2+k
			var p=origin+Vector2(cos(angle),sin(angle))*(5+15*u)+Vector2(0,8*u*u)
			rect(p.x,p.y,2,2,Color([GOLD,FOAM,CORAL,SNOW][k],1.0-u))
