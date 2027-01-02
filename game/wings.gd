## Paper Wings uses the same skating and shortest-path search as the coast.
## x = courier, y = letters and bells, z = bridge ID plus up to three strokes.
extends "res://game/ice.gd"

const CHARTS = preload("res://game/airmail.gd").CHARTS
const REGIONS = ["Paper Strait", "Bellwater", "Clockwind Cape", "Mirror Reach", "Wickwater", "Ember Narrows", "Ribbon Reef", "Copper Keys", "Inkwell Bay", "Orchid Sound", "Twine Strait", "Turnabout Bay", "Sealing Cove", "Satchel Sound", "Roaming Quay", "Purl Inlet"]
const NIGHT_START = 32
const DRIFT_START = 48
const COPY_START = 64
const SWING_START = 80
const POCKET_START = 104
const SEND = 4
const SHIFT = 18
const PLAN = (1 << SHIFT) - 1
var slots: int
var perches: Array[int] = []
var bells: Dictionary = {}
var lanterns := {}
var goals := 0
var relay := true
var sea := 0
var air_routes := {}
var bridges := [0]
var bridge_ids := {0: 0}
var tape_mask: int
var wind := true
var twin := true

static func chapter_start(idx:int)->int:
	if idx>=POCKET_START: return POCKET_START
	if idx>=SWING_START: return SWING_START
	if idx>=COPY_START: return COPY_START
	if idx>=DRIFT_START: return DRIFT_START
	return NIGHT_START if idx>=NIGHT_START else 0

static func last_chart(start:int)->int:
	if start==POCKET_START: return CHARTS.size()-1
	if start==SWING_START: return POCKET_START-1
	if start==COPY_START: return SWING_START-1
	if start==DRIFT_START: return COPY_START-1
	return DRIFT_START-1 if start==NIGHT_START else NIGHT_START-1

func _init(index: int, use_wind := true, use_twin := true, use_relay := true, custom: Array = []):
	super(-1)
	var chart: Array = custom if custom else CHARTS[index]
	title = chart[0]
	par = chart[2]
	slots = chart[3]
	actions = 5
	wind = use_wind
	twin = use_twin
	relay = use_relay
	tape_mask = (1 << (6 * slots)) - 1
	read_rows(chart[1])
	perches.append(cells.find("P"))
	if twin and cells.contains("Q"): perches.append(cells.find("Q"))
	for i in cells.length():
		if cells[i] in ["~", "+", "*", "F", "D"]: sea |= 1 << i
		if cells[i] == "*":
			bells[i] = 1 << (letters.size() + bells.size())
			all_mail |= bells[i]

	# Lit lamps (F) are permanent sources. Dark ones (D) each get a goal bit.
	for i in cells.length():
		if cells[i] == "F": lanterns[i] = 0
		if cells[i] == "D":
			lanterns[i] = all_mail + 1
			goals |= lanterns[i]
			all_mail |= lanterns[i]

func bridge(z: int) -> int:
	return bridges[z >> SHIFT]

func water(i: int, z: int) -> bool:
	return (sea & (1 << i)) != 0 and (bridge(z) & (1 << i)) == 0

func strokes(z: int) -> Array:
	var result := []
	var tape := z & PLAN
	while tape:
		result.push_front(Vector2i(tape & 3, (tape & 63) >> 2))
		tape >>= 6
	return result

func full(z: int) -> bool:
	return ((z & PLAN) >> (6 * (slots - 1))) != 0

# Each bird can carry one spark. Both read the lamps as they were at launch,
# so a newly lit lamp becomes a source on the next flight.
func flight(z: int, mail: int = 0) -> Dictionary:
	var tape := z & PLAN
	var key := tape | ((mail & goals) << SHIFT)
	if air_routes.has(key): return air_routes[key]
	var flames := []
	var lights := 0
	var plan := strokes(tape)
	var paths := []
	var lit := 0
	var mask := 0
	var clipped := false
	var longest := 0
	var segments := []
	for k in perches.size():
		var pos := perches[k]
		var path := [pos]
		var ends := []
		var sparks := [false]
		var carrying := false
		var turn := 0
		var stopped := false
		for stroke in plan:
			var d: int = stroke.x if k == 0 else 2 - stroke.x
			for j in stroke.y:
				var q: Vector2i = point(pos) + DIR[posmod(d + turn, 4)]
				if q.x < 0 or q.x >= width or q.y < 0 or q.y >= height:
					stopped = true
					clipped = true
					break
				pos = q.x + q.y * width
				path.append(pos)
				mask |= sea & (1 << pos)
				if bells.has(pos): lit |= bells[pos]
				if wind and cells[pos] == "+": turn += 1
				if lanterns.has(pos):
					var lamp: int = lanterns[pos]
					if lamp == 0 or (relay and mail & lamp):
						carrying = true
					elif carrying and not (mail & lamp):
						lights |= lamp
						carrying = false
				if goals: sparks.append(carrying)
			ends.append(path.size() - 1)
			if stopped: break
		longest = maxi(longest, path.size() - 1)
		paths.append(path)
		flames.append(sparks)
		segments.append(ends)
	if not bridge_ids.has(mask):
		bridge_ids[mask] = bridges.size()
		bridges.append(mask)
	var result := {"paths":paths, "marks":segments, "mask":mask, "bells":lit,
		"lights":lights, "flames":flames, "bridge":bridge_ids[mask], "length":longest, "clipped":clipped}
	air_routes[key] = result
	return result

func reason(s: Vector3i) -> String:
	if not full(s.z): return "Fill the flight plan by sliding."
	if sea & (1 << s.x): return "Skate onto solid ice before sending."
	var trip := flight(s.z, s.y)
	if trip.length == 0: return "The bird faces out to sea. Try another slide."
	if trip.mask == bridge(s.z) and (s.y | trip.bells | trip.lights) == s.y:
		return "That flight changes nothing. Try another slide."
	return ""

func slide(s: Vector3i, d: int, trace = null) -> Vector3i:
	if d == SEND:
		if reason(s) != "": return s
		var trip := flight(s.z, s.y)
		s.z = trip.bridge << SHIFT
		s.y |= trip.bells | trip.lights
		if trace != null: trace.append(s)
		return s
	var moved := super.slide(s, d, trace)
	if moved == s: return s
	var delta := point(moved.x) - point(s.x)
	var length := absi(delta.x) + absi(delta.y)
	var tape := (((s.z & PLAN) << 6) | (length << 2) | d) & tape_mask
	moved.z = (s.z & ~PLAN) | tape
	if trace != null: trace[-1] = moved
	return moved
