## Take screenshots from an isolated, fully playable Pocket Coast campaign.
extends SceneTree
var game
var dest="res://build/pocket/"

func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dest))
	call_deferred("run")

func snap(label):
	game.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	image.save_png(dest+label+".png")
	var names={"aim-104-1":"pocket-coast","aim-115-2":"roaming-quay","aim-127-2":"purl-inlet"}
	if label in names:
		image.resize(1920,1080,Image.INTERPOLATE_NEAREST)
		image.save_png("res://docs/store/"+names[label]+".png")

func run():
	game=load("res://game/main.tscn").instantiate()
	root.add_child(game)
	# Many moves run in a single frame while capturing the charts.
	game.sound.mix_levels(0,0)
	game.sound.quiet()
	game.set_process(false)
	game.clock=1.9
	game.go("menu",11)
	await snap("menu")
	game.choose(11)
	await snap("intro")
	game.choose(1)
	await snap("book")
	for i in range(104,128):
		game.level(i,false,true)
		if i==104: await snap("first")
		var n=0
		for ch in game.ice.route_from(game.state):
			if ch=="4":
				n+=1
				await snap("aim-%d-%d"%[i,n])
			if ch=="4": game.send_or_aim()
			else: game.direction(int(ch))
			if ch=="4" and i in [104,112,120,127]:
				for j in 5: game._process(.07*game.duration())
				await snap("arc-%d-%d"%[i,n])
			while game.trail or game.win_timer>0: game._process(.05)
		if i==127:
			await snap("receipt")
			game.choose(0)
			await snap("reply")
	game.leave()
