## Cut-paper shapes in the same pixel space as the original courier.
extends "res://game/ink.gd"

const VIOLET = Color("d6abff")
const RASPBERRY = Color("c94759")
const PETROL = Color("11616e")
const PAGE = Color("fff3cd")

func facet(points, color):
	var poly=PackedVector2Array()
	for j in range(0,points.size(),2):
		poly.append(Vector2(points[j],points[j+1]))
	draw_colored_polygon(poly,color)

func glider(p,sz,t,mirror=false,tilt=0.0):
	var accent=Color("aa80ee") if mirror else Color("29bead")
	var shade=Color("7547af") if mirror else PETROL
	var flap=round(3.0*sin(t*5))
	draw_set_transform(p.round(),tilt,Vector2(-sz if mirror else sz,sz))
	# Folded paper tern, with a pointed swallow tail and a wax seal.
	facet([-4,1,1,-10-flap,4,-6,3,2],NIGHT)
	facet([-3,1,1,-8-flap,3,-5,2,1],accent)
	facet([-13,-4,-4,-2,4,-2,7,-6,13,-3,9,-1,5,3,-2,5,-7,2,-13,5,-9,0],NIGHT)
	facet([-11,-3,-4,-1,5,-1,7,-5,10,-3,8,-2,4,2,-2,4,-7,1,-11,3,-8,0],SNOW)
	facet([-9,2,-5,0,5,1,-2,4],accent)
	facet([-2,4,5,1,8,-2,5,2],shade)
	facet([-3,1,-10,-10+flap,0,-7+flap*.5,4,1],NIGHT)
	facet([-3,0,-8,-8+flap,0,-6+flap*.5,3,1],SNOW)
	facet([-8,-8+flap,1,0,-3,0],Color("a2cbe9"))
	facet([8,-3,10,-4,12,-3,9,-2],GOLD)
	rect(6,-4,1,1,NIGHT)
	rect(-2,0,3,3,RASPBERRY)
	rect(-2,0,2,1,CORAL)
	draw_set_transform(Vector2.ZERO)

func buoy(p,rung):
	var x=p.x
	var y=p.y
	slab(x-10,y+5,21,5,PETROL,2)
	slab(x-8,y+4,17,3,FOAM,1)
	if rung:
		slab(x-6,y-7,13,13,PETROL,3)
		for j in 4: rect(x-4+j,y-1+j,2,2,SNOW)
		for j in 6: rect(x-1+j,y+2-j,2,2,SNOW)
		return
	slab(x-3,y-13,7,7,NIGHT)
	rect(x-1,y-11,3,3,GOLD)
	slab(x-7,y-9,15,13,NIGHT,3)
	slab(x-9,y,19,5,NIGHT,1)
	slab(x-5,y-7,11,10,Color("ec843a"),2)
	slab(x-5,y-7,8,9,GOLD,2)
	rect(x-3,y-5,2,4,SUN)
	rect(x-7,y+1,15,2,GOLD)
	rect(x-2,y+5,5,2,NIGHT)
	rect(x-1,y+5,3,1,CORAL)

func spinner(p,t):
	draw_set_transform(p.round(),0)
	slab(-12,-12,25,25,NIGHT,5)
	slab(-10,-10,21,21,Color("873b61"),4)
	for i in 4:
		draw_set_transform(p.round(),i*PI*.5+fmod(t*.7,TAU))
		facet([0,0,0,-10,7,-5,5,-2],SNOW if i%2 else CORAL)
		facet([0,0,0,-10,2,-4],Color("feb181"))
	draw_set_transform(p.round(),0)
	rect(-2,-2,5,5,GOLD)
	draw_set_transform(Vector2.ZERO)

func paper_tile(p,s,vanishing=false):
	var d=int(s/2)
	var x=p.x-d
	var y=p.y-d
	slab(x+1,y+2,s-2,s+3,NIGHT,3)
	slab(x+1,y,s-2,s+2,PETROL,2)
	slab(x+2,y,s-4,s-2,PAGE,2)
	facet([x+2,y+1,p.x,p.y+4,x+2,y+s-3],Color("83d9d0"))
	facet([x+s-2,y+1,p.x,p.y+4,x+s-2,y+s-3],Color("59c2bb"))
	facet([x+2,y+2,x+s-2,y+2,p.x,p.y+6],PETROL)
	facet([x+2,y+1,x+s-2,y+1,p.x,p.y+3],SNOW)
	slab(p.x-3,p.y-1,7,6,RASPBERRY)
	for j in 4:
		rect(x+4+j*8,y+s-6,4,2,PETROL)
	if vanishing:
		slab(x+2,y+1,s-4,s-3,Color(RASPBERRY,.36))
		for i in range(-5,6):
			rect(p.x+i,p.y+i,2,2,RASPBERRY)
			rect(p.x-i,p.y+i,2,2,RASPBERRY)

func roost(p,mirror):
	var c=VIOLET if mirror else FOAM
	var shade=Color("6e4ca5") if mirror else PETROL
	slab(p.x-15,p.y-12,30,25,NIGHT,4)
	slab(p.x-14,p.y-11,28,22,shade,3)
	for j in [-1,1]:
		rect(p.x+11*j-1,p.y-7,2,14,c)
		rect(p.x-9,p.y+8*j-1,18,2,c)
	facet([p.x-7,p.y+4,p.x,p.y-4,p.x+7,p.y+4],c)

# A brass oil lantern. Lit lamps have a bright teardrop, dark ones have
# blue glass and a visible wick so the state also reads without color.
func lantern(p,lit,scale_factor=1.0):
	draw_set_transform(p.round(),0,Vector2.ONE*scale_factor)
	if lit:
		for r in [20,16,13]:
			slab(-r,-r,2*r,2*r,Color(GOLD,.13),int(r*.55))
	slab(-5,-15,11,10,NIGHT,3)
	slab(-3,-13,7,7,GOLD if lit else FADE,2)
	rect(-1,-11,3,4,NIGHT)
	slab(-9,-10,19,21,NIGHT,3)
	slab(-11,-8,23,5,NIGHT,2)
	slab(-10,7,21,6,NIGHT,2)
	slab(-7,-6,15,14,Color("f87c26") if lit else BLUE,2)
	slab(-5,-5,11,12,GOLD if lit else Color("527ebe"),2)
	rect(-7,-8,15,3,Color("cd6735") if lit else Color("6994b5"))
	rect(-4,-8,8,1,SUN if lit else CYAN)
	rect(-7,9,15,2,Color("e48133") if lit else FADE)
	if lit:
		rect(-2,0,6,6,SUN)
		rect(-1,-2,4,7,SNOW)
		rect(1,-4,2,3,SNOW)
		rect(-6,-3,2,6,SUN)
	else:
		rect(-5,-4,2,5,CYAN)
		rect(-3,-4,2,2,CYAN)
		rect(0,2,2,4,NIGHT)
		rect(-4,5,10,2,NIGHT)
	draw_set_transform(Vector2.ZERO)

# Perforated tickets carry a tiny humpback and two rows of surf.
func postage(p,sz=1.0,angle=0.0):
	draw_set_transform(p.round(),angle,Vector2.ONE*sz)
	slab(-20,-18,40,40,NIGHT,3)
	slab(-20,-20,40,40,PAGE,2)
	for j in 7:
		var a=-16+j*5
		for side in [-1,1]:
			rect(a,side*19-1,2,2,PETROL)
			rect(side*19-1,a,2,2,PETROL)
	rect(-16,-16,32,32,Color("b33354"))
	rect(-15,-15,30,30,Color("ea5664"))
	rect(-14,-14,28,12,Color("ff8268"))
	star(9,-9,3,SUN)
	for j in 3:
		rect(-9+j*3,-9-abs(j-1)*2,2,2,SNOW)
	rect(-6,-7,2,3,SNOW)
	slab(-12,-4,18,12,NIGHT,3)
	slab(-11,-4,16,9,BLUE,3)
	rect(-8,-4,10,2,Color("5386ad"))
	rect(-10,3,13,3,PAGE)
	rect(-8,0,2,2,NIGHT)
	rect(3,0,5,5,NIGHT)
	rect(7,-3,3,5,NIGHT)
	rect(5,-5,4,3,NIGHT)
	rect(9,-6,4,4,NIGHT)
	for j in 5:
		rect(-14+6*j,8+j%2,5,2,SNOW)
		rect(-13+6*j,11-j%2,4,2,FOAM)
	draw_set_transform(Vector2.ZERO)

func tack(p,filled,scale_factor=1.0):
	draw_set_transform(p.round(),0,Vector2.ONE*scale_factor)
	slab(-12,-10,25,24,NIGHT,6)
	slab(-11,-11,23,23,Color("bf672d"),6)
	slab(-10,-10,21,19,GOLD,5)
	slab(-8,-8,17,16,SUN,4)
	slab(-7,-7,15,15,Color("99502c"),4)
	slab(-6,-5,13,12,RASPBERRY if filled else NIGHT,3)
	if filled:
		for i in 4: rect(-4+i,i-1,2,2,SNOW)
		for i in 6: rect(-1+i,2-i,2,2,SNOW)
	else:
		rect(-3,0,7,1,SUN)
		rect(0,-3,1,7,SUN)
	draw_set_transform(Vector2.ZERO)

# The diamond and orchid use different silhouettes, including in grayscale.
# Faces 0, 1 and 2 are a clean pad, a solid impression and a spent half.
func ink_pad(p,flower=false,face=0,sz=1.0,angle=0.0):
	draw_set_transform(p.round(),angle,Vector2.ONE*sz)
	var hi=Color("ffc5ff") if flower else Color("95fff6")
	var mid=Color("e877db") if flower else Color("22dacf")
	var dark=Color("752989") if flower else Color("11628b")
	if face==1:
		slab(-20,-18,40,40,NIGHT,3)
		slab(-20,-20,40,40,PAGE,2)
		for j in 7:
			for side in [-1,1]:
				rect(-16+j*5,side*19-1,2,2,dark)
				rect(side*19-1,-16+j*5,2,2,dark)
		rect(-16,-16,32,32,dark)
		rect(-15,-15,30,30,mid)
		rect(-15,-15,30,14,hi)
		for side in [-1,1]: star(11*side,-11,2,SNOW)
	else:
		slab(-14,-12,29,28,NIGHT,5)
		slab(-13,-13,27,26,mid if face==0 else BLUE,5)
		slab(-11,-11,23,22,DEEP,4)
	if face==2: hi=FADE
	if flower:
		for a in [Vector2(-5,-5),Vector2(5,-5),Vector2(-5,5),Vector2(5,5)]:
			slab(a.x-5,a.y-5,11,11,NIGHT,3)
			slab(a.x-3,a.y-4,7,8,hi,2)
			rect(a.x-2,a.y-3,3,2,SNOW)
		slab(-5,-5,11,11,NIGHT)
		slab(-3,-3,7,7,GOLD,2)
		rect(-2,-2,3,3,SUN)
	else:
		for y in range(-11,12):
			var r=11-abs(y)
			rect(-r,y,2*r+1,1,NIGHT)
			if r>2: rect(2-r,y,2*r-3,1,hi if y<0 else mid)
			if r>5: rect(5-r,y,2*r-9,1,dark)
		star(0,0,2,SNOW)
	if face==2:
		for j in range(-11,12):
			rect(j-2,j-2,5,5,NIGHT)
		for j in range(-10,11): rect(j-1,j-1,3,3,FADE)
	draw_set_transform(Vector2.ZERO)

# Wooden flanges, striped parcel twine and a badge with a turning arrow.
func spool(p,reverse=false,sz=1.0,angle=0.0):
	draw_set_transform(p.round(),angle,Vector2.ONE*sz)
	var edge=Color("1361a1") if reverse else Color("b44d22")
	var hue=Color("2eaef5") if reverse else Color("ff9729")
	var shine=CYAN if reverse else SUN
	slab(-13,-13,27,29,NIGHT,3)
	for k in 2:
		var y=-17+k*26
		slab(-17,y,35,10,NIGHT,4)
		slab(-15,y+1,31,6,Color("98452e"),2)
		slab(-14,y+1,29,4,Color("e5934b"),2)
		rect(-11,y+1,21,1,PAGE)
		rect(-9,y+3,6,1,Color("ba6030"))
	for j in 6:
		rect(-11,-8+j*3,23,3,edge)
		rect(-11,-9+j*3,23,2,hue if j%2 else SNOW)
		rect(-8,-9+j*3,6,1,shine)
	slab(-10,-10,21,21,NIGHT,6)
	slab(-9,-9,19,19,edge,5)
	slab(-8,-8,17,16,hue,5)
	slab(-7,-7,15,14,NIGHT,4)
	# Quarter-circle arrow with the tip moving down the right edge for gold.
	var face=[
		"...######....",
		"..########...",
		".###....###..",
		"###......##..",
		"##.......##..",
		"##.....######",
		"##......####.",
		"##.......##..",
		"###..........",
		".###.........",
		"..######.....",
		"...#####....."]
	for y in face.size():
		for x in 13:
			if face[y][x]=="#": rect((6-x) if reverse else (x-6),y-6,1,1,shine)
	draw_set_transform(Vector2.ZERO)

func wax_seal(p,pressed=false,sz=1.0):
	draw_set_transform(p.round(),0,Vector2.ONE*sz)
	for side in [-1,1]:
		var x=side*6
		rect(x-3,6,7,11,NIGHT)
		rect(x-2,6,5,10,FOAM if pressed else Color("ed5361"))
		rect(x,15,1,2,NIGHT)
	slab(-13,-14,27,28,NIGHT,7)
	slab(-12,-13,25,24,PETROL if pressed else Color("b82650"),7)
	slab(-11,-12,23,20,FOAM if pressed else Color("ff6264"),6)
	slab(-8,-9,17,16,PETROL if pressed else Color("a62f4c"),4)
	if pressed:
		for i in 5: rect(-6+i,-3+i,3,3,SNOW)
		for i in 8: rect(-2+i,1-i,3,3,SNOW)
	else:
		for j in 5:
			rect(-2-j,-6+j,4+j*2,2,SUN)
			rect(-6+j,-1+j,12-j*2,1,GOLD)
		rect(-2,-4,4,5,RASPBERRY)
		rect(-1,2,2,1,DEEP)
	draw_set_transform(Vector2.ZERO)

# A teal postal satchel with a brass clasp and airmail trim.
func satchel(p,sz=1.0,angle=0.0):
	draw_set_transform(p.round(),angle,Vector2(sz,sz))
	slab(-12,-20,24,13,NIGHT,4)
	slab(-10,-18,20,10,Color("be6a3b"),3)
	rect(-8,-18,16,2,GOLD)
	slab(-7,-15,14,7,NIGHT)
	slab(-22,-12,44,31,NIGHT,4)
	slab(-20,-10,40,27,Color("115765"),3)
	slab(-18,-9,36,24,Color("159696"))
	rect(-18,11,36,3,Color("147778"))
	for x in [-15,10]:
		rect(x,-10,5,26,NIGHT)
		rect(x+1,-8,3,23,Color("c56935"))
		rect(x+1,9,3,2,GOLD)
	slab(-22,-14,44,18,NIGHT,4)
	slab(-20,-12,40,14,Color("33c4ac"),3)
	rect(-18,-12,36,2,FOAM)
	rect(-20,-3,40,4,PAGE)
	for j in 10: rect(-20+4*j,-3,3,4,RASPBERRY if j%2 else PETROL)
	slab(-6,-6,12,15,NIGHT)
	slab(-4,-4,8,11,GOLD)
	rect(-3,-3,6,2,SUN)
	rect(-2,1,4,3,Color("984529"))
	for x in [-16,14]: rect(x,-8,2,2,SUN)
	draw_set_transform(Vector2.ZERO)
