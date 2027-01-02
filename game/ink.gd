## Bitmap lettering, sprite sheets and pixel drawing helpers.
extends Node2D

const Courier=preload("res://game/courier.gd")
const NIGHT = Color("101936")
const DEEP = Color("182851")
const BLUE = Color("305083")
const SNOW = Color("fffbe9")
const CYAN = Color("96eeff")
const GOLD = Color("ffca58")
const SUN = Color("fff1ab")
const CORAL = Color("ff6556")
const FOAM = Color("7fffd2")
const FADE = Color("9dbcdc")
const PALE = Color("cbeeff")
const GLYPHS = {
"A":"0e11111f111111","B":"1e11111e11111e","C":"0f10101010100f","D":"1e11111111111e",
"E":"1f10101e10101f","F":"1f10101e101010","G":"0f10101711110f","H":"1111111f111111",
"I":"0e04040404040e","J":"0702020212120c","K":"11121418141211","L":"1010101010101f",
"M":"111b1515111111","N":"11191513111111","O":"0e11111111110e","P":"1e11111e101010",
"Q":"0e11111115120d","R":"1e11111e141211","S":"0f10100e01011e","T":"1f040404040404",
"U":"1111111111110e","V":"11111111110a04","W":"1111111515150a","X":"11110a040a1111",
"Y":"11110a04040404","Z":"1f01020408101f","0":"0e11131519110e","1":"040c040404040e",
"2":"0e11010204081f","3":"1e01010601011e","4":"02060a121f0202","5":"1f101e0101011e",
"6":"0710101e11110e","7":"1f010204080808","8":"0e11110e11110e","9":"0e11110f01011e",
".":"00000000000606",",":"00000000060604","!":"04040404040004","?":"0e110102040004",
"-":"0000000e000000","/":"01010204081010",":":"00040400040400","'":"04040800000000",
"+":"0004041f040400","<":"01020408040201",">":"10080402040810","(":"02040404040402",
")":"08040404040408","=":"00001f001f0000","%":"19190204081313","*":"0004150e150400"
}
const PENGUIN = [
"..........kkk..........",
".........kwwwk.........",
".........kwcck.........",
".......kkkrrrkk........",
"......krrrrrrhhk.......",
".....kdrrrhhrrrhk......",
"....kdddrrrhrhrrrk.....",
"....kddrdrdrdrdrrk.....",
"....kkkkkkkkkkkkkk.....",
"...krhrrrrrrrrrrrrk....",
"...kdrrrrrrrrrrrrdk....",
"....kkkkkkkkkkkkkk.....",
"....kbbbkwwkkwwwkk.....",
"....kbbkwcwkwwwwwk.....",
"....kbkwwwwwwwwwwk.....",
"....kkwwwkkwwwwkkwk....",
"....kkwwwkkwwwwkkwk....",
"....kkwppwwwyywwppk....",
"....kbkwwwwyooywwk.....",
"....kkbccwwwwwwcck.....",
"...krrkkkkkkkkkkkrk....",
"...kdrrrrrrrrrrrrdk....",
"...kdkddddhddhdddkk....",
"..kabbkccccccccakbbk...",
"..kakbbkwwwwwwaakbbk...",
"..kakbbkwwwwwaawwkbk...",
"..kakbkcwwwwaawwwkbk...",
"...kkbkcwwwaawwwckk....",
"....kkbccwaawwwcck.....",
".....kkbbacccccbk......",
".....kookkkkkkook......",
"....kyyyyk..kyyyyk.....",
"....kkkkkk..kkkkkk....."
]
const BOX = [
"..............kkk...",
".............kyyyk..",
".............kyyyk..",
"....kkkkkkkkkkykk...",
"...kwwwwwwwwkkyk....",
"..kwwccccccwckykk...",
".kwckrrrrrrrrrddk...",
".kkkrrhhhhrrrrddk...",
".kdkrrrrrrrrrrddk...",
".kdkrrkkkkkkkrrdk...",
".kdkrkkkkkkkkkrdk...",
".kdkrhhhhhhhhhrdk...",
".kdkrrrrrrrrrrrdk...",
".kdkrrwwwwwwwrrdk...",
".kdkrrwcwwwcwrrdk...",
".kdkrrwwcccwwrrdk...",
".kdkrrwwwwwwwrrdk...",
".kdkrrrrrrrrrrrdk...",
".kddkdddddddddddk...",
"..kkkkkkkkkkkkkk....",
".......koak.........",
".......koak.........",
".......koak.........",
".......koak.........",
".....kkkoakkk.......",
"....kwwwccwwwk......",
"...kcccccccccck....."
]
const MAIL = [
"..kkkkkkkkkkkkk..",
".kyyyyyyyyyyyyyk.",
".kywwwwwwwwwwwyk.",
".kyoywwwwwwwyoyk.",
".kywyoywwwyoywyk.",
".kywwyorrroywwyk.",
".kywwwkrdrkwwwyk.",
".kywwoykkkyowwyk.",
".kywoywwwwwyowyk.",
".kyyyyyyyyyyyyyk.",
"..kkkkkkkkkkkkk.."
]
const ROCK = [
".........kkkkkk.........",
"......kkkwwwwwwkk.......",
".....kwwwwwwwwwwwkk.....",
"....kwwcwwwwcwwwwwck....",
"...kwwccwwwccwwwwwcck...",
"...kcccbcccbbccccwwck...",
"..kbccbbbbbbbbbkbcccbk..",
"..kbbblbbbbbbkbkbbbbbkk.",
".kbbbllbbbbbkbkkbbbbbbk.",
".kbblllbbbkkbbkkkkbbkbk.",
"kkblllbbbkbkkkknnkkkknk.",
"knbbbbbbbkkkknnnnnnnnnkk",
".knnnkkkkkkknnnnnnnnnnk.",
"..kkknnnnnnnnnnnnnnkkk..",
".....kkkkkkkkkkkkkk....."
]
const STAMP = [
"..yyyyyyyyy..",".yoooooooooy.","yoyyyyyyyyyoy","yoyyyywyyyyoy","yoyyywwwyyyoy",
"yoywwwwwwwyoy","yoyywwwwwyyoy","yoyywwwwwyyoy","yoyywwywwyyoy","yoyyyyyyyyyoy",
".yoooooooooy.","..yyyyyyyyy.."
]
var palette = {"k":NIGHT,"w":SNOW,"c":Color("a6d9f7"),"n":Color("282f5c"),
	"b":Color("3b5487"),"l":Color("577bb0"),"h":Color("ff9270"),"r":Color("f34544"),
	"d":Color("ab2943"),"o":Color("da712c"),"y":GOLD,"p":Color("ffad96"),"a":Color("8e4c37")}
var font: Dictionary
var sprites: Dictionary

func load_ink():
	for ch in GLYPHS:
		var img = Image.create(5,7,false,Image.FORMAT_RGBA8)
		for j in 7:
			var row: int = GLYPHS[ch].substr(j*2,2).hex_to_int()
			for i in 5:
				if row & (16>>i):
					img.set_pixel(i,j,Color.WHITE)
		font[ch] = ImageTexture.create_from_image(img)
	sprites.mail = sprite(MAIL)
	sprites.rock = sprite(ROCK)
	sprites.box = sprite(BOX)
	sprites.stamp = sprite(STAMP)
	dress(0)

const COATS = [
	["f34544","ad2541","ff9770","Poppy"],
	["08baab","046884","8dffdd","Mint"],
	["a475f1","6b3ba7","fbb9ff","Lilac"],
	["ffab24","d55c32","fff097","Sunbeam"],
	["ff66a4","ab2866","ffc1ec","Berry"]
]

func dress(n):
	var colors := palette.duplicate()
	for k in 3:
		colors["rdh"[k]] = Color(COATS[n][k])
	sprites.bird=sprite(PENGUIN,colors)
	sprites.poses={}
	for pose in Courier.POSES:
		sprites.poses[pose]=ImageTexture.create_from_image(Courier.frame(PENGUIN,colors,pose))
	sprites.scarf = [colors.r, colors.d, colors.h]

func sprite(rows, colors = palette):
	var img = Image.create(rows[0].length(), rows.size(), false,Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in mini(rows[y].length(),img.get_width()):
			if rows[y][x] != ".":
				img.set_pixel(x,y,colors[rows[y][x]])
	return ImageTexture.create_from_image(img)

func blit(tex, x, y, s=1, flip=false, tint=Color.WHITE):
	var wh = (tex.get_size()*s).round()
	draw_texture_rect(tex,Rect2(Vector2(round(x),round(y)),Vector2(-wh.x if flip else wh.x,wh.y)),false,tint)

func rect(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),round(w),round(h)),c)

func slab(x,y,w,h,c,r=2):
	rect(x+r,y,w-r*2,h,c)
	rect(x,y+r,r,h-r*2,c)
	rect(x+w-r,y+r,r,h-r*2,c)
	if r>1:
		rect(x+1,y+1,r-1,h-2,c)
		rect(x+w-r,y+1,r-1,h-2,c)

func width_of(t:String, s=1, gap=1):
	return (t.length()*(5+gap)-gap)*s

func label(t:String,x,y,c=SNOW,s=1,align=0,gap=1):
	if align!=0:
		x -= floor(width_of(t,s,gap)*align*.5)
	for ch in t.to_upper():
		if font.has(ch):
			blit(font[ch],x,y,s,false,c)
		x+=(5+gap)*s

func title_text(t:String,x,y,c=SNOW,s=2,align=0):
	label(t,x+1,y+2,NIGHT,s,align)
	label(t,x,y,c,s,align)

func star(x,y,r,c):
	rect(x-r,y,2*r+1,1,c)
	rect(x,y-r,1,2*r+1,c)
	if r>=3: rect(x-1,y-1,3,3,c)

func bird(x,y,s,phase,flip=false,moving=false,pose="rest"):
	var dir = -1 if flip else 1
	if pose=="rest" and fmod(phase,4.4)>4.23: pose="blink"
	var top = y-round(33*s)
	# A two-tailed scarf trails the courier.
	for j in range(13,-1,-1):
		var wave = round(sin(phase*5+j*.46)*1.2)
		var sy = top+(21+wave+(.08 if moving else .22)*j)*s
		var sx = x-dir*(7+j)*s
		rect(sx,sy-s,s+1,5*s,NIGHT)
		rect(sx,sy,s+1,3*s,sprites.scarf[1])
		rect(sx,sy,s+1,2*s,sprites.scarf[2 if j in [10,12] else 0])
	blit(sprites.poses[pose],x-20*s,y-36*s,s,flip)
	if s>=2:
		# Leather satchel, brass clasp and a letter peeking out.
		var bx = x-dir*9*s-4*s
		var by = top+24*s
		slab(bx,by-2*s,8*s,8*s,NIGHT,s)
		rect(bx+s,by-s,6*s,2*s,SNOW)
		rect(bx,by,8*s,5*s,Color("8d3c2d"))
		rect(bx,by,8*s,2*s,Color("d97936"))
		rect(bx+3*s,by+s,2*s,2*s,GOLD)
