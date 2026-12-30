extends SceneTree
const Book = preload("res://game/logbook.gd")
func _initialize():
	# Use a dedicated disposable filename, even when testing on a player's machine.
	var file = OS.get_environment("FLOE_TEST_PATH")
	if file=="" or FileAccess.file_exists(file) or FileAccess.file_exists(file+".bak") or FileAccess.file_exists(file+".tmp"):
		push_error("Supply an unused FLOE_TEST_PATH")
		quit(1)
		return
	var book = Book.new(false,file)
	book.best[0]=3
	book.route=1
	book.path="232"
	book.prefs[0]=2
	book.daily["2001-04-05"]=11
	book.save()
	book.path="2320"
	book.save()
	var restored = Book.new(false,file)
	var valid = not book.failed and restored.best[0]==3 and restored.route==1 and restored.path=="2320"
	valid=valid and restored.daily.get("2001-04-05")==11 and restored.prefs[0]==2
	DirAccess.remove_absolute(file)
	valid=valid and Book.new(false,file).path=="232"
	DirAccess.remove_absolute(file+".bak")
	print("Profile reload and fallback passed: ",valid)
	quit(0 if valid else 1)
