## Two rows of five hand-drawn 64px stamps. Shared by the two editions.
extends RefCounted
const INK="14213d"
const WHITE="fff7dd"
const RED="eb4943"
const GOLD="ffc657"
const PEACH="ff9276"
const SEA="1a8489"
const SKY=["3498aa","ed9162","657dc8","a06ab1","4160a1"]
var image=Image.create(320,128,false,Image.FORMAT_RGBA8)
var ox:int
var oy:int

func box(x,y,w,h,c):
	image.fill_rect(Rect2i(x+ox,y+oy,w,h).intersection(Rect2i(ox,oy,64,64)),Color(c))

func oval(x,y,w,h,c):
	for j in range(-h,h+1):
		var r=floori((w+.45)*sqrt(1.0-pow(j/(h+.4),2)))
		box(x-r,y+j,2*r+1,1,c)

func disc(x,y,w,h,c):
	oval(x,y,w+2,h+2,INK)
	oval(x,y,w,h,c)

func knit(c,d):
	disc(31,7,5,5,WHITE)
	disc(30,21,17,12,d)
	for x in range(20,44,6): box(x,13,2,7,c)
	box(9,18,45,9,INK)
	box(11,20,41,5,c)
	for x in range(13,49,5): box(x,20,2,5,d)

func portrait(i,blink):
	ox=i*64
	oy=blink*64
	box(0,0,64,64,SKY[i])
	for j in 22:
		var x=(37*j+6)%64
		var y=(11*j+9)%56
		box(x,y,1,1,WHITE)
		if j%4==0:
			box(x-1,y,3,1,WHITE)
			box(x,y-1,1,3,WHITE)
	box(0,49,64,15,"91e0db")
	for j in 9: box((j*37)%64,50+j*3%13,10,1,WHITE)
	var coat=[GOLD,SEA,RED,"7054a2","244575"][i]
	var fur=["b1ccda","ab5936",INK,INK,"c0d3e4"][i]
	disc(30,67,24,20,coat)
	for x in [17,42]: box(x,56,4,8,WHITE if i==1 else INK)
	box(29,55,4,9,INK)
	box(30,59,3,3,GOLD)
	disc(30,51,21,5,RED if i in [0,4] else WHITE)
	if i==1:
		for x in [12,48]:
			disc(x,26,6,6,fur)
			oval(x,26,4,4,"713740")
	disc(30,33,21,18,fur)
	oval(30,39,20,11,fur)
	if i in [2,3,4]:
		for x in [22,39]: oval(x,36,11,13,WHITE)
		oval(31,43,14,7,WHITE)
	else:
		oval(31,42,13,8,"ffdeae" if i==1 else WHITE)
	if i==0: knit(GOLD,"de812b")
	if i==1:
		for x in [19,31,43]: disc(x,15,8,7,WHITE)
		box(17,15,29,8,WHITE)
		box(13,20,36,6,INK)
		box(15,20,32,4,WHITE)
	if i==2:
		disc(29,15,22,8,WHITE)
		box(11,17,39,7,INK)
		oval(36,23,17,3,INK)
		box(13,18,34,2,GOLD)
		disc(31,16,3,3,GOLD)
	if i==3:
		disc(24,15,20,7,"563779")
		oval(23,13,17,5,"ab76de")
		oval(19,7,3,3,INK)
		box(19,20,25,3,INK)
		box(28,31,6,2,INK)
		for x in [21,41]: disc(x,33,7,7,"d6f6ed")
	if i==4:
		disc(30,15,20,8,"244575")
		box(12,16,37,8,INK)
		box(14,17,33,2,GOLD)
		box(24,10,13,8,WHITE)
		for k in 5:
			box(24+k,10+k,2,1,RED)
			box(35-k,10+k,2,1,RED)
		for x in [22,40]:
			oval(x,34,8,8,"d1a26a")
			oval(x,34,7,7,GOLD)
	for x in [22,40]:
		if blink: box(x-2,34,6,2,INK)
		else:
			oval(x,33,2,3,INK)
			box(x-1,31,2,2,WHITE)
		box(x-5 if x<30 else x+2,41 if i>=3 else 39,5,2,PEACH)
	if i in [0,1]:
		for j in 3:
			box(3-j,40+3*j,13,1,INK)
			box(46,40+3*j,13+j,1,INK)
		oval(31,39,4,2,INK)
		box(30,40,2,4,INK)
		for x in [27,32]: box(x,44,3,1,INK)
		for x in [24,36]: box(x,42,1,1,INK)
	else:
		if i==2:
			disc(38,40,9,5,RED)
			oval(33,40,4,5,GOLD)
			box(32,41,14,1,INK)
		else:
			for j in 7:
				box(25+j,37+j,13-2*j,1,INK)
				if j<5: box(27+j,38+j,9-2*j,1,GOLD if j<3 else RED)

func render():
	for i in 5:
		for blink in 2: portrait(i,blink)
	return image
