extends SceneTree
func _initialize():
	var dir="res://web-playtest/"
	var ink=preload("res://game/ink.gd").new()
	ink.load_ink()
	for key in ["bird","mail","box","rock","stamp"]:
		ink.sprites[key].get_image().save_png(dir+key+".png")
	var coats=[]
	for i in 5:
		ink.dress(i)
		ink.sprites.bird.get_image().save_png(dir+"bird"+str(i)+".png")
	for ch in 5:
		var coast=preload("res://game/coast.gd").new()
		var tex=coast.paint(2 if ch==4 else ch,ch==4)
		tex.get_image().save_png(dir+"coast"+str(ch)+".png")
	var f=FileAccess.open(dir+"glyphs.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(ink.GLYPHS))
	f.close()
	ink.free()
	quit()
