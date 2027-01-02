extends SceneTree
var g
func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build/life"))
	call_deferred("run")

func snap(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://build/life/"+id+".png")

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.sound.mix_levels(0,0)
	g.sound.quiet()
	g.clock=.55
	g.greeting=.6
	await snap("wave")
	g.greeting=0
	g.clock=7.3
	await snap("read")
	g.level(0,false,true)
	g.direction(0)
	g._process(.05)
	await snap("kick")
	while g.trail: g._process(.05)
	await snap("stop")
	for j in 3: g._process(.05)
	await snap("pickup")
	g.send_or_aim()
	while g.trail: g._process(.05)
	g.direction(0)
	while g.trail: g._process(.05)
	for j in 4: g._process(.05)
	await snap("win")
	while g.win_timer>0: g._process(.05)
	g._process(.08)
	await snap("receipt")
	g.leave()
