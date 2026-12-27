extends "res://tests/fight_fixture.gd"
## S04: a player with human reflexes sees the flash, needs a moment and raises the guard.
## Pass "-- 73 threat" to react to the start of the wind-up instead of the flash.

const Settings := preload("res://core/settings.gd")
const Dummy := preload("res://combat/dummy.tscn")
const REFLEXES := [0.16, 0.25, 0.36]
const TRIES := 6

var sign_name := &"cue"
var _results := []


func _run() -> void:
	await _setup()
	var chosen := OS.get_cmdline_user_args()
	if chosen.size() > 1:
		sign_name = StringName(chosen[1])
	combat.parry_window = Settings.DIFFICULTY[1].parry
	combat.hurt.connect(func(_amount, result): _results.append(result))
	for kind in [&"napastnik", &"ochroniarz", &"biegacz", &"janusz"]:
		for reflex: float in REFLEXES:
			await _duel(kind, reflex)
	if not failed:
		print("OK: kontra po błysku, cztery typy wrogów, refleks 0,16–0,36 s")
	await _second_blow()
	await _behind()
	await _own_swing()
	await _spam()
	if not failed:
		print("OK: druga pięść, atak zza pleców, garda we własnym ciosie i klepanie bloku")
	await _off_screen()
	await _sparring()
	if not failed:
		print("OK: trenażer kontry")
	quit(1 if failed else 0)


func _facing(kind: StringName, turned := 0.0) -> CharacterBody3D:
	squad.clear()
	await _ticks(2)
	combat.reset()
	player.place(Vector3(0, 0, 4), turned, Vector2(turned, -0.2))
	var foe: CharacterBody3D = squad.add(kind, Vector3(0, 0, 2.6), PI)
	squad.alert()
	_results.clear()
	return foe


func _signalled(foe: Node3D) -> bool:
	return await _wait(900, func(): return foe.get(sign_name) == true)


## Raise the guard after a human delay. Returns what became of the blow.
func _answer(reflex: float) -> StringName:
	_results.clear()
	await _ticks(roundi(reflex * 60.0))
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _wait(80, func(): return not _results.is_empty())
	_mouse(MOUSE_BUTTON_RIGHT, false)
	await _ticks(2)
	return _results[0] if _results else &""


func _duel(kind: StringName, reflex: float) -> void:
	var foe := await _facing(kind)
	var parried := 0
	var landed := 0
	var seen := []
	for i in TRIES:
		foe.health = foe.max_health
		combat.health = 100.0
		combat.stamina = 100.0
		if kind == &"janusz":
			foe._rest = 99.0
		if not await _signalled(foe):
			break
		seen.append(await _answer(reflex))
		if seen[-1] == &"parried":
			parried += 1
			var before: float = foe.health
			await _click()
			landed += int(await _wait(40, func(): return foe.health < before))
		await _wait(300, func(): return not foe.threat)
		await _ticks(20)
	if sign_name != &"cue":
		print("%s, refleks %.2f s: kontry %d/%d" % [kind, reflex, parried, TRIES])
	_check(parried == TRIES and landed == TRIES, "%s, refleks %.2f s: kontry %d, trafione %d z %d %s" % [kind, reflex, parried, landed, TRIES, seen])


## Guarding the jab too early must not take away the chance to counter the hook.
func _second_blow() -> void:
	var foe := await _facing(&"napastnik")
	_check(await _wait(900, func(): return foe.threat), "Zapowiedź pierwszej pięści")
	_mouse(MOUSE_BUTTON_RIGHT, true)
	_check(await _wait(80, func(): return not _results.is_empty()), "Pierwsza pięść w blok")
	_check(_results.has(&"early"), "Informacja o zbyt wczesnej gardzie: %s" % [_results])
	_mouse(MOUSE_BUTTON_RIGHT, false)
	_check(await _wait(30, func(): return not foe.cue), "Koniec pierwszego błysku")
	_check(await _signalled(foe), "Błysk drugiej pięści")
	var result := await _answer(0.25)
	_check(result == &"parried", "Kontra drugiej pięści: %s" % result)


## Raising the guard turns Gienia to whoever is about to hit her.
func _behind() -> void:
	for kind in [&"napastnik", &"biegacz"]:
		var foe := await _facing(kind, PI)
		_check(await _signalled(foe), "Błysk za plecami")
		var result := await _answer(0.25)
		_check(result == &"parried", "Kontra ciosu zza pleców (%s): %s" % [kind, result])


## The guard comes up during her own wind-up and recovery, not only when she stands idle.
func _own_swing() -> void:
	squad.clear()
	await _ticks(2)
	for key in [MOUSE_BUTTON_LEFT, KEY_F]:
		for wanted in [combat.Phase.WINDUP, combat.Phase.RECOVER]:
			combat.reset()
			await _ticks(20)
			_hold({}, key, true)
			_check(await _wait(60, func(): return combat.state == combat.State.ATTACK and combat.phase == wanted), "Faza ciosu")
			_hold({key: true}, key, false)
			await _ticks(2)
			_mouse(MOUSE_BUTTON_RIGHT, true)
			_check(await _wait(3, func(): return combat.state == combat.State.BLOCK), "Garda w fazie %d" % wanted)
			_mouse(MOUSE_BUTTON_RIGHT, false)
			await _ticks(30)
	# A swing out of a held guard still goes through.
	combat.reset()
	await _ticks(20)
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _ticks(10)
	await _click()
	_check(await _wait(30, func(): return combat.state == combat.State.ATTACK and combat.phase == combat.Phase.ACTIVE), "Cios z trzymanej gardy")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	await _ticks(60)


## Tapping the guard without looking must not beat reading the enemy.
func _spam() -> void:
	var parried := 0
	var blows := 0
	for period in [10, 14, 18, 24]:
		var foe := await _facing(&"napastnik")
		for i in 900:
			foe.health = foe.max_health
			combat.health = 100.0
			combat.stamina = 100.0
			if i % period == 0:
				_mouse(MOUSE_BUTTON_RIGHT, true)
			elif i % period == period / 2:
				_mouse(MOUSE_BUTTON_RIGHT, false)
			await _ticks(1)
		_mouse(MOUSE_BUTTON_RIGHT, false)
		parried += _results.count(&"parried")
		blows += _results.size()
	_check(blows > 12 and parried <= blows * 0.4, "Klepanie bloku: %d kontr na %d ciosów" % [parried, blows])


## A blow from outside the picture gets an arrow pointing at the attacker.
func _off_screen() -> void:
	var hud: Control = load("res://ui/mission_hud.gd").new()
	root.add_child(hud)
	root.size = Vector2i(1280, 720)
	hud.size = Vector2(1280, 720)
	hud.player = player
	hud.squad = squad
	player.camera.make_current()
	# Where he starts his blow and which way the arrow should point, if there is one.
	for case in [[Vector3(0, 0, -1.6), Vector2.ZERO], [Vector3(0, 0, 3.0), Vector2.DOWN],
			[Vector3(4.5, 0, 0), Vector2.RIGHT], [Vector3(-4.5, 0, 0), Vector2.LEFT]]:
		var foe := await _facing(&"ochroniarz")
		foe.position = player.position + case[0]
		await _ticks(1)
		_check(hud.warnings().is_empty(), "Bez ciosu nie ma strzałki")
		foe._wind_up(0)
		await _ticks(1)
		var arrows: Array = hud.warnings()
		if case[1] == Vector2.ZERO:
			_check(arrows.is_empty(), "Widoczny wróg nie potrzebuje strzałki: %s" % [arrows])
		else:
			_check(arrows.size() == 1 and arrows[0].way.dot(case[1]) > 0.9, "Strzałka %s: %s" % [case[1], arrows])
	hud.queue_free()


## The training dummy hits back softly, so the counter can be practised in the cellar.
func _sparring() -> void:
	squad.clear()
	await _ticks(2)
	combat.reset()
	var dummy: Node3D = Dummy.instantiate()
	dummy.position = Vector3(0, 0, 3)
	arena.add_child(dummy)
	player.place(Vector3(0, 0, 4), 0.0, Vector2(0, -0.2))
	await _ticks(120)
	_check(not dummy.threat and combat.state == combat.State.FREE, "Zwykły manekin nie bije")
	var count := [0]
	dummy.countered.connect(func(): count[0] += 1)
	dummy.spar(player)
	_check(await _signalled(dummy), "Błysk trenażera")
	_results.clear()
	_check(await _wait(60, func(): return _results.has(&"hit")), "Trenażer trafia bez gardy")
	_check(combat.health == 100.0, "Trening nie odbiera zdrowia")
	await _wait(60, func(): return not dummy.threat)
	for i in 3:
		_check(await _signalled(dummy), "Błysk trenażera")
		var result := await _answer(0.25)
		_check(result == &"parried", "Kontra na trenażerze: %s" % result)
		await _click()
		_check(await _wait(60, func(): return count[0] == i + 1), "Policzona kontra %d" % [i + 1])
		await _wait(60, func(): return not dummy.threat)
	dummy.spar(null)
	await _ticks(2)
	_results.clear()
	await _ticks(240)
	_check(_results.is_empty() and not dummy.threat, "Koniec treningu")
