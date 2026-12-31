## Spool Swing. The low six bits of z hold the current pivot. Bit 6 means
## counterclockwise. Mail and wax impressions occupy separate bits in y.
extends "res://game/ice.gd"

const CHARTS=preload("res://game/airmail.gd").CHARTS
const REVERSE=64
const SWING=4
var sea:=0
var seals:={}
var reversing:=false
var traveling:=true

func _init(index:int):
	super(-1)
	var chart=CHARTS[index]
	title=chart[0]
	par=chart[2]
	reversing=chart[3]==-2
	actions=5
	read_rows(chart[1])
	assert(cells.length()<=64 and cells.count("R")==1)
	start.z=cells.find("R")
	for i in cells.length():
		if cells[i]=="~": sea|=1<<i
		if cells[i]=="W":
			seals[i]=all_mail+1
			all_mail|=seals[i]

func pivot(s:Vector3i)->int:
	return s.z & (REVERSE-1)

func turn(s:Vector3i)->int:
	return -1 if s.z & REVERSE else 1

func blocks(i:int,z:int)->bool:
	return i==(z & (REVERSE-1)) or super.blocks(i,z)

func radius(s:Vector3i)->int:
	var v=point(s.x)-point(pivot(s))
	return 0 if v.x and v.y else absi(v.x)+absi(v.y)

func projection(s:Vector3i)->int:
	var anchor=point(pivot(s))
	var v=point(s.x)-anchor
	if (v.x and v.y) or v==Vector2i.ZERO: return -1
	var p=anchor+Vector2i(-v.y,v.x)*turn(s)
	if p.x<0 or p.y<0 or p.x>=width or p.y>=height: return -1
	return p.x+p.y*width

func landing(s:Vector3i)->int:
	var i=projection(s)
	return -1 if i<0 or blocks(i,s.z) else i

func reason(s:Vector3i)->String:
	if not radius(s): return "Line up in the same row or column as the spool."
	if projection(s)<0: return "That swing leaves the map. Try a shorter line."
	if landing(s)<0: return "Aim for ice. The red X marks a blocked landing."
	return ""

func takeoffs(s:Vector3i)->Array:
	var out=[]
	for i in cells.length():
		if blocks(i,s.z): continue
		var from=Vector3i(i,s.y,s.z)
		if landing(from)>=0: out.append(i)
	return out

func slide(s:Vector3i,d:int,trace=null)->Vector3i:
	if d!=SWING: return super.slide(s,d,trace)
	var dest=landing(s)
	if dest<0: return s
	# Only takeoff presses a seal. Nothing along the arc is collected.
	var reel=s.x if traveling else pivot(s)
	if reversing and turn(s)>0: reel|=REVERSE
	var next=Vector3i(dest,s.y | seals.get(s.x,0) | letters.get(dest,0),reel)
	if trace!=null: trace.append(next)
	return next
