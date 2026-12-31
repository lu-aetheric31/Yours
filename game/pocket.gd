## Pocket Coast. The bag is an extra row below the board, outside skating range.
## Each nibble in z names the original strip at that row, plus one mirror bit.
## A letter's identity stays with its strip, even as its position changes.
extends "res://game/ice.gd"

const CHARTS=preload("res://game/airmail.gd").CHARTS
const SWAP=4
const FLIP=8
var seams:int
var mirror:bool
var bag:int
var sea:=0
var layouts:={}

func _init(index:int):
	super(-1)
	var chart=CHARTS[index]
	title=chart[0]
	par=chart[2]
	mirror=chart[3]==-4
	seams=chart[4]
	read_rows(chart[1]+[chart[5]])
	bag=height-1
	assert(height<=7 and chart[5].length()==width and start.x<bag*width)
	actions=5
	for row in height: start.z|=row<<(row*4)

# Map each visible tile (including the bag) to its original artwork and mail bit.
func layout(z:int)->PackedInt32Array:
	if not layouts.has(z):
		var order=PackedInt32Array()
		for row in height:
			var code=(z>>(row*4)) & 15
			for col in width:
				order.append((code & 7)*width+(width-1-col if code & FLIP else col))
		layouts[z]=order
	return layouts[z]

func water(i:int,z:int)->bool:
	return cells[layout(z)[i]]=="~"

func at_post(s:Vector3i)->bool:
	return layout(s.z)[s.x]==post

func won(s:Vector3i)->bool:
	return s.y==all_mail and at_post(s)

func reason(s:Vector3i)->String:
	if not (seams & (1<<(s.x/width))): return "Find a row marked with a zip."
	if cells[layout(s.z)[bag*width+s.x%width]] in "~#":
		return "Water under your skates. Try another column."
	return ""

func exchanged(z:int,row:int)->int:
	var a=row*4
	var b=bag*4
	var outgoing=((z>>a)&15) ^ (FLIP if mirror else 0)
	var incoming=(z>>b)&15
	return (z & ~((15<<a)|(15<<b))) | (incoming<<a) | (outgoing<<b)

func slide(s:Vector3i,d:int,trace=null)->Vector3i:
	if d==SWAP:
		if reason(s)!="": return s
		s.z=exchanged(s.z,s.x/width)
		s.y|=letters.get(layout(s.z)[s.x],0)
		if trace!=null: trace.append(s)
		return s
	var order=layout(s.z)
	var step=DIR[d].x+DIR[d].y*width
	while true:
		if (d==0 and s.x%width==width-1) or (d==2 and s.x%width==0): break
		var next=s.x+step
		if next<0 or next>=bag*width: break
		var tile=order[next]
		if cells[tile] in "~#": break
		s.x=next
		s.y|=letters.get(tile,0)
		if trace!=null: trace.append(s)
		if cells[tile] in "BM": break
	return s
