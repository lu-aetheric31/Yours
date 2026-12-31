## Capture the Carbon Copy campaign in a test profile, including live aim previews.
extends SceneTree
var g
var dest="res://build/copy/"

func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest))
	call_deferred("run")

func snap(name):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	pic.save_png(dest+name+".png")
	if name in ["laid-65-1","laid-72-1"]:
		pic.resize(1920,1080,Image.INTERPOLATE_NEAREST)
		pic.save_png("res://docs/store/"+("carbon-copy" if name=="laid-65-1" else "orchid-sound")+".png")

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.clock=2.2
	g.go("menu",9)
	await snap("title")
	g.choose(9)
	await snap("brief")
	g.choose(1)
	await snap("book")
	for n in range(64,80):
		g.level(n,false,true)
		if n==64: await snap("first")
		var prints=0
		for action in g.ice.route_from(g.state):
			if int(action)>=4:
				prints+=1
				g.toggle_roll()
				await snap("aim-%d-%d"%[n,prints])
			g.direction(int(action)%4)
			while g.trail or g.win_timer>0: g._process(.05)
			if n==67 and g.inputs=="040": await snap("half")
			if int(action)>=4: await snap("laid-%d-%d"%[n,prints])
		if n==79:
			await snap("receipt")
			g.choose(0)
			await snap("last")
			g.escape()
			await snap("archive")
	g.leave()
