extends SceneTree
var game

func _initialize():
	if not OS.get_cmdline_user_args().has("--test"):
		push_error("Pass -- --test to use an in-memory profile.")
		quit(1)
	else: call_deferred("run")

func snap(file):
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var picture=root.get_texture().get_image()
	picture.save_png(OS.get_environment("TMPDIR").path_join("floepost-"+file+".png"))
	if file in ["first","route8","route14","route25","route39"]:
		picture.resize(1920,1080,Image.INTERPOLATE_NEAREST)
		picture.save_png("res://docs/store/"+file+".png")

func run():
	game=load("res://game/main.tscn").instantiate()
	root.add_child(game)
	await snap("menu")
	game.level(0)
	await snap("first")
	game.choose(3)
	await snap("pause")
	game.choose(2)
	await snap("settings")
	game.go("guide")
	await snap("guide")
	game.go("map")
	await snap("map")
	for n in [8,14,25,30,38,39]:
		game.level(n)
		await snap("route%d"%n)
	game.go("postcard")
	await snap("postcard")
	game.level(0)
	for d in [0,3,2]:
		game.push(d)
		while not game.trail.is_empty(): await process_frame
	while game.win_timer>0: await process_frame
	await snap("complete")
	game.leave()
