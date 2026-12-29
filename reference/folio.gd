extends RefCounted
## Save only medal counts and the last open pattern. No account, timestamps or telemetry.
const FILE = "user://selvedge-v1.json"
const N = 12
var medals: Array = []
var last := 0
var volatile_mode := false
var _file := FILE
var storage_warning := false

func _init(memory_only := false, target_file := FILE):
	_file = target_file
	volatile_mode = memory_only
	medals.resize(N)
	medals.fill(0)
	if not volatile_mode and FileAccess.file_exists(_file):
		var fp := FileAccess.open(_file, FileAccess.READ)
		if fp == null or fp.get_length() > 2048 or not restore(fp.get_as_text()):
			storage_warning = true

func open_until() -> int:
	var missing := medals.find(0)
	return N - 1 if missing < 0 else missing

func finished() -> int:
	return N - medals.count(0)

func total() -> int:
	var count := 0
	for m in medals:
		count += m
	return count

func dump() -> String:
	return JSON.stringify({"v":1,"medals":medals,"last":last})

static func valid_number(value: Variant, upper: int) -> bool:
	if typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT:
		return false
	return value >= 0 and value <= upper and value == int(value)

func restore(data: String) -> bool:
	var parser := JSON.new()
	if parser.parse(data) != OK:
		return false
	var obj: Variant = parser.data
	if typeof(obj) != TYPE_DICTIONARY or obj.get("v") != 1:
		return false
	var values: Variant = obj.get("medals")
	if typeof(values) != TYPE_ARRAY or values.size() != N or not valid_number(obj.get("last"), N - 1):
		return false
	var fresh := []
	var gap := false
	for value in values:
		if not valid_number(value, 3) or (gap and value != 0):
			return false
		gap = gap or value == 0
		fresh.append(int(value))
	if fresh.has(0) and obj.last > fresh.find(0):
		return false
	last = int(obj.last)
	medals = fresh
	return true

func commit():
	if volatile_mode or storage_warning:
		return
	var file := FileAccess.open(_file, FileAccess.WRITE)
	if file == null:
		storage_warning = true
		return
	file.store_string(dump())
	file.flush()
	if file.get_error() != OK:
		storage_warning = true

func enter(index: int) -> bool:
	if index < 0 or index > open_until():
		return false
	last = index
	commit()
	return true

func seal(index: int, award: int):
	if index < 0 or index > open_until() or award < 1 or award > 3:
		return
	medals[index] = maxi(medals[index], award)
	last = mini(index + 1, N - 1)
	commit()
