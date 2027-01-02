extends SceneTree
var g
func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/winter"))
	call_deferred("run")

func snap(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.save_png("res://build/winter/"+id+".png")
	if id=="letter":
		img.resize(1920,1080,Image.INTERPOLATE_NEAREST)
		img.save_png("res://docs/store/story.png")

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.sound.mix_levels(0,0)
	g.sound.quiet()
	g.clock=2
	await snap("title")
	g.choose(13)
	await snap("start")
	g.choose(0)
	await snap("play")
	for d in [0,4,0]:
		g.direction(d)
		while g.trail or g.win_timer>0: g._process(.05)
	await snap("delivered")
	g.choose(0)
	await snap("reply")
	for n in 12: g.book.winter_best[n]=g.Winter.ROUTES[n][2]
	g.book.replies=[1,1,1]
	g.open_story(5)
	await snap("letter")
	g.open_story(11)
	g.choose(0)
	for d in g.ice.route_from(g.state):
		g.direction(int(d))
		while g.trail or g.win_timer>0: g._process(.05)
		if d=="4" and g.page=="play": await snap("supper")
	g.open_story(12)
	await snap("ending")
	quit()
