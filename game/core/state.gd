extends RefCounted
## Everything the mission has to remember. The file is versioned. The previous good
## copy is kept, so a damaged save costs at most one checkpoint.

const VERSION := 1
const PRICE := 3
const REWARD := 73
const ORDER_PRICE := 30
const DISCOUNT := 10
const FERRULE_PRICE := 10
const STAGES: Array[StringName] = [&"morning", &"gang", &"basement", &"night", &"boss", &"return", &"epilogue", &"done",
		&"order", &"evening", &"dusk", &"patrol", &"closed", &"bazaar", &"keys"]
const FIELDS := ["stage", "parsley", "money", "tip", "outfit", "weapon", "health", "soup", "rewarded", "seconds", "hits", "counters", "falls",
		"potatoes", "order", "ferrule", "clue", "alarm"]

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
## Second case: batches of potatoes, and how the cobbler paid for his. "discount" or "full".
var potatoes := 4
var order := &""
## A steel tip on the cane prises grates open.
var ferrule := false
## The original receipt is in the notebook.
var clue := false
var alarm := false
## Felt under the trainers is what the cobbler gives for the discount.
var soles: bool:
	get:
		return order == &"discount"


func sell_parsley() -> void:
	parsley -= 1
	money += PRICE


func second_case() -> bool:
	return STAGES.find(stage) >= STAGES.find(&"order")


func next_day() -> void:
	# The third day has no morning yet: the evening at the market comes at once.
	var market := stage == &"closed"
	stage = &"bazaar" if market else &"order"
	outfit = &"tracksuit" if market else &"apron"
	health = 100.0
	soup = false


## Returns false if the cobbler has already got his batch.
func sell_potatoes(cheaper: bool) -> bool:
	if order != &"":
		return false
	order = &"discount" if cheaper else &"full"
	potatoes -= 1
	money += ORDER_PRICE - (DISCOUNT if cheaper else 0)
	return true


## With her trainers at the cobbler's, Gienia doesn't get to the locksmith.
func can_buy_ferrule() -> bool:
	return stage == &"evening" and not ferrule and not soles and money >= FERRULE_PRICE


## Buys the steel tip, or takes it back while the shop is still open.
func trade_ferrule() -> bool:
	if ferrule and stage == &"evening":
		ferrule = false
		money += FERRULE_PRICE
	elif can_buy_ferrule():
		ferrule = true
		money -= FERRULE_PRICE
	else:
		return false
	return true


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
