## Stamp Drift. The roll is exactly the set of stamps missing from the water.
## Each wet cell has a dense bit in z, so even partial moves are reversible.
extends "res://game/ice.gd"

const CHARTS=preload("res://game/airmail.gd").CHARTS
var sea:=0
var pins:=0
var stock:=0
var bits:=PackedInt32Array()
var allow_turns:=true

func _init(index:int, midsea:=true):
	super(-1)
	var chart=CHARTS[index]
	title=chart[0]
	par=chart[2]
	actions=8
	allow_turns=midsea
	read_rows(chart[1])
	var bit=1
	for i in cells.length():
		var wet=cells[i] in ["~","T","A"]
		bits.append(bit if wet else 0)
		if not wet: continue
		sea|=1<<i
		if cells[i]=="T":
			stock+=1
			start.z|=bit
		elif cells[i]=="A": pins|=bit
		bit<<=1
	assert(bit<=1<<30)

func count(mask:int)->int:
	var total=0
	while mask:
		mask&=mask-1
		total+=1
	return total

func roll(s:Vector3i)->int:
	return stock-count(s.z)

func won(s:Vector3i)->bool:
	return super.won(s) and (s.z & pins)==pins

func water(i:int,mask:int)->bool:
	return bits[i]!=0 and (mask & bits[i])==0

func neighbor(p:int,d:int)->int:
	var q=point(p)+DIR[d]
	if q.x<0 or q.y<0 or q.x>=width or q.y>=height: return -1
	return q.x+q.y*width

# Directional actions 4..7 unroll every available stamp up to the next
# occupied cell. The courier stays still. Pins are permanent stopping points.
func slide(s:Vector3i,d:int,trace=null)->Vector3i:
	if d>=4:
		if not allow_turns and water_origin(s): return s
		var x=s.x
		for j in roll(s):
			x=neighbor(x,d-4)
			if x<0 or not water(x,s.z): break
			s.z|=bits[x]
			if trace!=null: trace.append(s)
		return s
	while true:
		var q=neighbor(s.x,d)
		if q<0 or cells[q]=="#" or water(q,s.z): break
		s.z&=~(bits[s.x] & ~pins)
		s.x=q
		s.y|=letters.get(q,0)
		if trace!=null: trace.append(s)
		if cells[q] in ["B","M","A"]: break
	return s

func water_origin(s:Vector3i)->bool:
	return (bits[s.x] & ~pins)!=0

func can_print(s:Vector3i)->bool:
	if roll(s)==0: return false
	for d in 4:
		var x=neighbor(s.x,d)
		if x>=0 and water(x,s.z): return true
	return false

func preview(s:Vector3i,d:int)->Array:
	var tiles=[]
	var x=s.x
	for j in roll(s):
		x=neighbor(x,d)
		if x<0 or not water(x,s.z): break
		tiles.append(x)
	return tiles
