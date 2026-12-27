extends RefCounted
## Everything the mission has to remember. The file is versioned. The previous good
## copy is kept, so a damaged save costs at most one checkpoint.

const Weapons := preload("res://combat/weapons.gd")
const VERSION := 1
const PRICE := 3
const REWARD := 73
## The cashier returns the second charge for one delivery.
const REFUND := 30
const STAMP := "ROD Jutrzenka, działka 17"
const ORDER_PRICE := 30
const DISCOUNT := 10
const FERRULE_PRICE := 10
## Vegetables for Sunday's broth: what the scales owed Mr Czesław, and what more he takes.
const STEW_PRICE := 30
const SCALES := 2
const EXTRA := 5
const STAGES: Array[StringName] = [&"morning", &"gang", &"basement", &"night", &"boss", &"return", &"epilogue", &"done",
		&"order", &"evening", &"dusk", &"patrol", &"closed", &"saturday", &"market", &"bazaar", &"keys", &"invoice",
		&"race", &"medal", &"errand", &"plots", &"king", &"jars", &"queue", &"paper", &"noise", &"yard", &"sebix", &"quiet"]
## What follows each summary, and what Gienia wears then.
const NEXT := {
	&"done": [&"order", &"apron"], &"closed": [&"saturday", &"apron"], &"invoice": [&"race", &"young"],
	&"medal": [&"errand", &"apron"], &"jars": [&"queue", &"coat"], &"paper": [&"noise", &"apron"],
}
## Points on the estate, the name that goes with them and what it brings.
const RANKS := [
	[0, "Babcia z warzywniaka", "Sąsiedzi mówią dzień dobry."],
	[20, "Pani Gienia", "Wyższy utarg każdego ranka."],
	[60, "Nasza Gienia", "Raz na poziom sąsiadka rzuci słoik rosołu, kiedy jest źle."],
	[120, "Postrach klatki B", "Chodzik wraca na zawołanie prawie dwa razy szybciej."],
	[180, "Legenda Żelazogrodu", "Drugi słoik na poziom. I miejsce na ławce zawsze wolne."],
]
## Respect and money for each mission, paid once.
const MISSIONS := {
	&"parsley": [20, 0], &"receipt": [20, 0], &"bazaar": [25, 0],
	&"race": [20, 40], &"plots": [30, 60], &"queue": [25, 35], &"yard": [35, 80],
}
## Extra respect for a mission without a fall.
const STYLE := 5
## A favour at the counter: respect for a neighbour's deed, or cash.
const FAVOUR := 10
const FEE := 20
const FIELDS := ["stage", "parsley", "money", "tip", "outfit", "weapon", "health", "soup", "rewarded", "seconds", "hits", "counters", "falls",
		"potatoes", "order", "ferrule", "clue", "alarm", "respect", "honours", "owned", "spare", "rush", "falls_before", "stew", "way",
		"hits_before", "counters_before", "partial_stats", "photo"]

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
## The parking receipt is the carbon copy of invoice 73.
var clue := false
var alarm := false
var respect := 0
## Missions already paid for.
var honours := []
## Weapons in her hands and on the walker.
var owned := ["bag", "cane"]
## The one in her left hand.
var spare := &"cane"
## She has remembered how to run for a bus.
var rush := false
## Lifetime totals at the start of this evening or album page.
var hits_before := 0
var counters_before := 0
var falls_before := 0
var partial_stats := false
## Optional photo of the Koło at the market.
var photo := false
## Saturday's order: "honest" brings an old driver's card, "crate" leaves a solid crate.
var stew := &""
## How she got to the square of the market: "gate", "back" or "tracks".
var way := &""
var card: bool:
	get:
		return stew == &"honest"
var crate: bool:
	get:
		return stew == &"crate"
## Felt under the trainers is what the cobbler gives for the discount.
var soles: bool:
	get:
		return order == &"discount"


func sell_parsley() -> void:
	parsley -= 1
	money += PRICE


func second_case() -> bool:
	return STAGES.find(stage) >= STAGES.find(&"order")


## The album opens after the market.
func album() -> bool:
	return STAGES.find(stage) >= STAGES.find(&"race")


func next_day() -> void:
	if not NEXT.has(stage):
		return
	var next: Array = NEXT[stage]
	stage = next[0]
	outfit = next[1]
	health = 100.0
	soup = false
	hits_before = hits
	counters_before = counters
	partial_stats = false
	falls_before = falls
	if album() and outfit == &"apron":
		money += takings()


func score() -> String:
	var since := " (od wczytania)" if partial_stats else ""
	return "Celne ciosy: %d     Kontry: %d%s     Upadki: %d" % [hits - hits_before, counters - counters_before, since, falls - falls_before]


## One checkpoint owns the exchange. No payment on loading, including old album saves.
func settle_invoice() -> bool:
	if stage != &"keys" or not clue:
		return false
	stage = &"invoice"
	money += REFUND
	outfit = &"apron"
	return true


# --- Respect -------------------------------------------------------------------

func rank() -> int:
	var found := 0
	for i in RANKS.size():
		if respect >= RANKS[i][0]:
			found = i
	return found


func rank_name() -> String:
	return RANKS[rank()][1]


## Points missing to the next rank, zero at the top.
func to_next_rank() -> int:
	return RANKS[rank() + 1][0] - respect if rank() + 1 < RANKS.size() else 0


## What the shop earns before the day begins.
func takings() -> int:
	return 14 + 6 * rank()


## How many times a neighbour helps with a jar of broth in one level.
func jars() -> int:
	return [0, 0, 1, 1, 2][rank()]


## Returns what this mission has brought, or nothing if it was paid before.
func honour(mission: StringName) -> Dictionary:
	if String(mission) in honours:
		return {}
	honours.append(String(mission))
	var before := rank()
	var paid := {"respect": MISSIONS[mission][0] + (STYLE if falls == falls_before else 0), "money": MISSIONS[mission][1]}
	respect += paid.respect
	money += paid.money
	paid.promoted = rank() > before
	return paid


## A favour at the counter, settled once a day: as a gift or for cash.
func favour(day: StringName, gift: bool) -> bool:
	if favoured(day):
		return false
	honours.append("favour_" + day)
	if gift:
		respect += FAVOUR
	else:
		money += FEE
	return true


func favoured(day: StringName) -> bool:
	return "favour_" + day in honours


# --- Weapons -------------------------------------------------------------------

func can_buy(weapon: StringName) -> bool:
	var price: int = Weapons.DATA[weapon].get("price", 0)
	return price > 0 and String(weapon) not in owned and money >= price


func buy(weapon: StringName) -> bool:
	if not can_buy(weapon):
		return false
	money -= Weapons.DATA[weapon].price
	owned.append(String(weapon))
	return true


## Into the right hand. What was there goes to the left, and the rest back on the walker.
func take(chosen: StringName) -> bool:
	if String(chosen) not in owned:
		return false
	if chosen != weapon:
		spare = weapon
		weapon = chosen
	return true


## Returns false if the cobbler has already got his batch.
func sell_potatoes(cheaper: bool) -> bool:
	if order != &"":
		return false
	order = &"discount" if cheaper else &"full"
	potatoes -= 1
	money += ORDER_PRICE - (DISCOUNT if cheaper else 0)
	return true


## Returns false if Mr Czesław has already got his vegetables.
func sell_stew(honest: bool) -> bool:
	if stew != &"":
		return false
	stew = &"honest" if honest else &"crate"
	parsley -= 1
	money += STEW_PRICE + (-SCALES if honest else EXTRA)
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
	state._mend(not record.has("respect"))
	# Old saves have lifetime hits and counters but no starting values for this evening.
	if not record.has("hits_before") and state.second_case():
		state.hits_before = state.hits
		state.counters_before = state.counters
		state.partial_stats = true
	# Reaching Saturday requires the parking receipt, even in a short v1 record.
	if STAGES.find(state.stage) >= STAGES.find(&"closed"):
		state.clue = true
	if state.stage == &"keys":
		state.outfit = &"tracksuit"
	return state


## Finished cases count in a save from before the album. Nobody holds one thing in both hands.
func _mend(older: bool) -> void:
	if older:
		falls_before = -1
		for row in [[&"done", &"parsley"], [&"closed", &"receipt"], [&"keys", &"bazaar"]]:
			if STAGES.find(stage) >= STAGES.find(row[0]):
				honour(row[1])
		falls_before = falls
	if not Weapons.DATA.has(weapon) or String(weapon) not in owned:
		weapon = Weapons.BAG
	if not Weapons.DATA.has(spare) or spare == weapon:
		spare = Weapons.CANE if weapon == Weapons.BAG else Weapons.BAG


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
