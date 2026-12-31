extends SceneTree
var g
var dest="res://build/wings/"

func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest))
	call_deferred("run")

func snap(file):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var picture=root.get_texture().get_image()
	picture.save_png(dest+file+".png")
	var store={"plan2-1":"paper-wings","twin-flight":"twin-flight","plan31-2":"mirror-reach","night-sparks":"night-shift","plan45-2":"lantern-relay"}
	if file in store:
		picture.resize(1920,1080,Image.INTERPOLATE_NEAREST)
		picture.save_png("res://docs/store/"+store[file]+".png")

func settle():
	while not g.trail.is_empty() or g.win_timer>0: g._process(.045)

func run():
	g=load("res://game/main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.clock=1.34
	await snap("menu")
	g.choose(6)
	await snap("brief")
	g.choose(0)
	await snap("first")
	g.push(0)
	settle()
	await snap("plan")
	g.push(4)
	g._process(.08)
	g._process(.08)
	g._process(.05)
	await snap("fly")
	settle()
	await snap("bridge")
	g.push(0)
	settle()
	await snap("stamp")
	g.choose(3)
	for i in 17: g._process(.06)
	await snap("replay")
	g.escape()
	g.choose(2)
	await snap("flights")
	for n in [2,6,8,13,16,18,24,28,31]:
		g.level(n,false,true)
		var moves=g.ice.route_from(g.state)
		var cast=0
		for key in moves:
			if key=="4":
				cast+=1
				await snap("plan%d-%d"%[n,cast])
			g.push(int(key))
			if key=="4" and n==24:
				for j in 4: g._process(.056)
				await snap("twin-flight")
			if key=="4" and n==28 and cast==2:
				g._process(.075)
				await snap("refold")
			settle()
			if key=="4": await snap("sent%d-%d"%[n,cast])
		if n==31:
			g.choose(0)
			await snap("final")
	g.go("menu",7)
	await snap("night-menu")
	g.choose(7)
	await snap("night-brief")
	g.choose(1)
	await snap("night-book")
	for n in [32,34,38,40,45,47]:
		g.level(n,false,true)
		var cast=0
		for key in g.ice.route_from(g.state):
			if key=="4":
				cast+=1
				await snap("plan%d-%d"%[n,cast])
			g.push(int(key))
			if key=="4" and n==40:
				for j in 6: g._process(.056)
				await snap("night-sparks")
			settle()
			if key=="4": await snap("sent%d-%d"%[n,cast])
		if n==47:
			g.choose(0)
			await snap("night-final")
	g.level(30,false,true)
	g.escape()
	g.choose(5)
	await snap("how")
	g.leave()
