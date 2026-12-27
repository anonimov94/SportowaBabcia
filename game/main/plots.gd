extends "res://main/chapter.gd"
## The allotments: two groups of water collectors, then the king and his three sprinklers.

const CAPTION := "Album Gieni · dzisiaj · Działki Jutrzenka"

var king: Node3D
var _wave := 0


func enter() -> void:
	Sound.music(&"day")
	main._show_till(false)
	hud.hints = true
	jars = state.jars()
	squad.watching = false
	for sprinkler in place.sprinklers:
		sprinkler.player = player
		sprinkler.squad = squad
		sprinkler.damage_scale = squad.damage_scale
		sprinkler.soaked.connect(bark.bind(&"wet", 0.5))
	if state.stage == &"king":
		bring_walker(Vector3(-1.5, 0, -10.6), 0.0)
		_wait_for_king()
		return
	bring_walker(Vector3(-0.9, 0, 13.6), 0.0)
	main._goal("Działki Jutrzenka", "Przegoń inkasentów wody")
	for row in place.FIRST:
		squad.add(row[0], row[1], row[2])
	if state.falls > state.falls_before:
		_begin(0)
	else:
		main._later(0.4, func(): tell(CAPTION, Story.PLOTS, _begin))


func _begin(_answer: int) -> void:
	_wave = 1
	squad.watching = true
	hud.toast("Chodzik wozi broń. Zawołaj go (%s) i wybierz." % ("krzyżak w górę" if hud.gamepad else "G"))


func cleared() -> void:
	if state.stage == &"king":
		_king_beaten()
	elif _wave == 1:
		_wave = 2
		main._later(1.2, func():
			hud.bark("Przy kompoście jest ich więcej! Ja tylko mówię.", "Sąsiadka")
			squad.alerted = false
			for row in place.SECOND:
				squad.add(row[0], row[1], row[2]))
	else:
		main._save(&"king")
		main._later(1.0, _wait_for_king)


func _wait_for_king() -> void:
	main._goal("Działki Jutrzenka", "Dojdź do głównego zaworu")
	squad.watching = false
	squad.alerted = false
	king = squad.add(&"krol", place.KING_AT, PI)
	king.called.connect(_water)
	king.slipped.connect(func():
		hud.popup(king.global_position + Vector3.UP * 2.6, "POŚLIZG!", GOLD, 36)
		bark(&"slip", 0.6))
	main.boss = king
	hud.boss = king


func met() -> void:
	main._talk(Story.KING_TALK, func(_answer):
		Sound.music(&"boss")
		main._goal("Działki Jutrzenka", "Strąć koronę Zygmuntowi")
		hud.toast("Woda leci tam, gdzie stoisz. Zejdź z pasa i wciągnij w niego króla.")
		for sprinkler in place.sprinklers:
			sprinkler.spot.enabled = true
		squad.alert(), king)


## Two sprinklers obey him at first, all three once he gets angry.
func _water() -> void:
	hud.popup(king.global_position + Vector3.UP * 2.6, "WODA!", TEAL, 40)
	var count := 2 if king.health > king.max_health * 0.5 else 3
	var free: Array = place.sprinklers.filter(func(sprinkler): return sprinkler.ready_to_turn())
	free.sort_custom(func(a, b): return a.global_position.distance_to(player.global_position) < b.global_position.distance_to(player.global_position))
	for sprinkler in free.slice(0, count):
		sprinkler.aim(player.global_position)


func used(spot: String) -> bool:
	if spot.begins_with("sprinkler"):
		var sprinkler: Node3D = place.sprinklers[int(spot.trim_prefix("sprinkler"))]
		if sprinkler.aim(king.global_position, sprinkler.KICK):
			Sound.play(&"block", sprinkler.global_position)
		else:
			hud.toast("W tym zraszaczu nie ma teraz ciśnienia.")
		return true
	if spot == "valve":
		_open_water()
		return true
	return false


func _king_beaten() -> void:
	Sound.music(&"day")
	for sprinkler in place.sprinklers:
		sprinkler.spot.enabled = false
	player.combat.health = 100.0
	main._later(1.7, func():
		main._talk(Story.KING_BEATEN, func(_answer):
			main._goal("Działki Jutrzenka", "Odkręć wodę")
			place.spots.valve.enabled = true, king))


func _open_water() -> void:
	place.spots.valve.enabled = false
	Sound.play(&"spray")
	Sound.play(&"cheer")
	const Actor := preload("res://world/actor.gd")
	for row in [[&"halina", Vector3(-2.6, 0, -13.6), Vector3(-2.2, 0, -16.6)], [&"kolejka1", Vector3(2.4, 0, -13.4), Vector3(1.6, 0, -15.8)], [&"kolejka2", Vector3(0.2, 0, -13.0), Vector3(-0.4, 0, -15.2)]]:
		Actor.create(place, row[0], row[1], 0.0).walk(row[2])
	for sprinkler in place.sprinklers:
		sprinkler.celebrate()
	reward(&"plots")
	state.outfit = &"apron"
	main._save(&"jars")
	main._later(0.8, func():
		tell(CAPTION, Story.PLOTS_END, func(_answer): main._go("shop", "start"), [
			[Vector3(4.6, 2.2, -11.4), Vector3(2.8, 2.0, -12.6), Vector3(-1.0, 1.0, -18)],
			[Vector3(0.6, 1.6, -19.6), Vector3(0.2, 1.5, -19.0), Vector3(-0.8, 1.1, -15)]]))
