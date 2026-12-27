extends "res://main/chapter.gd"
## The shop between the pages of the album: a customer, a favour, the walker by the
## counter and the summary of the last page.

const Actor := preload("res://world/actor.gd")
const VISITS := {
	&"errand": {"who": &"halina", "goal": "Trzeci dzień · Warzywniak", "serve": "Obsłuż panią Halinę", "door": "Jedź na działki", "next": &"plots", "place": "allotment",
		"talk": Story.ERRAND, "gift": Story.ERRAND_GIFT, "sold": Story.ERRAND_SOLD},
	&"noise": {"who": &"szewc", "goal": "Czwarty dzień · Warzywniak", "serve": "Obsłuż szewca Mietka", "door": "Wyjdź na podwórko", "next": &"yard", "place": "courtyard",
		"talk": Story.NOISE, "gift": Story.NOISE_GIFT, "sold": Story.NOISE_SOLD},
}

var _customer: Node3D


func enter() -> void:
	place.close(false)
	place.show_parsley(state.parsley)
	place.show_potatoes(state.potatoes)
	Sound.music(&"day")
	main._show_till()
	if Story.PAGES.has(state.stage):
		main._goal("Warzywniak", "Album Gieni")
		_summary()
		return
	var visit: Dictionary = VISITS[state.stage]
	bring_walker(Vector3(2.7, 0, -2.3), 0.5, true)
	hud.walker = null
	place.spots.walker.label = "Zajrzyj do chodzika"
	place.spots.door.label = visit.door
	place.spots.notebook.enabled = true
	if state.favoured(state.stage):
		_ready_to_go()
		return
	walker.spot.enabled = false
	main._goal(visit.goal, visit.serve)
	hud.toast("Utarg z rana: +%d zł" % state.takings())
	_customer = Actor.create(main.world, visit.who, Vector3(-0.7, 0, 1.4), 0.0)
	place.spots.counter.label = visit.serve
	place.spots.counter.enabled = true
	main._later(0.6, func(): Sound.play(&"bell"))


func used(spot: String) -> bool:
	var visit: Dictionary = VISITS.get(state.stage, {})
	match spot:
		"counter":
			place.spots.counter.enabled = false
			main._talk(visit.talk, _settle, _customer)
		"door":
			state.outfit = &"tracksuit"
			player.combat.health = 100.0
			main._save(visit.next)
			main._go(visit.place, "start")
		_:
			return false
	return true


func _settle(answer: int) -> void:
	var visit: Dictionary = VISITS[state.stage]
	var gift := answer == 0
	if state.favour(state.stage, gift):
		Sound.play(&"till")
		var note := "+%d respektu" % state.FAVOUR if gift else "+%d zł" % state.FEE
		hud.popup(player.global_position + Vector3(0, 1.7, 0.9), note, TEAL if gift else GOLD, 30)
	main._show_till()
	main._save(state.stage)
	main._talk(visit.gift if gift else visit.sold, func(_answer):
		_customer.walk(Vector3(0, 0, 3.6), 0.0, true)
		if state.stage == &"errand":
			main._talk(Story.WALKER, func(_a): _ready_to_go(), walker)
		else:
			_ready_to_go(), _customer)


func _ready_to_go() -> void:
	walker.spot.enabled = true
	place.spots.door.enabled = true
	main._goal(VISITS[state.stage].goal, "Zajrzyj do chodzika, potem w drogę")


func _summary() -> void:
	var page: Array = Story.PAGES[state.stage]
	var falls: int = state.falls - state.falls_before
	main.mode = &"over"
	main._write_notes()
	main.menu.verdict = page[0]
	main.menu.summary = [
		page[1], page[2], page[3],
		"W kasie: %d zł     Upadki na tej karcie: %d" % [state.money, falls],
		"Respekt: %d · %s%s" % [state.respect, state.rank_name(), ", do następnej rangi %d" % state.to_next_rank() if state.to_next_rank() else ""],
	]
	main.menu.next_day = state.NEXT.has(state.stage)
	main.menu.next_label = page[4]
	main.menu.open(&"over")
	main._grab_mouse(false)
