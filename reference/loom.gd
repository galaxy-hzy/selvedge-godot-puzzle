extends RefCounted
## Pure rules. Arrays and pick numbers at this boundary are one-based except the level index.
const Patterns = preload("res://patterns.gd")
const ALL = Patterns.PATTERNS
var level := 0
var spec: Dictionary
var states: Array = []
var moves: Array = []
var status := "live"
var assisted := false
var broken: Array = []
var _cache: Array = []

func _init(index := 0):
	load_pattern(index)

func load_pattern(index: int):
	level = clampi(index, 0, ALL.size() - 1)
	spec = ALL[level]
	_cache.clear()
	for depth in range(spec.cap + 1):
		_cache.append({})
	restart()

func restart():
	states = [spec.start.duplicate()]
	moves.clear()
	broken.clear()
	assisted = false
	status = "live"

func current() -> Array:
	return states.back()

static func cross(strands: Array, card: Array) -> Array:
	var after := []
	for source in card:
		var value: int = strands[absi(source) - 1]
		after.append(-value if source < 0 else value)
	return after

func violations(strands: Array, depth: int) -> Array:
	var misses := []
	for pin in spec.pins:
		if pin[0] == depth and strands[pin[1] - 1] != pin[2]:
			misses.append(pin)
	return misses

func done(strands: Array, depth: int) -> bool:
	return strands == spec.target and (spec.pins.is_empty() or depth >= spec.pins.back()[0])

func preview(number: int) -> Array:
	if number < 1 or number > spec.cards.size() or status != "live":
		return []
	return cross(current(), spec.cards[number - 1])

func pick(number: int) -> bool:
	var next := preview(number)
	if next.is_empty():
		return false
	moves.append(number)
	states.append(next)
	broken = violations(next, moves.size())
	if not broken.is_empty():
		status = "jam"
	elif done(next, moves.size()):
		status = "won"
	elif moves.size() >= spec.cap:
		status = "spent"
	return true

func rewind(keep: int) -> bool:
	if keep < 0 or keep >= moves.size() or status == "won":
		return false
	moves.resize(keep)
	states.resize(keep + 1)
	status = "live"
	broken.clear()
	return true

func awards() -> int:
	if status != "won":
		return 0
	if assisted:
		return 1
	return 3 if moves.size() == spec.par else 2

func matches() -> int:
	var n := 0
	for i in spec.target.size():
		n += int(current()[i] == spec.target[i])
	return n

# Dynamic programming on the acyclic (depth, signed permutation) graph.
# The same permutation at another depth can have different outstanding pins.
func route(strands: Array, depth: int) -> String:
	if done(strands, depth):
		return ""
	if depth == spec.cap:
		return "!"
	var table: Dictionary = _cache[depth]
	if table.has(strands):
		return table[strands]
	var best := "!"
	for k in spec.cards.size():
		var after := cross(strands, spec.cards[k])
		if not violations(after, depth + 1).is_empty():
			continue
		var tail := route(after, depth + 1)
		if tail != "!" and (best == "!" or best.length() > 1 + tail.length()):
			best = str(k + 1) + tail
	table[strands] = best
	return best

func hint() -> Dictionary:
	if status == "won":
		return {}
	assisted = true
	for d in range(moves.size() if status == "live" else moves.size() - 1, -1, -1):
		var path := route(states[d], d)
		if path != "!" and not path.is_empty():
			return {"undo": moves.size() - d, "card": int(path[0]), "distance": path.length()}
	return {}
