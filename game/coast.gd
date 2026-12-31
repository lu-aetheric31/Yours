## Paint each coast once at native pixel resolution. Live ripples, snow
## and lights are composited by the scene on top of this plate.
extends RefCounted
const PALETTES = [
	["101c4e","367caa","feb18d","48ffdc","3f5c90","153463","3189a9","0d2248"],
	["27184f","ab5286","ffd789","ff9765","815586","392f65","a15377","231944"],
	["081536","135a82","79dddf","40ffd5","377cb0","163a64","237c98","081835"],
	["141337","523a92","ec94ba","af7eff","544787","242054","5451a2","151338"],
	["090e32","1c4169","63bab5","77fac1","28556b","10254e","146169","080d27"],
	["191547","77315f","ffa370","ffbe79","73537b","2b1c52","a95253","160d39"],
	["103c61","47a3b0","ffe59d","8cffda","528591","275572","257f98","0b2445"],
	["39204e","bf5863","ffcc77","f6b4ad","904762","502e50","98485a","241d3c"],
	["072849","166ba3","bfeec8","80ffc1","466aac","193364","166588","091b3e"],
	["241153","854caf","f9a4be","ff83da","93569b","35185a","644390","1c1744"],
	["142252","5475ae","ffdc94","ffb968","827ba1","2f3762","37699d","09173c"],
	["091b50","2f8d9d","d8ffdd","62fff4","5e93b3","233866","146f96","101937"],
	["261549","8e4068","ff9651","ff9c96","ab607b","392254","983b58","21163e"],
	["0d3055","237f95","ffcb87","7cffd7","618a9f","194569","208397","0d263f"],
	["271755","98508f","ffc971","f99195","97598b","431c59","93416d","21113e"],
	["0a1745","3055ac","94ecfb","8ba0ff","52629a","292859","255aa1","0b1443"]
]
const INK=Color("101936")
const ICE=Color("c0efff")
var img:Image
var rng=RandomNumberGenerator.new()
var pal=[]
var horizon:int
var night:bool
var big:bool

func dot(x:int,y:int,c:Color):
	if x>=0 and x<640 and y>=0 and y<360:
		img.set_pixel(x,y,c)

func band(x:int,y:int,w:int,h:int,c:Color):
	if w>0 and h>0:
		img.fill_rect(Rect2i(x,y,w,h).intersection(Rect2i(0,0,640,360)),c)

func glow(cx,cy,r,c,power):
	for x in range(maxi(cx-r,0),mini(640,cx+r)):
		for y in range(maxi(cy-r,0),mini(360,cy+r)):
			var t = maxf(0.0,1.0-Vector2(x-cx,y-cy).length()/r)
			if t>0: dot(x,y,img.get_pixel(x,y).lerp(c,t*t*power))

func paint(ch:int,menu:bool):
	img=Image.create(640,360,false,Image.FORMAT_RGB8)
	rng.seed=12291+ch*13
	big=menu
	night=(ch>1 and ch<6) or ch>=8
	horizon=213 if menu else 126
	for hex in PALETTES[ch]: pal.append(Color(hex))
	var moonx=477 if menu else 551
	var moony=70 if menu else 53
	var mr=23 if menu else 13
	for y in horizon:
		var t=float(y)/horizon
		var sky=pal[0].lerp(pal[1],pow(t,.87)).lerp(pal[2],pow(t,3.9))
		band(0,y,640,1,sky)
	# Soft pleated curtains of polar light.
	if night or menu:
		for k in 2:
			for x in 640:
				var m=x*.013+k*.52
				var edge=round(horizon*(.22+.14*k+.13*cos(m)+.064*sin(2*m+.6)+.033*cos(m*3)))
				var alpha=(.39+.17*sin(x*.042)+rng.randf()*.1)*(.8+.2*sin(m*2))
				if k: alpha*=.55
				for j in range(-4,77):
					var y=int(edge)-j
					if y<0 or y>=horizon: continue
					var col=pal[3].lerp(Color("8981ff"),clampf(float(j)/50,0,1))
					var amount=alpha*(1-j/78.0)**2 if j>=0 else alpha*(1+j/5.0)**2
					dot(x,y,img.get_pixel(x,y).lerp(col,amount))
	for i in 200:
		var x=rng.randi_range(0,639)
		var y=rng.randi_range(0,int(horizon*.7))
		var c=img.get_pixel(x,y).lerp(ICE,rng.randf_range(.18,.94))
		dot(x,y,c)
		if i%19==0:
			band(x-1,y,3,1,c)
			band(x,y-1,1,3,c)
	glow(moonx,moony,mr*4,Color("fffcc2"),.52)
	for j in range(-mr,mr+1):
		var w=roundi(sqrt(mr*mr-j*j))
		band(moonx-w,moony+j,w*2+1,1,Color("fff3c8") if j<mr-4 else Color("ffdca3"))
	for a in [[-8,-5,4],[4,11,3],[-11,2,2],[10,-3,2]]:
		band(moonx+a[0],moony+a[1],a[2]*2,a[2],Color("ffe6b0"))
	for i in 20:
		var x=rng.randi_range(0,640)
		var y=rng.randi_range(int(horizon*.47),int(horizon*.82))
		var c=img.get_pixel(x%640,y).lerp(pal[2],.35)
		band(x,y,rng.randi_range(12,74),2,c)
		band(x-9,y+3,rng.randi_range(8,36),1,c)
	# Faceted snow ridgelines.
	for layer in 2:
		var base=pal[4].lerp(pal[5],layer*.56)
		var sky=pal[2].lerp(ICE,.4)
		var top=base.lerp(sky,.68-.16*layer)
		var shadow=base.lerp(ICE,.26-layer*.1)
		var x=-50
		while x<751:
			var h=rng.randi_range(int(horizon*.23),int(horizon*.52))*(1.0-.25*layer)
			if abs(x-moonx)<60: h*=.64
			var w=int(h*rng.randf_range(1.02,1.7))
			for dx in range(-w,w+1):
				var taper=1.0-absf(dx)/w
				var fold=sin(dx*.26)*2+sin(dx*.07)*3+sin(dx*.9)*1.1
				var y=horizon-int(h*taper+fold+rng.randf_range(-1,1))
				var lit=dx>0 if x<moonx else dx<0
				var face=base.lerp(shadow,.32) if lit else base
				band(x+dx,y,1,horizon-y,face)
				var cap=int(h*(.28+.18*sin(dx*.14)+.06*cos(dx*.61)+.05*rng.randf()-.44*(1-taper)))
				band(x+dx,y,1,mini(horizon-y,cap),top if lit else shadow)
				if dx%6==0 and cap>1: band(x+dx,y+cap,1,3,shadow)
			x+=rng.randi_range(59,129)
	# Forest and village receding into the bay.
	for x in 640:
		var dist=minf(1.0,absf(x-moonx)*.009)
		var h=int((10+6*sin(x*.031)+3*cos(x*.084)+rng.randf_range(0,5))*dist)
		band(x,horizon-h,1,h,pal[5])
		if rng.randf()<.23:
			pine(x,horizon-h+4,rng.randi_range(5,15),pal[5],false)
	for k in range(22):
		var x=rng.randi_range(0,640)
		if abs(x-moonx)<46: continue
		var y=horizon-rng.randi_range(3,10)
		band(x,y,6,horizon-y,pal[5])
		band(x-1,y,8,1,peak_color())
		band(x+1,y+2,1,2,Color("ffb268"))
		band(x+4,y+2,1,2,Color("ffdd87"))
	lighthouse(334 if menu else 81,horizon,1 if menu else .76)
	for x in 640:
		var h=int(5+sin(x*.12)*2+sin(x*.035)*3)
		if x<172 or x>548:
			band(x,horizon-h,1,h,pal[5])
			band(x,horizon-h,1,2,peak_color())
	# Dark water and jittered reflections.
	for y in range(horizon,360):
		var d=y-horizon
		var t=float(d)/(360-horizon)
		var c=pal[6].lerp(pal[7],pow(t,.75))
		var shimmer=rng.randf_range(.65,1.25)
		var offset=int(sin(y*.45)*6+rng.randf_range(-6,6))
		for x in range(0,640,2):
			var col=c
			if d<90:
				var sx=clampi(x+offset+rng.randi_range(-2,2),0,639)
				var sy=clampi(horizon-d-1+rng.randi_range(-3,3),0,horizon-1)
				col=c.lerp(img.get_pixel(sx,sy),.54*pow(1-d/90.0,2))
			if abs(x-moonx-offset)<(mr+12*t)*shimmer and rng.randf()<.68:
				col=col.lerp(Color("ffefb9"),.54*(1-t)*shimmer)
			band(x,y,2,1,col)
	for i in 650:
		var x=rng.randi_range(0,639)
		var y=rng.randi_range(horizon+2,359)
		var base=img.get_pixel(x,y)
		band(x,y,rng.randi_range(2,18),1,base.lerp(ICE if i%2==0 else INK,rng.randf_range(.05,.24)))
	if menu:
		for x in 640:
			var opacity=.59*smoothstep(323,70,x)+.16
			for y in 360:
				dot(x,y,img.get_pixel(x,y).lerp(INK,opacity*.79))
		ledge(252,285,405,1)
		for i in 42:
			var x=rng.randi_range(260,636)
			var h=rng.randi_range(4,26)
			var y=309+int(4*sin(x*.05))
			band(x,y,2,h,Color("518bb9"))
			band(x,y,1,h-3,Color("9ad5ef"))
			band(x+2,y,1,int(h*.4),Color("6eb2de"))
		for t in [[622,292,159],[574,284,89],[607,289,111],[642,287,87],[561,287,47]]:
			pine(t[0],t[1],t[2],INK,true)
		for x in range(262,640):
			var y=289+int(sin(x*.013)*5+sin(x*.055)*3)
			band(x,y,1,6,ICE)
		for i in 24:
			var x=rng.randi_range(283,632)
			band(x,296+rng.randi_range(0,12),rng.randi_range(1,13),1,Color("72b5e3"))
	else:
		for p in [[113,192,32],[508,225,26],[93,266,47],[537,167,34]]:
			var x=p[0]
			var y=p[1]
			var w=p[2]
			band(x-4,y+6,w+7,1,pal[6])
			band(x,y,w,4,pal[5])
			band(x+1,y,w-4,2,peak_color())
			band(x+4,y-2,w-12,3,ICE)
			band(x+9,y-4,w-21,2,ICE)
		for p in [[-53,205,130],[568,244,120],[-33,313,111],[543,340,143]]:
			ledge(p[0],p[1],p[2],0)
		for p in [[6,204,96],[35,204,61],[52,206,34],[630,244,117],[594,244,55],[610,245,79],[13,313,66],[617,340,72],[579,340,39]]:
			pine(p[0],p[1],p[2],INK,true)
	if ch in [4,5]:
		# Little fishing skiffs following the lights back to port.
		for boat in [[48,157],[568,189],[91,245],[462,197]]:
			var x=boat[0]
			var y=boat[1]
			for j in 5: band(x-13+j,y+j,27-2*j,1,INK)
			band(x-10,y,21,1,Color("d16944"))
			band(x-1,y-19,2,20,INK)
			for j in 10: band(x+1,y-17+j,1+j,1,peak_color())
			band(x-6,y-5,4,5,INK)
			band(x-5,y-4,2,3,Color("fff399"))
			glow(x-5,y-3,13,Color("ffb549"),.74)
			for j in 9:
				band(x-8+int(sin(j*2)*3),y+7+j*2,8-j/2,1,img.get_pixel(x,y+8).lerp(Color("ffb244"),.65-j*.06))
	if ch>=13:
		# The tailor's windmills and a line of quilts drying over the water.
		for item in [[46,133,30],[124,117,16],[430,125,19],[595,137,26]]:
			var x=item[0]
			var y=item[1]
			var size=item[2]
			var cloth=[Color("48d8b6"),Color("f16769"),Color("ba97e8")][ch-13]
			for k in range(9):
				band(x-30+k*2,y+k,61-4*k,1,INK)
				if k<3: band(x-30+k*2,y+k,61-4*k,1,ICE)
			for k in size:
				var w=size/4+k/6
				band(x-w-2,y-size+k,2*w+5,1,INK)
				band(x-w,y-size+k,w+1,1,Color("f1c899"))
				band(x+1,y-size+k,w,1,Color("b86855"))
			for k in 9:
				band(x-size/3-4+k,y-size-k,2*(size/3+4-k)+1,1,INK)
				band(x-size/3-3+k,y-size-k-1,3,1,ICE)
			band(x-5,y-11,7,11,INK)
			band(x-3,y-9,3,6,Color("ffde76"))
			glow(x-2,y-7,11,Color("ffb455"),.67)
			for arm in 4:
				var a=.36+ch*.16+arm*PI/2+size*.1
				for k in range(size+1):
					var px=x+roundi(k*cos(a))
					var py=y-size-roundi(k*sin(a))
					band(px-1,py-1,3,3,INK)
					if k>size/3:
						for u in range(1,1+size/5):
							band(px+int(u*sin(a)),py+int(u*cos(a)),2,2,cloth if k%8<3 else Color("fff0bd"))
			band(x-3,y-size-3,7,7,INK)
			band(x-1,y-size-1,3,3,Color("ffca59"))
			for k in 13:
				band(x-8+roundi(sin(k*1.3)*4),y+11+2*k,15-k,1,pal[6].lerp(ICE,.34-k*.019))
		for k in 124:
			var y=164+int(16*sin(PI*k/124))
			band(k,y,1,2,INK)
			if k%16 in range(2,14):
				band(k,y+2,1,11,[Color("eb645c"),ICE,Color("32c9ae")][(k/16)%3])
				if k%16 in [4,8,12]: band(k,y+7,1,5,Color("ffcb62"))
	elif ch>=10:
		# Moored mail balloons over the ropewalks.
		for balloon in [[41,99,14],[592,92,19],[123,68,8],[460,75,9]]:
			var x=balloon[0]
			var y=balloon[1]
			var r=balloon[2]
			var hue=Color("46b8dc") if ch==11 else Color("f16b53")
			for j in range(-r,r+1):
				var w=roundi(sqrt(r*r-j*j)*(1-.36*maxf(0,float(j)/r)))
				band(x-w-1,y+j,w*2+3,1,INK)
				band(x-w,y+j,w*2+1,1,hue.darkened(.22))
				band(x-w*.72,y+j,1+w*1.27,1,Color("ffe7aa"))
				band(x-w*.33,y+j,1+w*.59,1,hue)
				if j<-r*.25: dot(x-w/2,y+j,Color("fffbdf"))
			for k in 7:
				dot(x-4+k/4,y+r+k,INK)
				dot(x+4-k/4,y+r+k,INK)
			band(x-4,y+r+6,9,5,INK)
			band(x-3,y+r+6,7,2,Color("eea365"))
			glow(x,y+r+5,9,Color("ffe3aa"),.6)
			band(x-1,y+r+4,3,2,Color("fff5ac"))
	elif ch>=8:
		# The bay's paired printing houses and their reflected window lights.
		for place in [[43,198],[87,310],[607,240]]:
			var x=place[0]
			var y=place[1]
			for j in [-1,1]:
				var xx=x+j*9
				var h=14 if j<0 else 20
				band(xx-7,y-h,15,h,pal[4])
				band(xx-7,y-h,5,h,pal[5])
				band(xx+3,y-h-9,3,9,INK)
				for k in 9:
					band(xx-10+k,y-h-k,21-2*k,1,INK)
					band(xx-10+k,y-h-1-k,5,1,ICE)
				for wx in [-4,3]:
					band(xx+wx,y-h+4,3,5,Color("ffc079"))
					glow(xx+wx+1,y-h+5,10,Color("ffbb76"),.52)
				band(xx-2,y-6,4,7,INK)
			band(x-22,y,46,3,INK)
			band(x-22,y,46,1,ICE)
			for k in 16:
				band(x-13+(k%2)*17+int(sin(k*1.75)*3),y+6+k*2,10-k/2,1,pal[6].lerp(Color("ffe494"),.55-.03*k))
	elif ch>=6:
		# Three distant whale tails breaking the waterline.
		for loc in [[49,157],[537,150],[86,262]]:
			var x=loc[0]
			var y=loc[1]
			for k in 5: band(x-18+k*2,y+k,36-4*k,1,peak_color() if k%2==0 else pal[6])
			for sign_x in [-1,1]:
				for j in 17:
					var h=3+int(5*sin(PI*j/17))
					band(x+j*sign_x,y-7-j/2,2,h,INK)
					if j>4: dot(x+j*sign_x,y-7-j/2,peak_color())
				for k in 4: dot(x+(7+k*3)*sign_x,y-2-k%2*2,ICE)
			band(x-3,y-6,7,7,INK)
	return ImageTexture.create_from_image(img)

func peak_color():
	return pal[4].lerp(ICE,.48)

func pine(x,y,h,c,snow):
	var w=maxi(1,int(h*.042))
	band(x-w,y-h,2*w,h,c)
	for k in 5:
		var top=y-h+int(k*.13*h)
		var depth=maxi(int(h*(.21+.036*k)),2)
		var width=h*(.087+k*.027)
		for dx in range(-int(width),int(width)+1):
			var t=absf(dx)/width
			var start=top+int(depth*(.16*t+.64*sqrt(t))+rng.randf_range(0,h*.018))
			var end=top+int(depth*(.87+.13*t)+rng.randf_range(0,h*.022))
			band(x+dx,start,1,end-start,c)
			if snow:
				var thickness=int((end-start)*(.38+.12*sin(dx*.63)))
				band(x+dx,start,1,thickness+1,Color("5787bd") if dx>0 else Color("84c5e5"))
				band(x+dx,start,1,int(thickness*.48),ICE if dx>0 else Color("e9faff"))

func lighthouse(x,y,s):
	for j in int(59*s):
		var w=int((11-j*.09)*s)
		var hue=Color("df594e") if (int(j/(13*s))%2) else Color("ffe0bb")
		band(x-w,y-j,2*w,1,hue)
		band(x-w,y-j,int(w*.8),1,hue.lerp(pal[5],.45))
		if int(j/s)%18 in [5,6,7,8,9]:
			band(x+1,y-j,2,1,pal[5])
	y-=int(59*s)
	band(x-10,y-2,20,4,INK)
	band(x-7,y-12,14,10,INK)
	band(x-5,y-11,10,8,Color("ffe16f"))
	band(x-1,y-11,2,8,Color("fffcdc"))
	for k in 7: band(x-9+k,y-12-k,18-k*2,1,Color("d84f46"))
	band(x-1,y-23,2,6,INK)
	glow(x,y-7,28,Color("ffc05b"),.64)

func ledge(x,y,w,large):
	for j in w:
		var edge=mini(j,w-j)
		var top=y+int(sin(j*.058)*2+sin(j*.022)*3)+maxi(0,10-int(edge*.54))
		var depth=95 if large else int(19+edge*.34+sin(j*.16)*4)
		if large and j<26: depth=17+int(3*j+sin(.4*j)*6)
		var c=pal[5].lerp(INK,.65+.28*sin(round(j/8.0)*1.41))
		band(x+j,top,1,depth,c)
		band(x+j,top,1,9+large*16+int(sin(j*.33)*3+sin(j*.13)*4),Color("5b91c3"))
		band(x+j,top,1,6+large*14+int(sin(j*.23)*2),ICE)
		band(x+j,top,1,4+large*8,Color("e5fbff"))
