## Compose title art directly from the game renderer.
extends SceneTree
class Cover extends "res://game/view.gd":
	var style=0
	var plate
	func _ready():
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		load_ink()
		plate=Coast.new().paint(2,true)

	func _draw():
		blit(plate,0,0)
		for i in 70:
			var x=posmod(43*i+50,640)
			var y=posmod(253*i+10,360)
			star(x,y,1 if i%9==0 else 0,Color(SNOW,.5))
		var x=39
		var y=101
		var s=8
		match style:
			0: title_scene(.3)
			1:
				x=76
				y=111
				s=7
				title_scene(.3,26)
			2:
				x=12
				y=55
				s=8
				bird(420,226,5,.33)
				glider(Vector2(313,92),2.85,.3)
				star(277,115,5,SUN)
			3:
				x=325
				y=17
				s=6
				slab(392,281,98,10,Color("76b0d6"),4)
				bird(436,285,4,.3)
				blit(sprites.box,481,177,4)
				glider(Vector2(341,203),2.9,.3)
				star(374,161,4,SUN)
				star(538,60,3,SNOW)
		logo("FLOE",x,y,s,false)
		logo("POST",x,y+8*s+12,s,true)
		star(x-8,y+7,3,SNOW)
		star(x+32*s,y+16*s,4,SUN)

func _initialize():
	call_deferred("run")

func run():
	var card=Cover.new()
	root.add_child(card)
	var sizes=[[12,3,616,353,1232,706,"main"],[40,67,540,252,920,430,"header"],
		[0,36,520,196,462,174,"small"],[273,0,300,359,748,896,"vertical"]]
	for n in 4:
		card.style=n
		card.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var a=sizes[n]
		var picture=root.get_texture().get_image().get_region(Rect2i(a[0],a[1],a[2],a[3]))
		picture.resize(a[4],a[5],Image.INTERPOLATE_NEAREST)
		picture.save_png("res://docs/store/"+a[6]+".png")
	quit()
