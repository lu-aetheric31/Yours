## Reuse the main game's drawings in the small, offline browser edition.
## Run in a graphical Godot session with --script tools/web_wings.gd.
extends SceneTree

class Sheet extends "res://game/view.gd":
	func _draw():
		logo("FLOE",8,8,6,false)
		logo("POST",8,66,6,true)
		for j in 7:
			var seconds=asin((j-3.0)/3.0)/5
			glider(Vector2(228+j*36,20),1,seconds)
			glider(Vector2(228+j*36,56),1,seconds,true)
		for j in 2:
			var x=234+j*48
			roost(Vector2(x,104),j==1)
			buoy(Vector2(x,152),j==1)
			paper_tile(Vector2(x,200),42,j==1)
		for j in 12:
			spinner(Vector2(18+36*j,248),j*PI/12/.7)
		arrow(Vector2(330,104),0)
		lantern(Vector2(370,150),true)
		lantern(Vector2(418,150),false)
		postage(Vector2(345,201))
		tack(Vector2(393,201),false)
		tack(Vector2(435,201),true)
		satchel(Vector2(394,244))
		for k in 2:
			spool(Vector2(490+k*48,174),k==1)
			wax_seal(Vector2(490+k*48,222),k==1)
			for face in 3:
				ink_pad(Vector2(490+k*48,28+face*48),k==1,face)

func _initialize():
	call_deferred("render_sheet")

func render_sheet():
	for i in range(4,16):
		var plate=preload("res://game/coast.gd").new().paint(i,false)
		var name="pocket"+str(i-13) if i>=13 else "swing"+str(i-10) if i>=10 else ["night","drift","copy"][i/2-2]+str(i%2)
		plate.get_image().save_png("res://web-playtest/"+name+".png")
	root.transparent_bg=true
	var sheet=Sheet.new()
	root.add_child(sheet)
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image().get_region(Rect2i(0,0,564,268))
	var err=image.save_png("res://web-playtest/wings.png")
	quit(0 if err==OK else 1)
