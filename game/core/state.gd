extends RefCounted
## Everything the mission has to remember. The file is versioned. The previous good
## copy is kept, so a damaged save costs at most one checkpoint.

const VERSION := 1
const PRICE := 3
const REWARD := 73
const STAGES: Array[StringName] = [&"morning", &"gang", &"basement", &"night", &"boss", &"return", &"epilogue", &"done"]
const FIELDS := ["stage", "parsley", "money", "tip", "outfit", "weapon", "health", "soup", "rewarded", "seconds", "hits", "counters", "falls"]

static var path := "user://zapis.json"

var stage := &"morning"
var parsley := 12
var money := 27
## The customer told Gienia about the open passage between the garages.
var tip := false
var outfit := &"apron"
var weapon := &"bag"
var health := 100.0
var soup := false
var rewarded := false
var seconds := 0.0
var hits := 0
var counters := 0
var falls := 0


func sell_parsley() -> void:
	parsley -= 1
	money += PRICE


## Returns false if this save has already been paid.
func pay_reward() -> bool:
	if rewarded:
		return false
	rewarded = true
	money += REWARD
	return true


func save() -> bool:
	var record := {"version": VERSION}
	for field in FIELDS:
		record[field] = get(field)
	var fresh := path + ".new"
	var file := FileAccess.open(fresh, FileAccess.WRITE)
	if not file:
		push_warning("Nie można zapisać gry: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(record, "\t"))
	file.close()
	if _parse(path):
		DirAccess.copy_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(fresh, path) == OK


static func read() -> RefCounted:
	var record: Variant = _parse(path)
	if not record:
		record = _parse(path + ".bak")
	if not record:
		return null
	var state := new()
	for field in FIELDS:
		if record.has(field):
			state.set(field, type_convert(record[field], typeof(state.get(field))))
	return state


static func erase() -> void:
	for suffix in ["", ".bak", ".new"]:
		if FileAccess.file_exists(path + suffix):
			DirAccess.remove_absolute(path + suffix)


static func _parse(file: String) -> Variant:
	if not FileAccess.file_exists(file):
		return null
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file)) != OK or not json.data is Dictionary:
		return null
	if json.data.get("version") != float(VERSION) or StringName(str(json.data.get("stage"))) not in STAGES:
		return null
	return json.data
