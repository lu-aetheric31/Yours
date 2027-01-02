extends SceneTree
var g
func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/world"))
	call_deferred("run")

func snap(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_png("res://build/world/"+id+".png")
	if id=="islands":
		img.resize(1920,1080,Image.INTERPOLATE_NEAREST)
		img.save_png("res://docs/store/world-map.png")

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.sound.mix_levels(0,0)
	g.sound.quiet()
	g.clock=2
	await snap("title")
	g.open_world()
	await snap("empty")
	g.choose(20)
	g.choose(0)
	for d in [0,4,0]:
		g.direction(d)
		while g.trail or g.win_timer>0: g._process(.05)
	for n in 9: g._process(.05)
	await snap("changing")
	for n in 9: g._process(.05)
	await snap("first")
	g.choose(40)
	await snap("parcel")
	g.choose(23)
	g.choose(0)
	await snap("board")
	g.go("complete")
	g.open_world()
	g.choose(22)
	await snap("history")
	for i in 20:
		var r=g.World.info(g.book,i)
		var scores=g.book.wing_best if i<16 else g.book.best
		for j in [8,8,8,5,8,4,8,8,8,8,8,8,3,8,5,0,10,10,10,2][i]: scores[r.first+j]=4
	g.choose(9)
	await snap("islands")
	g.choose(15)
	await snap("lock")
	g.book.wing_best.fill(3)
	g.book.best.fill(3)
	g.choose(19)
	await snap("full")
	g.leave()
