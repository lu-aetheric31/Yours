## Persist only validated small values and replayable inputs.
extends RefCounted
var filename: String
var data=ConfigFile.new()
var best=[]
var prefs=[3,4,0,0,0]
var route=0
var path=""
var daily={}
var read_only=false
var failed=false

func _init(test=false, location="user://post.cfg"):
	filename=location
	read_only=test
	best.resize(40)
	best.fill(0)
	if test: return
	if data.load(filename)!=OK:
		data.load(filename+".bak")
	for i in 40:
		best[i]=clampi(int(data.get_value("best",str(i),0)),0,99999)
	for i in prefs.size():
		prefs[i]=clampi(int(data.get_value("prefs",str(i),prefs[i])),0,[5,5,1,1,4][i])
	prefs[4]=mini(prefs[4],unlocked_coats())
	route=clampi(int(data.get_value("trip","route",0)),0,unlocked())
	path=str(data.get_value("trip","moves","")).left(4096)
	var log=data.get_value("trip","daily",{})
	if log is Dictionary: daily=log

func unlocked():
	var i=best.find(0)
	return i if i>=0 else 39

func gold():
	var count=0
	for i in 40:
		if best[i] and best[i]<=preload("res://game/routes.gd").BOOK[i][2]: count+=1
	return count

func unlocked_coats():
	var n=gold()
	return int(n>=3)+int(n>=10)+int(n>=20)+int(n>=40)

func save():
	if read_only: return
	for i in 40: data.set_value("best",str(i),best[i])
	for i in prefs.size(): data.set_value("prefs",str(i),prefs[i])
	data.set_value("trip","route",route)
	data.set_value("trip","moves",path)
	data.set_value("trip","daily",daily)
	if data.save(filename+".tmp")!=OK:
		failed=true
		return
	if FileAccess.file_exists(filename):
		DirAccess.copy_absolute(filename,filename+".bak")
	failed=DirAccess.rename_absolute(filename+".tmp",filename)!=OK
