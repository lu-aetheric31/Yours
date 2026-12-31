## A state only stores the occupied wet cells. Each regular cell costs a stamp.
## Two matching ink pads share a single stamp until both impressions peel up.
extends "res://game/ice.gd"

const CHARTS=preload("res://game/airmail.gd").CHARTS
var sea:=0
var pins:=0
var stock:=0
var bits:=PackedInt32Array()
var impressions:=PackedInt32Array()
var pairs:={}
var partners:={}
var allow_turns:=true

func _init(index:int, midsea:=true, omit_pair:=""):
	super(-1)
	var chart=CHARTS[index]
	title=chart[0]
	par=chart[2]
	actions=8
	allow_turns=midsea
	read_rows(chart[1])
	var bit=1
	for i in cells.length():
		var wet=cells[i] in ["~","T","A","C","V"]
		bits.append(bit if wet else 0)
		if not wet: continue
		sea|=1<<i
		if cells[i]=="T":
			stock+=1
			start.z|=bit
		elif cells[i]=="A": pins|=bit
		bit<<=1
	assert(bit<=1<<30)
	impressions=bits.duplicate()
	for kind in ["C","V"]:
		var a=cells.find(kind)
		if a<0 or kind==omit_pair: continue
		assert(cells.count(kind)==2)
		var b=cells.rfind(kind)
		var mask=bits[a] | bits[b]
		pairs[kind]=mask
		impressions[a]=mask
		impressions[b]=mask
		partners[a]=b
		partners[b]=a

func count(mask:int)->int:
	var total=0
	while mask:
		mask&=mask-1
		total+=1
	return total

func roll(s:Vector3i)->int:
	var n=stock-count(s.z)
	for kind in pairs:
		if (s.z & pairs[kind])==pairs[kind]: n+=1
	return n

func won(s:Vector3i)->bool:
	return super.won(s) and (s.z & pins)==pins

func water(i:int,mask:int)->bool:
	return bits[i]!=0 and (mask & bits[i])==0

func neighbor(p:int,d:int)->int:
	var q=point(p)+DIR[d]
	if q.x<0 or q.y<0 or q.x>=width or q.y>=height: return -1
	return q.x+q.y*width

# A spent pad stays empty until its partner has been crossed. Use the evolving
# mask while planning so a remote impression can stop the same strip.
func lay(s:Vector3i,d:int,trace=null,targets=null)->Vector3i:
	if not allow_turns and water_origin(s): return s
	var x=s.x
	for j in roll(s):
		x=neighbor(x,d)
		if x<0 or not impressions[x] or (s.z & impressions[x]): break
		s.z|=impressions[x]
		if trace!=null: trace.append(s)
		if targets!=null: targets.append(x)
	return s

func slide(s:Vector3i,d:int,trace=null)->Vector3i:
	if d>=4: return lay(s,d-4,trace)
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
		if lay(s,d)!=s: return true
	return false

func preview(s:Vector3i,d:int)->Array:
	var tiles=[]
	lay(s,d,null,tiles)
	return tiles

# Return the primary tile of one animation step, even if its twin precedes it
# in reading order. Find the first changed tile along the strip.
func print_origin(s:Vector3i,after:Vector3i,d:int)->int:
	var difference=s.z ^ after.z
	var i=neighbor(s.x,d)
	while i>=0 and not (bits[i] & difference): i=neighbor(i,d)
	return i
