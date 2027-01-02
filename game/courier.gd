## Pixel poses for the courier. The foot anchor is (20,36) in each frame.
extends RefCounted
const WIDTH=40
const HEIGHT=38
const POSES=["rest","blink","read","wave","high","glide","kick","brake","cheer","reach"]

static func patch(img:Image,colors:Dictionary,x:int,y:int,rows:Array):
	for j in rows.size():
		for i in rows[j].length():
			var key=rows[j][i]
			if key!=".": img.set_pixel(x+i,y+j,colors[key])

static func frame(body:Array,colors:Dictionary,pose:String)->Image:
	var img=Image.create(WIDTH,HEIGHT,false,Image.FORMAT_RGBA8)
	var crouch=2 if pose=="brake" else (1 if pose in ["read","kick"] else 0)
	var shift=1 if pose in ["glide","kick"] else (-1 if pose=="brake" else 0)
	for y in body.size():
		var drop=crouch if y<21 else (mini(crouch,1) if y<27 else 0)
		if y==21 and crouch==2: continue
		if y==27 and crouch: continue
		if y>=30 and pose in ["kick","glide","cheer"]: continue
		patch(img,colors,8+(shift if y<20 else 0),3+y+drop,[body[y]])
	for x in [17,23]:
		if pose in ["blink","read","brake","cheer"]:
			patch(img,colors,x+shift,18+crouch,["ww","kk"])
		if pose=="cheer": patch(img,colors,x-1,18,["wkkw","kwwk"])
	if pose in ["kick","glide","cheer"]:
		patch(img,colors,13,33,["kkkkkkkkkkkkk"])
		patch(img,colors,20,33,["koook","kyyyyk","kkkkkk"])
		if pose=="kick":
			patch(img,colors,8,29,[".kkk","koyykk","kyyyykkk",".kkkkkkk"])
		else:
			patch(img,colors,11,32,[".kkkkk","koooook","kyyyyyk",".kkkkk"])
	if pose in ["glide","kick","reach","cheer","brake"]:
		patch(img,colors,3,24,["..kkkkk",".kbbbbbkkk","kbbbbbbbbbkk",".kkkkkbbbbbkk","......kkkkk"])
	if pose in ["wave","high","cheer","reach"]:
		var raised=pose in ["high","cheer"]
		patch(img,colors,25,17 if raised else 20,
			["......kk",".....klbk","....klbbk","....kbbbk","...kbbbk","...kbbbk","..kbbbk","..kbbbk",".kbbbk",".kbbbk","kbbbk","kkkk"] if raised else
			["........kkk","......kkllbk","....kkbbbbbk","...kbbbbbbk","..kbbbbkkk",".kbbbkk",".kbbbk","kbbbk","kkkk"])
	if pose in ["glide","kick","brake"]:
		patch(img,colors,25,24,["...kkkkk",".kkllllbkk","kbbbbbbbbbk","kbbbkkkkkk","kkkk"])
	if pose=="read":
		patch(img,colors,14,24,[".kkkkkkkkkkkkkk.","kooooooooooooook","kywwwwwwwwwwwwyk","kkoywwwwwwwwyokk","kbkoyywwwwyyokbk","kbkwwooyyoowwkbk","kkkwwwwrrwwwwkkk","kywwwwwwwwwwwwyk","kooooooooooooook",".kkkkkkkkkkkkkk."])
	return img
