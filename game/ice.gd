## Discrete rules shared by play, replay, hints and tests.
extends RefCounted

const BOOK = preload("res://game/routes.gd").BOOK
const DIR = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
const COUNT = 40
const DISTRICTS = ["Driftwood Bay", "Ember Inlet", "Glass Strait", "Starfall Sound"]
var title: String
var par: int
var width: int
var height: int
var cells: String
var start: Vector3i
var post: int
var letters: Dictionary
var fissures: Dictionary
var tunnels: Array[int]
var all_mail: int
var actions := 4

func _init(number: int, mirror := 0) -> void:
	if number<0: return
	var route: Array = BOOK[number]
	title = route[0]
	par = route[2]
	var rows: Array = route[1].duplicate()
	if mirror & 1:
		rows.reverse()
	read_rows(rows, mirror)

func read_rows(rows: Array, mirror:=0) -> void:
	for row in rows:
		cells += row.reverse() if mirror & 2 else row
	width = rows[0].length()
	height = rows.size()
	for i in cells.length():
		match cells[i]:
			"S": start = Vector3i(i, 0, 0)
			"M": post = i
			"L": letters[i] = 1 << letters.size()
			"X": fissures[i] = 1 << fissures.size()
			"O": tunnels.append(i)
	all_mail = (1 << letters.size()) - 1

func point(i: int) -> Vector2i:
	return Vector2i(i % width, i / width)

func won(state: Vector3i) -> bool:
	return state.x == post and state.y == all_mail

func water(i: int, broken: int) -> bool:
	return cells[i] == "~" or (cells[i] == "X" and (broken & fissures[i]) != 0)

func blocks(i:int,z:int)->bool:
	return cells[i]=="#" or water(i,z)

# State holds the tile, collected letter mask, and broken ice mask.
# Recording intermediate states lets the renderer follow the exact same rules.
func slide(state: Vector3i, dir: int, trail = null) -> Vector3i:
	var origin := state
	while true:
		var p: Vector2i = point(state.x) + DIR[dir]
		if p.x < 0 or p.x >= width or p.y < 0 or p.y >= height:
			break
		var next := p.x + p.y * width
		if blocks(next,state.z):
			break
		if fissures.has(state.x):
			state.z |= fissures[state.x]
		state.x = next
		if letters.has(next):
			state.y |= letters[next]
		if trail != null:
			trail.append(state)
		if cells[next] in ["B", "M", "P", "Q"]:
			break
		if cells[next] == "O":
			state.x = tunnels[1] if next == tunnels[0] else tunnels[0]
			if trail != null:
				trail.append(state)
			break
	# Entering the adjacent end of the same tunnel is a no-op.
	return origin if state.x == origin.x else state

func route_from(state: Vector3i) -> String:
	var seen := {state: ""}
	var queue := [state]
	var read := 0
	while read < queue.size():
		var here: Vector3i = queue[read]
		read += 1
		if won(here):
			return seen[here]
		for dir in actions:
			var next := slide(here, dir)
			if not seen.has(next):
				seen[next] = seen[here] + str(dir)
				queue.append(next)
	return ""
