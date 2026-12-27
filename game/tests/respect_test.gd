extends SceneTree
## A1: respect and money. Every mission pays once, ranks bring perks, an older save gets
## the respect it has already earned, and weapons are bought and swapped at the walker.

const State := preload("res://core/state.gd")
const FILE := "user://test_respekt.json"

var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	State.path = FILE
	_pays_once()
	_favours()
	_ranks()
	_older_saves()
	_days()
	_walker()
	State.erase()
	if not failed:
		print("OK: respekt, rangi, zarobki, starsze zapisy i chodzik")
	quit(1 if failed else 0)


func _pays_once() -> void:
	var state := State.new()
	_check(state.respect == 0 and state.rank() == 0, "Nowa gra bez respektu")
	var paid: Dictionary = state.honour(&"race")
	_check(paid.respect == 25 and paid.money == 40, "Bieg bez upadku: %s" % paid)
	_check(state.respect == 25 and state.money == 67, "Kasa i respekt po biegu: %d zł, %d" % [state.money, state.respect])
	_check(state.honour(&"race").is_empty() and state.respect == 25 and state.money == 67, "Nagroda za misję tylko raz")
	state.save()
	var copy := State.read()
	_check(copy.respect == 25 and copy.honour(&"race").is_empty() and copy.money == 67, "Nagroda nie wraca po odczycie")
	# A fall costs the bonus for style, never the reward itself.
	copy.falls += 1
	paid = copy.honour(&"plots")
	_check(paid.respect == 30 and paid.money == 60, "Działki z upadkiem: %s" % paid)


func _favours() -> void:
	var state := State.new()
	_check(state.favour(&"errand", true) and state.respect == State.FAVOUR and state.money == 27, "Po sąsiedzku: respekt")
	_check(not state.favour(&"errand", false) and state.money == 27, "Jedna przysługa dziennie")
	_check(state.favour(&"noise", false) and state.respect == State.FAVOUR and state.money == 27 + State.FEE, "Za gotówkę: kasa")
	state.save()
	_check(State.read().favoured(&"noise") and not State.read().favour(&"errand", true), "Przysługi po odczycie")


func _ranks() -> void:
	var state := State.new()
	var names := {}
	var before := -1
	for points in 240:
		state.respect = points
		_check(state.rank() >= before, "Ranga nie spada przy %d" % points)
		before = state.rank()
		names[state.rank_name()] = points
		_check(state.rank() == State.RANKS.size() - 1 or state.to_next_rank() > 0, "Do następnej rangi przy %d" % points)
	_check(names.size() == State.RANKS.size(), "Rangi: %s" % [names.keys()])
	_check(state.to_next_rank() == 0, "Ostatnia ranga")
	state.respect = 0
	var poor: int = state.takings()
	state.respect = 200
	_check(state.takings() > poor, "Respekt podnosi utarg: %d, %d" % [poor, state.takings()])
	state.respect = 59
	_check(state.jars() == 0, "Bez rangi nikt nie rzuca słoika")
	state.respect = 60
	_check(state.jars() == 1, "Nasza Gienia dostaje słoik")
	state.respect = 180
	_check(state.jars() == 2, "Legenda dostaje dwa")
	# The whole album without a fall, always choosing respect, makes a legend.
	var best := State.new()
	var worst := State.new()
	for mission: StringName in State.MISSIONS:
		best.honour(mission)
		worst.falls += 1
		worst.honour(mission)
	_check(best.rank() == State.RANKS.size() - 1, "Najlepszy przebieg: %d, %s" % [best.respect, best.rank_name()])
	_check(worst.rank() == State.RANKS.size() - 2, "Przebieg z upadkami: %d, %s" % [worst.respect, worst.rank_name()])


## Saves from before the album know nothing about respect. Finished cases count.
func _older_saves() -> void:
	for row in [["night", 0], ["done", 20], ["evening", 20], ["closed", 40], ["saturday", 40], ["market", 40], ["bazaar", 40], ["keys", 65]]:
		_write({"version": 1, "stage": row[0], "money": 123, "weapon": "cane", "outfit": "apron", "falls": 5})
		var old := State.read()
		_check(old != null and old.respect == row[1], "Zapis %s: respekt %s" % [row[0], old.respect if old else "brak"])
		_check(old.money == 123, "Starszy zapis bez dodatkowych pieniędzy")
		_check(old.weapon == &"cane" and old.spare == &"bag", "Laska w prawej, torebka w lewej: %s, %s" % [old.weapon, old.spare])
		_check(old.owned.size() == 2, "Dwie bronie w starszym zapisie")
		old.save()
		_check(State.read().respect == row[1], "Respekt nie rośnie od samego wczytania")
	_write({"version": 1, "stage": "keys", "weapon": "bazooka", "spare": "cane", "respect": 65})
	_check(State.read().weapon == &"bag", "Nieznana broń w zapisie")


## The album follows the market. Mornings bring takings, evenings in the past do not.
func _days() -> void:
	var state := State.new()
	state.stage = &"invoice"
	state.respect = 65
	state.money = 100
	state.falls = 3
	var route := []
	for i in 4:
		var money: int = state.money
		state.next_day()
		route.append(state.stage)
		var shop: bool = state.stage in [&"errand", &"noise"]
		_check(state.money == money + (state.takings() if shop else 0), "%s: utarg %d zł" % [state.stage, state.money - money])
		_check(state.outfit == {&"race": &"young", &"errand": &"apron", &"queue": &"coat", &"noise": &"apron"}[state.stage], "Strój: %s, %s" % [state.stage, state.outfit])
		_check(state.falls_before == 3 and state.health == 100.0, "Nowa karta liczy upadki od nowa")
		state.stage = {&"race": &"medal", &"errand": &"jars", &"queue": &"paper", &"noise": &"quiet"}[state.stage]
	_check(route == [&"race", &"errand", &"queue", &"noise"], "Kolejność kart: %s" % [route])
	_check(state.album() and not State.new().album(), "Album zaczyna się po bazarze")


func _walker() -> void:
	var state := State.new()
	state.money = 50
	_check(not state.buy(&"umbrella") and state.money == 50, "Za droga parasolka")
	_check(state.buy(&"beater") and state.money == 5 and "beater" in state.owned, "Trzepaczka za 45 zł")
	_check(not state.buy(&"beater") and state.money == 5, "Drugi raz tej samej nie sprzedają")
	_check(not state.buy(&"potatoes"), "Siatki ze wspomnienia nie da się kupić")
	_check(not state.take(&"pin") and state.weapon == &"bag", "Nie można wziąć cudzego wałka")
	_check(state.take(&"beater") and state.weapon == &"beater" and state.spare == &"bag", "Trzepaczka w prawej, torebka w lewej")
	_check(state.take(&"bag") and state.weapon == &"bag" and state.spare == &"beater", "Zamiana rąk")
	_check(state.take(&"cane") and state.weapon == &"cane" and state.spare == &"bag", "Laska z chodzika")
	state.save()
	var copy := State.read()
	_check(copy.owned.size() == 3 and copy.weapon == &"cane" and copy.spare == &"bag" and copy.take(&"beater"), "Zawartość chodzika po odczycie")


func _write(record: Dictionary) -> void:
	State.erase()
	var handle := FileAccess.open(FILE, FileAccess.WRITE)
	handle.store_string(JSON.stringify(record))
	handle.close()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
