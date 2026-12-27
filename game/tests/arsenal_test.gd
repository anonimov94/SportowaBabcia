extends "res://tests/fight_fixture.gd"
## A1: every new weapon has its own rule and its own price for it. The walker comes when
## called and clears the way. Pass "-- 73 walek" and so on to run one part.

const Walker := preload("res://world/walker.gd")
const Weapons := preload("res://combat/weapons.gd")
const PARTS := {
	"rece": "_hands", "trzepaczka": "_beater", "walek": "_pin", "parasolka": "_umbrella",
	"siatka": "_potatoes", "autobus": "_rush", "chodzik": "_walker",
}


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var only := args[1] if args.size() > 1 else ""
	_check(only == "" or PARTS.has(only), "Nieznana część: " + only)
	await _setup()
	for part: String in PARTS:
		if only in ["", part]:
			await _fresh()
			await call(PARTS[part])
	if not failed:
		print("OK: " + (only if only else "bronie, pośpiech na autobus i chodzik"))
	quit(1 if failed else 0)


func _fresh() -> void:
	squad.clear()
	await _ticks(2)
	player.place(Vector3.ZERO, 0.0, Vector2.ZERO)
	combat.reset()
	combat.can_rush = false
	_take(&"bag", &"cane")


func _take(weapon: StringName, spare: StringName) -> void:
	combat.weapon = weapon
	combat.spare = spare
	player.gienia.hold(weapon, spare)


## An enemy who stands in front of her and does nothing.
func _target(kind: StringName, at := Vector3(0, 0, -1.15)) -> CharacterBody3D:
	var foe: CharacterBody3D = squad.add(kind, at, PI)
	foe.health = 400.0
	foe.max_health = 400.0
	foe.rouse()
	squad.alerted = true
	foe._cooldown = 1000.0
	# He waits right here instead of circling.
	foe.data = foe.data.duplicate()
	foe.data.ring = 1.0
	return foe


func _hands() -> void:
	_take(&"pin", &"umbrella")
	await _tap(KEY_Q)
	_check(combat.weapon == &"umbrella" and combat.spare == &"pin", "Q zamienia ręce: %s, %s" % [combat.weapon, combat.spare])
	var shown: Array = player.gienia._weapons.keys().filter(func(kind): return player.gienia._weapons[kind].visible)
	_check(shown.size() == 2 and &"pin" in shown and &"umbrella" in shown, "W rękach tylko dwie bronie: %s" % [shown])
	_take(&"bag", &"cane")
	await _tap(KEY_Q)
	_check(combat.weapon == &"cane" and combat.spare == &"bag", "Torebka i laska jak dawniej")


func _beater() -> void:
	_take(&"beater", &"bag")
	var foe := _target(&"ochroniarz", Vector3(0, 0, -1.3))
	foe.data.erase("shield")
	combat.stamina = 40.0
	combat._rested = -100.0
	var steps := {}
	for i in 120:
		if i % 6 == 0:
			_mouse(MOUSE_BUTTON_LEFT, i % 12 == 0)
		await _ticks(1)
		if combat.state == combat.State.ATTACK:
			steps[combat.combo] = true
	_mouse(MOUSE_BUTTON_LEFT, false)
	_check(steps.size() == 4, "Cztery ciosy w serii: %s" % [steps.keys()])
	_check(combat.stamina > 45.0, "Trafienia trzepaczką oddają siły: %.0f" % combat.stamina)


func _pin() -> void:
	_take(&"bag", &"pin")
	var foe := _target(&"biegacz")
	var short := await _reel_after(foe)
	await _wait(120, func(): return foe.state == foe.State.APPROACH and combat.state == combat.State.FREE)
	foe._streak = 0
	foe.global_position = player.global_position + Vector3(0, 0, -1.0)
	_take(&"pin", &"bag")
	var long := await _reel_after(foe)
	_check(long > short + 0.35, "Po wałku stoi dłużej: %.2f s, po torebce %.2f s" % [long, short])
	# The third blow goes through a shield, the first one doesn't.
	squad.clear()
	await _ticks(2)
	var guard := _target(&"ochroniarz", Vector3(0, 0, -1.1))
	_check(guard.take_hit({"damage": 10.0, "push": 1.0, "from": player.global_position}) == &"blocked", "Tarcza trzyma zwykły cios")
	var third: Dictionary = Weapons.DATA[&"pin"].light[2]
	combat._begin(third, 2)
	var health: float = guard.health
	await _ticks(40)
	_check(guard.health < health - 10.0, "Trzeci cios wałkiem przebija tarczę")


func _reel_after(foe: CharacterBody3D) -> float:
	await _click()
	_check(await _wait(40, func(): return foe.state == foe.State.STAGGER), "Cios %s trafia" % combat.weapon)
	var start := frames
	await _wait(200, func(): return foe.state != foe.State.STAGGER)
	return (frames - start) / 60.0


func _umbrella() -> void:
	var left := {}
	for weapon in [&"cane", &"umbrella"]:
		combat.reset()
		_take(weapon, &"bag")
		_mouse(MOUSE_BUTTON_RIGHT, true)
		await _ticks(50)
		_check(player.take_hit({"damage": 20.0, "push": 1.0, "from": Vector3(0, 0, -2)}) == &"blocked", "Blok: %s" % weapon)
		left[weapon] = combat.stamina
		await _ticks(10)
		# Water and bass go through a cane, but not through an open umbrella.
		var splash: StringName = player.take_hit({"damage": 8.0, "push": 1.0, "from": Vector3(0, 0, -2), "unblockable": true, "splash": true})
		_check(splash == (&"blocked" if weapon == &"umbrella" else &"hit"), "Strumień i %s: %s" % [weapon, splash])
		_mouse(MOUSE_BUTTON_RIGHT, false)
		await _ticks(90)
	_check(left[&"umbrella"] > left[&"cane"] + 10.0, "Blok parasolką mniej męczy: %s" % left)
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _ticks(50)
	_check(player.take_hit({"damage": 8.0, "push": 1.0, "from": Vector3(0, 0, -2), "unblockable": true}) == &"hit", "Szarży parasolka nie zatrzyma")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	await _ticks(60)


func _potatoes() -> void:
	_take(&"potatoes", &"bag")
	var foe := _target(&"biegacz")
	await _click()
	_check(await _wait(60, func(): return foe.state == foe.State.DOWN), "Lekki wróg leży po jednym ciosie siatką")
	_check(combat.stamina < 95.0, "Lekki cios siatką męczy: %.0f" % combat.stamina)
	await _wait(120, func(): return combat.state == combat.State.FREE)
	combat.stamina = 4.0
	combat._rested = 0.0
	await _click()
	_check(combat.state == combat.State.FREE, "Bez sił nie ma zamachu")


func _rush() -> void:
	for learnt in [false, true]:
		await _fresh()
		combat.can_rush = learnt
		var first := _target(&"napastnik", Vector3(0, 0, -6.2))
		var second := _target(&"biegacz", Vector3(0.3, 0, -7.4))
		for foe in [first, second]:
			foe.set_physics_process(false)
		_key(KEY_SHIFT, true)
		_key(KEY_W, true)
		await _wait(120, func(): return player.global_position.z < -3.6)
		await _click()
		await _ticks(30)
		_key(KEY_W, false)
		_key(KEY_SHIFT, false)
		await _wait(90, func(): return combat.state == combat.State.FREE)
		var fallen: Array = [first, second].filter(func(foe): return foe.state == foe.State.DOWN)
		_check(fallen.size() == (2 if learnt else 0), "Pośpiech %s: przewróconych %d" % ["poznany" if learnt else "jeszcze nieznany", fallen.size()])
		if learnt:
			_check(player.global_position.z < -7.0, "Gienia przebiega przez obu: %.1f" % player.global_position.z)
			_check(combat.stamina < 90.0, "Pośpiech męczy")


func _walker() -> void:
	var walker: Node3D = Walker.create(arena, Vector3(8, 0, -8))
	walker.squad = squad
	walker.player = player
	walker.stock(["bag", "cane", "beater"], &"bag", &"cane")
	var racked: Array = walker.racked()
	_check(racked == [&"beater"], "Na chodziku to, czego nie ma w rękach: %s" % [racked])
	var foe := _target(&"napastnik", Vector3(4, 0, -4))
	foe.set_physics_process(false)
	var health: float = combat.health
	_check(walker.summon(20.0), "Chodzik rusza na zawołanie")
	_check(not walker.summon(20.0), "Drugie zawołanie w drodze nic nie robi")
	_check(await _wait(60 * 5, func(): return not walker.rolling), "Chodzik dojeżdża")
	var gap: float = walker.global_position.distance_to(player.global_position)
	_check(gap < 1.8 and gap > 0.6, "Staje obok Gieni: %.1f m" % gap)
	_check(walker.spot.enabled and gap < walker.spot.radius, "Można sięgnąć po broń")
	_check(foe.state == foe.State.DOWN and foe.health < 400.0, "Po drodze kosi lekkiego wroga")
	_check(combat.health == health, "Gieni nic nie robi")
	_check(walker.waiting() > 15.0 and not walker.summon(20.0), "Potem odpoczywa: %.0f s" % walker.waiting())
	await _ticks(60 * 20)
	_check(walker.waiting() == 0.0, "Po dwudziestu sekundach znów gotowy")
	# Behind a wall it stops at the end of the way instead of rolling for ever.
	player.place(Vector3(-9, 0, 9), 0.0, Vector2.ZERO)
	_check(walker.summon(5.0) and await _wait(60 * 6, func(): return not walker.rolling), "Drugi przejazd")
	walker.queue_free()
