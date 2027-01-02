## Persist only validated small values and replayable inputs.
extends RefCounted
var filename: String
var data=ConfigFile.new()
var best=[]
var prefs=[3,4,0,0,0]
var route=0
var path=""
var daily={}
const Wings=preload("res://game/wings.gd")
var pocket_route=Wings.POCKET_START
var pocket_path=""
var swing_route=Wings.SWING_START
var swing_path=""
var copy_route=Wings.COPY_START
var copy_path=""
var drift_route=Wings.DRIFT_START
var drift_path=""
var night_route=Wings.NIGHT_START
var night_path=""
const Winter=preload("res://game/winter.gd")
var winter_best=[]
var winter_paths=[]
var replies=[-1,-1,-1]
var wing_best=[]
var wing_route=0
var wing_path=""
var read_only=false
var failed=false

func _init(test=false, location="user://post.cfg"):
	filename=location
	read_only=test
	best.resize(40)
	best.fill(0)
	wing_best.resize(Wings.CHARTS.size())
	wing_best.fill(0)
	winter_best.resize(Winter.ROUTES.size())
	winter_best.fill(0)
	winter_paths.resize(Winter.ROUTES.size())
	winter_paths.fill("")
	if test: return
	if data.load(filename)!=OK:
		data.load(filename+".bak")
	for i in winter_best.size():
		winter_best[i]=clampi(int(data.get_value("winter",str(i),0)),0,99999)
		winter_paths[i]=str(data.get_value("winter","path"+str(i),"")).left(4096)
	for i in replies.size():
		replies[i]=clampi(int(data.get_value("winter","reply"+str(i),-1)),-1,1)
	for i in 40:
		best[i]=clampi(int(data.get_value("best",str(i),0)),0,99999)
	for i in wing_best.size():
		wing_best[i]=clampi(int(data.get_value("wings",str(i),0)),0,99999)
	wing_route=clampi(int(data.get_value("wings","route",0)),0,wing_unlocked())
	wing_path=str(data.get_value("wings","moves","")).left(4096)
	night_route=clampi(int(data.get_value("night","route",Wings.NIGHT_START)),Wings.NIGHT_START,wing_unlocked(Wings.NIGHT_START))
	pocket_route=clampi(int(data.get_value("pocket","route",Wings.POCKET_START)),Wings.POCKET_START,wing_unlocked(Wings.POCKET_START))
	pocket_path=str(data.get_value("pocket","moves","")).left(4096)
	swing_route=clampi(int(data.get_value("swing","route",Wings.SWING_START)),Wings.SWING_START,wing_unlocked(Wings.SWING_START))
	swing_path=str(data.get_value("swing","moves","")).left(4096)
	copy_route=clampi(int(data.get_value("copy","route",Wings.COPY_START)),Wings.COPY_START,wing_unlocked(Wings.COPY_START))
	copy_path=str(data.get_value("copy","moves","")).left(4096)
	drift_route=clampi(int(data.get_value("drift","route",Wings.DRIFT_START)),Wings.DRIFT_START,wing_unlocked(Wings.DRIFT_START))
	drift_path=str(data.get_value("drift","moves","")).left(4096)
	night_path=str(data.get_value("night","moves","")).left(4096)
	for i in prefs.size():
		prefs[i]=clampi(int(data.get_value("prefs",str(i),prefs[i])),0,[5,5,1,1,4][i])
	prefs[4]=mini(prefs[4],unlocked_coats())
	route=clampi(int(data.get_value("trip","route",0)),0,unlocked())
	path=str(data.get_value("trip","moves","")).left(4096)
	var log=data.get_value("trip","daily",{})
	if log is Dictionary: daily=log

func wing_unlocked(start=0):
	var last=Wings.last_chart(start)
	var i=wing_best.find(0,start)
	return i if i>=0 and i<=last else last

func wing_gold(start=0):
	var count=0
	for i in range(start,Wings.last_chart(start)+1):
		if wing_best[i] and wing_best[i]<=Wings.CHARTS[i][2]: count+=1
	return count

func chart_route(start):
	if start==Wings.POCKET_START: return pocket_route
	if start==Wings.SWING_START: return swing_route
	if start==Wings.COPY_START: return copy_route
	if start==Wings.DRIFT_START: return drift_route
	if start==Wings.NIGHT_START: return night_route
	return wing_route

func chart_path(start):
	if start==Wings.POCKET_START: return pocket_path
	if start==Wings.SWING_START: return swing_path
	if start==Wings.COPY_START: return copy_path
	if start==Wings.DRIFT_START: return drift_path
	if start==Wings.NIGHT_START: return night_path
	return wing_path

func record_chart(idx,input_path):
	if idx>=Wings.POCKET_START:
		pocket_route=idx
		pocket_path=input_path
	elif idx>=Wings.SWING_START:
		swing_route=idx
		swing_path=input_path
	elif idx>=Wings.COPY_START:
		copy_route=idx
		copy_path=input_path
	elif idx>=Wings.DRIFT_START:
		drift_route=idx
		drift_path=input_path
	elif idx>=Wings.NIGHT_START:
		night_route=idx
		night_path=input_path
	else:
		wing_route=idx
		wing_path=input_path

func unlocked():
	var i=best.find(0)
	return i if i>=0 else 39

func gold():
	var count=0
	for i in 40:
		if best[i] and best[i]<=preload("res://game/routes.gd").BOOK[i][2]: count+=1
	return count

func unlocked_coats():
	var n=gold()+wing_gold()+wing_gold(Wings.NIGHT_START)+wing_gold(Wings.DRIFT_START)+wing_gold(Wings.COPY_START)+wing_gold(Wings.SWING_START)+wing_gold(Wings.POCKET_START)
	return int(n>=3)+int(n>=10)+int(n>=20)+int(n>=40)

func winter_page():
	var i=winter_best.find(0)
	return winter_best.size() if i<0 else i

func save():
	if read_only: return
	for i in winter_best.size():
		data.set_value("winter",str(i),winter_best[i])
		data.set_value("winter","path"+str(i),winter_paths[i])
	for i in replies.size(): data.set_value("winter","reply"+str(i),replies[i])
	for i in wing_best.size(): data.set_value("wings",str(i),wing_best[i])
	data.set_value("pocket","route",pocket_route)
	data.set_value("pocket","moves",pocket_path)
	data.set_value("swing","route",swing_route)
	data.set_value("swing","moves",swing_path)
	data.set_value("copy","route",copy_route)
	data.set_value("copy","moves",copy_path)
	data.set_value("drift","route",drift_route)
	data.set_value("drift","moves",drift_path)
	data.set_value("night","route",night_route)
	data.set_value("night","moves",night_path)
	data.set_value("wings","route",wing_route)
	data.set_value("wings","moves",wing_path)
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
