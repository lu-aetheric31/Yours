extends SceneTree
const World=preload("res://game/world.gd")
const Book = preload("res://game/logbook.gd")
func _initialize():
	# Use a dedicated disposable filename, even when testing on a player's machine.
	var file = OS.get_environment("FLOE_TEST_PATH")
	if file=="" or FileAccess.file_exists(file) or FileAccess.file_exists(file+".bak") or FileAccess.file_exists(file+".tmp"):
		push_error("Supply an unused FLOE_TEST_PATH")
		quit(1)
		return
	var legacy=ConfigFile.new()
	legacy.set_value("best","0",3)
	legacy.set_value("trip","route",1)
	legacy.set_value("trip","moves","232")
	legacy.save(file)
	var book = Book.new(false,file)
	var valid=book.best[0]==3 and book.route==1 and book.path=="232"
	valid=valid and book.wing_gold()==0 and book.wing_unlocked()==0 and book.wing_path==""
	valid=valid and book.winter_page()==0 and book.replies==[-1,-1,-1]
	book.winter_best[0]=3
	book.winter_paths[1]="24"
	book.replies[0]=1
	book.wing_best[0]=3
	book.wing_route=1
	book.wing_path="04"
	book.wing_best[32]=3
	book.night_route=33
	book.night_path="04"
	book.wing_best[48]=3
	book.drift_route=49
	book.drift_path="074"
	book.wing_best[64]=3
	book.copy_route=65
	book.copy_path="040"
	book.wing_best[80]=3
	book.swing_route=81
	book.swing_path="04"
	book.wing_best[104]=4
	book.pocket_route=105
	book.pocket_path="014"
	book.prefs[0]=2
	book.daily["2001-04-05"]=11
	book.save()
	book.path="2320"
	book.save()
	var restored = Book.new(false,file)
	valid=valid and restored.winter_page()==1 and restored.winter_paths[1]=="24" and restored.replies==[1,-1,-1]
	valid=valid and not book.failed and restored.best[0]==3 and restored.route==1 and restored.path=="2320"
	valid=valid and restored.wing_gold()==1 and restored.wing_route==1 and restored.wing_path=="04"
	valid=valid and restored.wing_gold(32)==1 and restored.night_route==33 and restored.night_path=="04"
	valid=valid and restored.wing_gold(48)==1 and restored.drift_route==49 and restored.drift_path=="074"
	valid=valid and restored.wing_gold(64)==1 and restored.copy_route==65 and restored.copy_path=="040"
	valid=valid and restored.wing_gold(80)==1 and restored.swing_route==81 and restored.swing_path=="04"
	valid=valid and restored.wing_gold(104)==1 and restored.pocket_route==105 and restored.pocket_path=="014"
	for i in World.STARTS:
		valid=valid and World.info(restored,i).stage==1 and not World.info(restored,i).locked
		valid=valid and World.info(restored,i+1).locked
	valid=valid and restored.daily.get("2001-04-05")==11 and restored.prefs[0]==2
	DirAccess.remove_absolute(file)
	valid=valid and Book.new(false,file).path=="232"
	DirAccess.remove_absolute(file+".bak")
	print("Profile reload and fallback passed: ",valid)
	quit(0 if valid else 1)
