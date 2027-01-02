extends SceneTree
func _initialize():
	var sheet=preload("res://game/portraits.gd").new().render()
	quit(sheet.save_png("res://web-playtest/cast.png"))
