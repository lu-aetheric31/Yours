## Bake the same poses into a small atlas for offline play.
extends SceneTree
func _initialize():
	var ink=preload("res://game/ink.gd").new()
	var sheet=Image.create(400,190,false,Image.FORMAT_RGBA8)
	for coat in 5:
		ink.dress(coat)
		for i in ink.Courier.POSES.size():
			var pose=ink.Courier.POSES[i]
			var img=ink.sprites.poses[pose].get_image()
			sheet.blit_rect(img,Rect2i(0,0,40,38),Vector2i(i*40,coat*38))
	ink.free()
	quit(sheet.save_png("res://web-playtest/courier.png"))
