extends "res://tests/fight_fixture.gd"
## S13: after a counter Gienia may grab the attacker and throw him. Another enemy can
## break the hold. Nobody ends up stuck, and the throw hurts exactly once.

const Cartons := preload("res://world/cartons.gd")
const Foe := preload("res://enemies/enemy.gd")

var _wounds := []
var _hurts := []


func _run() -> void:
	await _setup()
	combat.hurt.connect(func(_amount, result): _hurts.append(result))
	for i in 5:
		await _at_the_wall([&"napastnik", &"biegacz", &"ochroniarz"][i % 3], i)
	_report("pięć rzutów przy ścianie")
	for i in 5:
		await _broken_hold(i)
	_report("pięć przerwanych chwytów")
	await _bowling()
	await _into_cartons()
	_report("rzut w kompana i w kartony")
	await _brawl()
	await _not_allowed()
	await _interrupted_by_reset()
	_report("chwyt tylko po kontrze, bez Janusza i bez zawieszenia po wznowieniu")
	await _car_park()
	quit(1 if failed else 0)


func _report(what: String) -> void:
	if not failed:
		print("OK: " + what)


## Gienia at `at`, turned by `heading`, and one enemy in front of her.
func _pair(kind: StringName, at: Vector3, heading: float) -> CharacterBody3D:
	squad.clear()
	await _ticks(2)
	combat.reset()
	player.place(at, heading, Vector2(heading, -0.2))
	var foe: CharacterBody3D = squad.add(kind, at + Vector3(0, 0, -1.2).rotated(Vector3.UP, heading), heading + PI)
	squad.alert()
	foe.wounded.connect(func(_foe, amount, _result): _wounds.append(amount))
	_wounds.clear()
	_hurts.clear()
	return foe


## A real blow and a real guard after the flash.
func _parry(foe: Node3D) -> void:
	_check(await _wait(900, func(): return foe.cue), "Błysk pięści")
	await _ticks(12)
	_mouse(MOUSE_BUTTON_RIGHT, true)
	_check(await _wait(60, func(): return combat.counter > 0.0), "Kontra, %s" % [_hurts])
	_mouse(MOUSE_BUTTON_RIGHT, false)
	await _ticks(2)


func _grab(foe: Node3D) -> void:
	_check(combat.catch() == foe, "Podpowiedź chwytu")
	await _tap(KEY_E)
	_check(combat.state == combat.State.GRAB and foe.state == Foe.State.HELD, "Chwyt trzyma")


## With an enemy overhead the movement keys choose where he goes.
func _steer(target: Node3D) -> void:
	_key(KEY_W, true)
	while combat.held:
		var way := target.global_position - player.global_position
		player.camera.yaw = atan2(-way.x, -way.z)
		await _ticks(1)
	_key(KEY_W, false)


## Both of them stand on the ground, inside the arena, and act again.
func _all_well(foe: Node3D, when: String) -> void:
	_check(await _wait(150, func(): return combat.state == combat.State.FREE), "%s: Gienia odzyskuje sterowanie" % when)
	_check(await _wait(240, func(): return foe.state in [Foe.State.APPROACH, Foe.State.WINDUP, Foe.State.RETREAT, Foe.State.OUT]), "%s: wróg wstaje, stan %d" % [when, foe.state])
	_check(foe.figure.position.length() < 0.01, "%s: wróg na ziemi, %s" % [when, foe.figure.position])
	_check(absf(foe.global_position.x) < 11.75 and absf(foe.global_position.z) < 11.75 and absf(foe.global_position.y) < 0.3, "%s: wróg na arenie, %s" % [when, foe.global_position])
	if foe.state == Foe.State.OUT:
		return
	var before := foe.global_position
	player.place(Vector3.ZERO, 0.0, Vector2.ZERO)
	_check(await _wait(180, func(): return foe.global_position.distance_to(before) > 0.4), "%s: wróg chodzi" % when)


func _at_the_wall(kind: StringName, i: int) -> void:
	# Five spots along the walls: thrown straight into it, along it and out of a corner.
	var spots := [[Vector3(0, 0, -9.4), 0.0], [Vector3(-9.4, 0, 0), PI / 2], [Vector3(10.9, 0, 3), 0.0],
			[Vector3(-10.9, 0, 10.9), 0.0], [Vector3(10.6, 0, -9.4), -0.6]]
	var foe: CharacterBody3D = await _pair(kind, spots[i][0], spots[i][1])
	await _parry(foe)
	var health: float = foe.health
	await _grab(foe)
	_check(_wounds.is_empty(), "Sam chwyt nie boli")
	_check(await _wait(90, func(): return foe.state == Foe.State.THROWN), "Rzut %d" % i)
	_check(await _wait(90, func(): return foe.state != Foe.State.THROWN), "Lądowanie %d" % i)
	await _ticks(20)
	_check(_wounds.size() == 1 and _wounds[0] > 0.0 and is_equal_approx(health - foe.health, minf(health, _wounds[0])),
			"Rzut %d boli raz: %s, zdrowie %.0f → %.0f" % [i, _wounds, health, foe.health])
	await _all_well(foe, "Rzut %d" % i)


## The second enemy starts his blow as she lifts the first one.
func _broken_hold(i: int) -> void:
	var foe: CharacterBody3D = await _pair(&"napastnik", Vector3(-4 + 2 * i, 0, 11.0 - 2 * i), 0.4 * i)
	await _parry(foe)
	var side := Vector3(1.15, 0, 0).rotated(Vector3.UP, 0.4 * i + (PI if i % 2 else 0.0))
	var helper: CharacterBody3D = squad.add(&"napastnik", player.global_position + side, 0.0)
	helper.rouse()
	await _ticks(1)
	helper._face(player.global_position - helper.global_position, TAU)
	helper._wind_up(0)
	helper.clock = 0.2
	var health: float = foe.health
	_hurts.clear()
	await _grab(foe)
	_check(await _wait(60, func(): return &"hit" in _hurts), "Chwyt %d przerwany, %s" % [i, _hurts])
	await _ticks(2)
	_check(foe.state != Foe.State.HELD and foe.state != Foe.State.THROWN, "Wróg %d puszczony" % i)
	await _ticks(30)
	_check(foe.health == health and _wounds.is_empty(), "Przerwany rzut %d nie boli: %s" % [i, _wounds])
	squad.members.erase(helper)
	helper.remove_from_group("foes")
	helper.queue_free()
	await _all_well(foe, "Przerwany chwyt %d" % i)


func _bowling() -> void:
	var foe: CharacterBody3D = await _pair(&"napastnik", Vector3(0, 0, 4), 0.0)
	await _parry(foe)
	var pin: CharacterBody3D = squad.add(&"biegacz", Vector3(0.3, 0, 0.6), PI)
	var health: float = pin.health
	await _grab(foe)
	await _steer(pin)
	_check(await _wait(150, func(): return pin.state == Foe.State.DOWN or pin.state == Foe.State.OUT), "Rzut przewraca kompana")
	_check(pin.health < health, "Kompan też oberwał")
	await _all_well(foe, "Kręgle")


func _into_cartons() -> void:
	var mark := Node3D.new()
	mark.position = Vector3(0, 0, 0.8)
	arena.add_child(mark)
	var plain := await _thrown_at(mark)
	var pile: Node3D = Cartons.create(arena, mark.position)
	var boxed := await _thrown_at(pile)
	mark.free()
	_check(boxed > plain, "Kartony bolą bardziej: %.0f i %.0f" % [boxed, plain])
	_check(pile.burst, "Kartony się rozsypały")
	await _ticks(180)
	for box in pile.boxes:
		var at: Vector3 = box.global_position
		_check(at.is_finite() and at.y > 0.05 and at.y < 0.6 and absf(at.x) < 12 and absf(at.z) < 12, "Karton leży na ziemi: %s" % at)
	pile.free()


func _thrown_at(target: Node3D) -> float:
	var foe: CharacterBody3D = await _pair(&"napastnik", Vector3(0, 0, 4), 0.0)
	await _parry(foe)
	await _grab(foe)
	await _steer(target)
	_check(await _wait(150, func(): return not _wounds.is_empty()), "Lądowanie")
	return _wounds[0] if _wounds else 0.0


## Real fights with three enemies: whoever gets thrown comes back or stays down.
func _brawl() -> void:
	throws = true
	var count := [0, 0, 0]
	combat.heaved.connect(func(_foe): count[0] += 1)
	for i in 3:
		squad.clear()
		await _ticks(2)
		combat.reset()
		player.place(Vector3(0, 0, 5), 0.0, Vector2(0, -0.2))
		for j in 3:
			squad.add([&"ochroniarz", &"napastnik", &"biegacz"][j], Vector3(-2 + 2 * j, 0, -1), PI)
		squad.alert()
		var won := await _fight(3600, func(): return squad._standing() == 0, 0.2)
		count[1 if won else 2] += 1
		await _ticks(90)
		for foe in squad.members:
			_check(foe.state not in [Foe.State.HELD, Foe.State.THROWN], "Bójka %d: nikt nie wisi, stan %d" % [i, foe.state])
			_check(absf(foe.global_position.x) < 11.9 and absf(foe.global_position.z) < 11.9, "Bójka %d: wszyscy na arenie" % i)
	throws = false
	_check(count[0] >= 3 and count[1] >= 2, "Rzuty %d, wygrane %d, przegrane %d" % count)
	_report("trzy bójki, rzutów %d, wygrane %d z 3" % [count[0], count[1]])


## Forty throws all over the real car park, in random directions: between the cars, at
## the walls, the barrier and the bollards. Wherever he lands, he can walk back to Gienia.
func _car_park() -> void:
	squad.clear()
	arena.get_child(0).queue_free()
	var place: Node3D = load("res://world/parking.gd").new()
	arena.add_child(place)
	squad.prepare(place, player)
	await _ticks(6)
	var map := player.get_world_3d().navigation_map
	var start: Vector3 = place.entries.boss[0]
	var ends := {}
	var note := func(_foe, on): ends[on] = ends.get(on, 0) + 1
	var thrown := 0
	for i in 400:
		if thrown == 40 or failed:
			break
		var at := NavigationServer3D.map_get_random_point(map, 1, false)
		# The walkable mesh floats half a metre above the ground.
		if at.y > 0.6 or not _reaches(map, at, start):
			continue
		at.y = 0.0
		thrown += 1
		var heading := randf() * TAU
		squad.clear()
		await _ticks(2)
		combat.reset()
		player.place(at, heading, Vector2(heading, -0.2))
		var foe: CharacterBody3D = squad.add([&"napastnik", &"biegacz", &"ochroniarz"][i % 3], at, heading + PI)
		foe.landed.connect(note)
		squad.alert()
		foe._stagger(1.35)
		combat._open = foe
		combat.counter = 1.3
		await _grab(foe)
		_check(await _wait(150, func(): return foe.state in [Foe.State.RISE, Foe.State.OUT]), "Rzut z %s: lądowanie, stan %d" % [at, foe.state])
		_check(await _wait(150, func(): return foe.state == Foe.State.APPROACH or foe.state == Foe.State.WINDUP), "Rzut z %s: wstaje, stan %d" % [at, foe.state])
		_check(absf(foe.global_position.y) < 0.3 and _reaches(map, foe.global_position, at), "Rzut z %s w stronę %.1f: utknął w %s" % [at, heading, foe.global_position])
	_check(thrown == 40 and ends.has(&"wall") and ends.has(&"floor"), "Rzuty na parkingu: %d, %s" % [thrown, ends])
	_report("czterdzieści rzutów po całym parkingu: %s" % ends)


func _reaches(map: RID, from: Vector3, to: Vector3) -> bool:
	var flat := Vector3(1, 0, 1)
	if ((NavigationServer3D.map_get_closest_point(map, from) - from) * flat).length() > 0.75:
		return false
	var path := NavigationServer3D.map_get_path(map, from, to, true)
	return not path.is_empty() and ((path[-1] - to) * flat).length() < 0.75


func _not_allowed() -> void:
	var foe: CharacterBody3D = await _pair(&"napastnik", Vector3(0, 0, 4), 0.0)
	await _tap(KEY_E)
	_check(combat.catch() == null and combat.state == combat.State.FREE, "Bez kontry nie ma chwytu")
	foe = await _pair(&"janusz", Vector3(0, 0, 4), 0.0)
	await _parry(foe)
	await _tap(KEY_E)
	_check(combat.catch() == null and combat.state != combat.State.GRAB, "Janusz jest za ciężki")
	# The window closes.
	foe = await _pair(&"napastnik", Vector3(0, 0, 4), 0.0)
	await _parry(foe)
	await _wait(120, func(): return combat.counter <= 0.0)
	_check(combat.catch() == null, "Po oknie kontry nie ma chwytu")


func _interrupted_by_reset() -> void:
	var foe: CharacterBody3D = await _pair(&"napastnik", Vector3(0, 0, 4), 0.0)
	await _parry(foe)
	await _grab(foe)
	combat.reset()
	await _ticks(3)
	_check(foe.state != Foe.State.HELD, "Wznowienie puszcza wroga")
	foe = await _pair(&"napastnik", Vector3(0, 0, 4), 0.0)
	await _parry(foe)
	await _grab(foe)
	squad.clear()
	await _ticks(60)
	_check(combat.state == combat.State.FREE, "Znikający wróg nie blokuje Gieni")
