extends SceneTree

func _initialize():
	var art=preload("res://game/ink.gd").new()
	art.load_ink()
	var img=Image.create(40,40,false,Image.FORMAT_RGBA8)
	for y in 40:
		for x in 40:
			var p=Vector2(x,y)
			if p.distance_to(p.clamp(Vector2(8,8),Vector2(31,31)))>8.5: continue
			img.set_pixel(x,y,Color("163560").lerp(Color("64e8fd"),y/39.0))
	for v in [Vector2i(6,14),Vector2i(30,6),Vector2i(34,20)]:
		img.fill_rect(Rect2i(v.x-1,v.y,3,1),Color.WHITE)
		img.fill_rect(Rect2i(v.x,v.y-1,1,3),Color.WHITE)
	var bird=art.sprites.bird.get_image()
	img.blend_rect(bird,Rect2i(0,0,23,33),Vector2i(9,4))
	img.resize(1024,1024,Image.INTERPOLATE_NEAREST)
	img.save_png("res://art/icon.png")
	art.free()
	quit()
