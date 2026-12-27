extends "res://main/chapter.gd"
## The yard of block B. Two groups of bouncers and three loudspeakers, then DJ Sebix.
## Whoever strikes on the beat strikes harder, and Gienia has beaten carpets for decades.

const CAPTION := "Album Gieni · dzisiaj · Podwórko klatki B"
## Warning before a strip booms, in beats.
const LEAD := 2
const ON_BEAT := 1.5

var sebix: Node3D
var _wave := 0
var _left := 0
var _dice := RandomNumberGenerator.new()


func enter() -> void:
	Sound.music(&"disco")
	place.clock.start()
	place.clock.beat.connect(_on_beat)
	place.dancefloor.player = player
	place.dancefloor.squad = squad
	place.dancefloor.damage_scale = squad.damage_scale
	player.combat.tempo = func(): return ON_BEAT if place.clock.on_beat() else 1.0
	player.combat.struck.connect(_on_struck)
	main._show_till(false)
	hud.hints = true
	jars = state.jars()
	squad.watching = false
	_dice.randomize()
	if state.stage == &"sebix":
		for speaker in place.speakers:
			speaker.take_hit({"damage": 999.0, "from": Vector3.ZERO})
		bring_walker(Vector3(-1.6, 0, 5.4), 0.0)
		_wait_for_sebix()
		return
	_left = place.speakers.size()
	for speaker in place.speakers:
		speaker.silenced.connect(_silenced)
	bring_walker(Vector3(-1.2, 0, 10.0), 0.0)
	_show_goal()
	for row in place.FIRST:
		squad.add(row[0], row[1], row[2])
	if state.falls > state.falls_before:
		_begin(0)
	else:
		main._later(0.4, func(): tell(CAPTION, Story.YARD, _begin))


func _begin(_answer: int) -> void:
	_wave = 1
	squad.watching = true
	hud.toast("Pas miga? Zejdź z niego. Cios w rytmie boli o połowę bardziej.")


func _show_goal() -> void:
	main._goal("Podwórko klatki B", "Ucisz kolumny: zostały %d" % _left if _left else "Rozpraw się z ochroną dyskoteki")


func _physics_process(delta: float) -> void:
	super(delta)
	if place.clock.running:
		hud.gauge = ["Rytm", place.clock.pulse(), GOLD if place.clock.on_beat() else TEAL]


func _on_struck(target: Node3D, _hit: Dictionary, result: StringName) -> void:
	if result == &"hit" and place.clock.on_beat():
		hud.popup(target.global_position + Vector3.UP * 2.35, "W RYTM!", TEAL, 26)
		bark(&"beat", 0.06)


## Every fourth beat some strips boom, as many as there are loudspeakers left.
func _on_beat(number: int) -> void:
	if main.mode != &"play" or _wave == 0 or _left == 0 or number % 4 != 0:
		return
	var strips := range(5)
	# One of them is always where she stands: standing still is not a plan.
	var under: int = place.dancefloor.strip_at(player.global_position)
	var chosen := []
	if under >= 0:
		chosen.append(under)
		strips.erase(under)
	while chosen.size() < _left:
		chosen.append(strips.pop_at(_dice.randi() % strips.size()))
	place.dancefloor.call_out(chosen, place.clock.BEAT * LEAD)


func _silenced(speaker: Node3D) -> void:
	_left -= 1
	hud.popup(speaker.global_position + Vector3.UP * 2.6, "CISZEJ!", GOLD, 40)
	bark(&"speaker", 0.8)
	_show_goal()
	squad.alert()
	_check_yard()


func cleared() -> void:
	if state.stage == &"sebix":
		_beaten()
		return
	if _wave == 1:
		_wave = 2
		main._later(1.2, func():
			squad.alerted = false
			for row in place.SECOND:
				squad.add(row[0], row[1], row[2])
			squad.alert())
	else:
		_wave = 3
		_check_yard()


func _check_yard() -> void:
	if _left > 0 or _wave < 3 or state.stage != &"yard":
		return
	main._save(&"sebix")
	main._later(1.0, _wait_for_sebix)


func _wait_for_sebix() -> void:
	main._goal("Podwórko klatki B", "Podejdź do konsoli")
	squad.watching = false
	squad.alerted = false
	_left = 0
	sebix = squad.add(&"sebix", place.SEBIX_AT, PI)
	sebix.clock_of_beat = place.clock
	sebix.dropped.connect(_drop)
	sebix.cut_off.connect(func():
		hud.popup(sebix.global_position + Vector3.UP * 2.5, "ZDARTA PŁYTA!", GOLD, 38))
	main.boss = sebix
	hud.boss = sebix


func met() -> void:
	main._talk(Story.SEBIX_TALK, func(_answer):
		main._goal("Podwórko klatki B", "Wyłącz DJ-a Sebixa")
		hud.toast("Podnosi suwak? Mocny cios go przerwie. Inaczej biegnij na ciemny pas.")
		squad.alert(), sebix)


## All strips but one. The dark one is never far away.
func _drop() -> void:
	hud.popup(sebix.global_position + Vector3.UP * 2.5, "DROP!", Color("ff3f9a"), 44)
	var under: int = maxi(0, place.dancefloor.strip_at(player.global_position))
	var safe: int = [under - 1, under + 1].filter(func(strip): return strip >= 0 and strip < 5).pick_random()
	place.dancefloor.call_out(range(5).filter(func(strip): return strip != safe), place.clock.next(place.clock.BEAT * LEAD))


func _beaten() -> void:
	place.clock.stop()
	place.dancefloor.quiet()
	hud.gauge = []
	Sound.play(&"scratch")
	Sound.music(&"night")
	player.combat.health = 100.0
	main._later(1.7, func():
		main._talk(Story.SEBIX_BEATEN, func(_answer):
			place.lights_out()
			state.outfit = &"apron"
			reward(&"yard")
			main._save(&"quiet")
			main._later(0.9, func():
				tell(CAPTION, Story.YARD_END, func(_a): main._go("shop", "start"), [
					[Vector3(-3.0, 1.6, 3.0), Vector3(-2.4, 2.6, 4.4), Vector3(0, 2.4, -8)],
					[Vector3(1.8, 1.4, player.global_position.z - 2.4), Vector3(1.4, 1.4, player.global_position.z - 2.0), player.global_position + Vector3.UP * 1.2],
					[Vector3(-7.0, 3.0, 7.0), Vector3(-6.0, 5.0, 8.6), Vector3(0, 3.0, -6)],
					[Vector3(0, 2.0, 8.8), Vector3(0, 6.4, 9.6), Vector3(0, 4.0, -8)]])), sebix))
