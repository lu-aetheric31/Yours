extends SceneTree
func _initialize():
	var sheet=preload("res://game/islands.gd").new().render()
	quit(sheet.save_png("res://web-playtest/islands.png"))
