extends SceneTree
func _initialize():
	var f=FileAccess.open("res://docs/GODOT-NOTICES.txt",FileAccess.WRITE)
	f.store_line("Floe Post uses Godot Engine. https://godotengine.org/license/")
	f.store_line(Engine.get_license_text())
	f.store_line("Bundled component notices from Godot Engine")
	for entry in Engine.get_copyright_info():
		f.store_line("\n"+entry.name)
		for part in entry.parts:
			for statement in part.copyright: f.store_line("Copyright "+statement)
			f.store_line("License: "+part.license)
	var terms=Engine.get_license_info()
	for key in terms:
		f.store_line("\n"+key+"\n"+terms[key].strip_edges())
	f.close()
	quit()
