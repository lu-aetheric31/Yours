## Miniature island illustrations. Each 72 x 60 cell is also the close-up
## on a postcard. The browser gets exactly the same sheet at build time.
extends RefCounted
const INK=Color("102541")
const SNOW=Color("fff7df")
const BLUE=Color("92ddea")
const GOLD=Color("ffcd56")
const RED=Color("ed5048")
const WOOD=Color("ac5b39")
const PINE=Color("16726b")
const MINT=Color("4de0ba")
const ROOFS=["f45b49","ef953c","34bfb0","9369c6","ff584c","e45842","418dcc","de8145","8c67cd","ee70ad","e0693f","ee6850","df4261","00b8ac","ea5646","9160d1","369fa8","ef7245","4a98e2","9967d7"]
var sheet=Image.create(72*20,60*4,false,Image.FORMAT_RGBA8)
var ox:int
var oy:int
var roof:Color
var lit:bool

func box(x:int,y:int,w:int,h:int,c:Color):
	if w>0 and h>0:
		sheet.fill_rect(Rect2i(ox+x,oy+y,w,h).intersection(Rect2i(ox,oy,72,60)),c)

func oval(x,y,w,h,c):
	for j in range(-h,h+1):
		var span=roundi(w*sqrt(1.0-float(j*j)/(h*h+.6)))
		box(x-span,y+j,2*span+1,1,c)

func pole(x,y):
	box(x,y-12,2,13,INK)
	box(x+1,y-12,8,5,RED)
	box(x+1,y-12,6,1,SNOW)
	box(x+7,y-11,3,3,GOLD)

func fir(x,y,k):
	box(x-1,y-6,3,8,INK)
	for j in k:
		var r=(j*4/k)+int(j>k*.6)
		box(x-r-1,y-k+j,2*r+3,2,INK)
		box(x-r,y-k+j,2*r+1,1,PINE)
		box(x-r,y-k+j,r+1,1,SNOW if j<3 or j==k/2 else MINT)

func hut(x,y,w,h):
	box(x-w-1,y-h-1,w*2+3,h+3,INK)
	box(x-w,y-h,w*2+1,h,Color("f9b56c"))
	box(x-w,y-h,w/2,h,WOOD)
	box(x-2,y-6,5,7,INK)
	box(x-1,y-5,3,5,GOLD if lit else WOOD)
	for dx in [-w+2,w-4]:
		box(x+dx,y-h+2,4,4,INK)
		box(x+dx+1,y-h+3,2,2,GOLD if lit else BLUE)
	for k in range(w+2):
		var r=w+2-k
		box(x-r-1,y-h-k,2*r+3,2,INK)
		box(x-r,y-h-k,2*r+1,1,roof)
		box(x-r,y-h-k,r,1,roof.darkened(.25))
		box(x-r,y-h-k-1,4,2,SNOW)
		if k%4==1: box(x+2,y-h-k,r-1,1,roof.lightened(.24))

func boat(x,y):
	for k in 5: box(x-10+k,y+k,21-2*k,1,INK if k!=1 else RED)
	box(x-2,y-17,2,18,INK)
	for k in 13:
		box(x,y-15+k,k*3/4+1,1,GOLD if k>9 else SNOW)
		if k>=5: box(x-2-(k-4),y-13+k,k-4,1,roof)

func balloon(x,y):
	box(x-3,y+6,1,7,INK)
	box(x+3,y+6,1,7,INK)
	box(x-3,y+11,7,4,INK)
	box(x-2,y+11,5,2,GOLD)
	for k in [8,7,5,3]:
		oval(x,y,k,9 if k==8 else 8,INK if k==8 else (SNOW if k==5 else roof))
	box(x-4,y-5,3,2,SNOW)

func bloom(x,y):
	box(x,y-5,1,6,PINE)
	box(x+1,y-3,2,2,PINE)
	oval(x,y-5,3,2,Color("cc3571"))
	box(x-1,y-8,3,5,Color("ff80ae"))
	box(x-1,y-6,2,2,GOLD)

func landmark(i):
	match i:
		0,6,13,17:
			hut(35,38,11,12)
			if i==17:
				box(41,15,5,10,INK)
				for k in 3: oval(43+k*3,13-k*4,2+k,2,BLUE)
			elif i==13:
				for k in 20:
					box(36+k,33+int(sin(k*.16)*3),1,1,INK)
					if k%7<5: box(36+k,34+int(sin(k*.16)*3),1,6,RED if k%14<6 else GOLD)
			else:
				box(30,21,11,7,INK)
				box(31,22,9,5,SNOW if i==0 else BLUE)
				for j in 4:
					box(31+j,22+j,1,1,RED)
					box(39-j,22+j,1,1,RED)
		1,4,18:
			for k in 21:
				var r=5+k/6
				box(36-r-1,18+k,2*r+3,1,INK)
				box(36-r,18+k,2*r+1,1,roof if k%10<5 else SNOW)
				box(36-r,18+k,4,1,Color("566190"))
			box(27,12,19,10,INK)
			box(30,13,13,7,GOLD if lit else BLUE)
			box(34,13,4,7,SNOW)
			for k in 8: box(27+k,11-k,19-2*k,1,roof)
			if i==1:
				box(29,21,15,14,INK)
				oval(36,28,4,5,GOLD)
				box(30,31,13,2,GOLD)
				box(35,33,3,2,RED)
		2,15:
			hut(35,37,10,16)
			for a in 4:
				for k in 16:
					var p=Vector2(k,0).rotated(a*PI*.5+.48)
					box(35+p.x,18+p.y,3,3,INK)
					if k>5: box(35+p.x,18+p.y,3,3,SNOW if k%5 else GOLD)
			oval(36,19,3,3,INK)
			oval(36,19,2,2,GOLD)
		3:
			box(33,26,7,19,Color("1e90ae"))
			for x in [23,47]:
				box(x-2,15,6,26,INK)
				box(x,16,3,23,roof)
				pole(x,20)
			for j in 35:
				var y=18+int(sin((j-5)*PI/24)*9)
				if j%4==0: box(18+j,y,1,33-y,WOOD)
				box(18+j,y,1,2,INK)
			box(15,33,42,5,INK)
			box(15,34,42,2,GOLD)
		5,16:
			for n in 7: box(17+n*4,32,3,12,WOOD)
			boat(40,33)
			if i==16: hut(24,33,7,8)
		7,8,12:
			hut(32,38,10,11)
			for x in [39,47]:
				box(x,14,6,21,INK)
				box(x+1,14,3,20,WOOD)
				box(x-1,14,8,3,roof)
				oval(x+1,10,3,2,BLUE)
			oval(37,38,7,4,INK)
			oval(37,37,6,3,roof)
			box(34,35,5,2,GOLD)
		9,19:
			oval(36,30,14,15,INK)
			oval(36,30,12,13,Color("4684bc"))
			oval(33,29,7,11,BLUE)
			box(22,33,29,7,INK)
			box(23,34,27,4,roof)
			if i==19:
				for j in 15: box(35+j,20-j*.6,5,6,INK)
				box(49,11,4,7,GOLD)
			else:
				for x in [27,34,41]: box(x,21,1,13,SNOW)
				for x in [22,32,45]: bloom(x,41)
		10,11:
			if i==10:
				box(26,20,19,18,INK)
				for j in 7: box(27,22+j*2,17,1,SNOW if j%2 else GOLD)
				for y in [17,35]: box(22,y,27,5,WOOD)
			else: balloon(35,17)
		14:
			box(33,20,5,20,INK)
			oval(35,21,12,10,INK)
			oval(35,21,10,8,RED)
			box(23,20,25,11,INK)
			box(25,20,21,9,RED)
			box(28,21,15,3,INK)
			pole(44,18)

func paint(i,s):
	ox=i*72
	oy=s*60
	roof=Color(ROOFS[i])
	lit=s==3
	var w=23+i%5
	var water=Color("38b9cc")
	oval(36,41,w+5,11,Color("195d82"))
	oval(36,40,w+4,10,water)
	for j in 4:
		var x=13+(i*11+j*23)%46
		oval(x,31+(i+j*10)%13,8,8,INK)
		oval(x,28+(i+j*10)%13,7,7,BLUE)
		oval(x,26+(i+j*10)%13,7,6,SNOW)
	oval(36,39,w,10,INK)
	oval(36,37,w-1,10,Color("5285ac"))
	for j in range(18,56,5): box(j,40,2,6,BLUE)
	oval(36,34,w,10,SNOW)
	oval(36,34,w-3,8,Color("9edbbd") if lit else Color("c3edf0"))
	fir(18+i%7,34,12+i%8)
	fir(48+i%5,31,10+i%6)
	if s<2:
		# Unlit landmarks retain their silhouettes before rebuilding.
		match i:
			0,6,13,17:
				box(24,23,22,15,INK)
				box(25,24,20,13,Color("7089a4"))
				box(32,29,6,8,INK)
				for j in 4: box(24+j*6,21+j%2,5,4,SNOW)
				if i==17: box(42,15,4,12,WOOD)
			1,4,7,8,12,18:
				for k in 20:
					var radius=5+k/6
					box(36-radius,17+k,radius*2,1,INK)
					box(37-radius,17+k,radius-1,1,Color("627b9a"))
					if k%7<2: box(37-radius,17+k,radius*2-2,1,roof)
				box(29,15,15,3,SNOW)
				if i in [7,8,12]: box(46,19,4,17,WOOD)
			3,5,16:
				for j in 5:
					box(22+j*6,29-j%2*3,4,12,WOOD)
					box(22+j*6,28-j%2*3,4,2,SNOW)
				if i==3: box(35,25,4,19,water)
				if i==5: box(22,39,26,2,INK)
			2,15:
				hut(35,37,9,14)
				for k in 13: box(36+k,23+k/2,2,4,WOOD)
			9,19:
				oval(35,32,13,12,INK)
				oval(35,30,12,10,Color("6682a2"))
				oval(34,25,10,5,SNOW)
				box(23,32,25,6,INK)
			_:
				box(29,19,3,20,WOOD)
				box(29,19,8,4,roof)
				for k in 4: box(24+k*5,32-k%2*3,5,6,INK)
		if i%2: fir(23,39,10)
	if s>=1:
		for j in 6: box(23,39+j*2,9,2,WOOD if j%2 else Color("ffb75c"))
		box(28,32,11,10,INK)
		box(29,33,9,8,roof)
		box(33,33,2,8,GOLD)
		pole(43,37)
	if s>=2: landmark(i)
	if lit:
		hut(52,40,6,7)
		fir(15,40,11)
		if i in [9,13,15,17]:
			for x in [15,21,43,55]: bloom(x,44)
		elif i in [5,16,4,18]: boat(51,48)
		elif i in [10,11]: balloon(54,14)
		else:
			for k in 33:
				box(18+k,13+int(6*sin(k*.1)),1,1,INK)
				if k%4<3: box(18+k,14+int(6*sin(k*.1)),1,3,GOLD if k%8<4 else RED)
		pole(18,29)
	for k in 5: box(12+(k*17+i*3)%47,52+(k*5+i)%5,3+k%4,1,water)

func render()->Image:
	for i in 20:
		for s in 4: paint(i,s)
	return sheet
