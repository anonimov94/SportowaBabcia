extends "res://tests/course_fixture.gd"
## S02: single hits, combos, reach and misses against the training dummy.

var dummy: Node3D
var combat: Node
var outside_contact := 0


func _run() -> void:
	await _setup()
	await _tap(KEY_T)
	dummy = course.get_node("Dummy")
	combat = player.get_node("Combat")
	combat.struck.connect(func(_target, _hit, _result):
		if combat.phase != combat.Phase.ACTIVE:
			outside_contact += 1)

	for weapon in [&"bag", &"cane"]:
		if combat.weapon != weapon:
			await _tap(KEY_Q)
		_check(combat.weapon == weapon, "Zmiana broni na %s" % weapon)
		for i in 10:
			await _stand(1.0)
			var before: int = dummy.hits
			await _attack(MOUSE_BUTTON_LEFT)
			_check(dummy.hits == before + 1, "%s, cios %d: trafień %d" % [weapon, i + 1, dummy.hits - before])
		if not failed:
			print("OK: 10 pojedynczych trafień, ", weapon)
	_check(outside_contact == 0, "Obrażenia poza kontaktem")

	# The cane reaches further than the bag. Too far away, both miss.
	await _stand(1.95)
	_check(await _hits(MOUSE_BUTTON_LEFT) == 1, "Laska powinna sięgnąć")
	await _tap(KEY_Q)
	await _stand(1.95)
	_check(await _hits(MOUSE_BUTTON_LEFT) == 0, "Torebka nie powinna sięgnąć")
	await _stand(3.2)
	_check(await _hits(MOUSE_BUTTON_LEFT) == 0, "Pudło torebką")
	if not failed:
		print("OK: zasięg i pudło")

	await _stand(1.0)
	var light: float = dummy.damage
	await _attack(MOUSE_BUTTON_LEFT)
	light = dummy.damage - light
	var heavy: float = dummy.damage
	var stamina: float = combat.stamina
	await _stand(1.0)
	_key(KEY_F, true)
	await _ticks(2)
	_key(KEY_F, false)
	_check(combat.stamina < stamina - 10, "Koszt ciężkiego ciosu")
	await _until_free()
	_check(dummy.damage - heavy > light * 1.8, "Siła ciężkiego ciosu")

	# Three quick clicks make one combo, each with a single hit.
	await _stand(1.0)
	var start: int = dummy.hits
	var steps := {}
	for i in 90:
		if i % 10 == 0 and i < 40:
			_mouse(MOUSE_BUTTON_LEFT, true)
		if i % 10 == 4:
			_mouse(MOUSE_BUTTON_LEFT, false)
		await _ticks(1)
		if combat.state == combat.State.ATTACK:
			steps[combat.combo] = true
	await _until_free()
	_check(steps.has(0) and steps.has(1) and steps.has(2), "Trzy ciosy kombinacji: %s" % [steps.keys()])
	_check(dummy.hits - start == steps.size(), "Jedno trafienie na cios w kombinacji")

	# Attack out of a run without losing control afterwards.
	await _stand(3.4)
	await _look(-PI / 2)
	start = dummy.hits
	_key(KEY_W, true)
	for i in 80:
		await _ticks(1)
		if player.position.distance_to(dummy.position) < 1.9:
			break
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _ticks(3)
	_mouse(MOUSE_BUTTON_LEFT, false)
	_key(KEY_W, false)
	await _until_free()
	_check(dummy.hits == start + 1, "Cios z biegu")
	var place := player.position
	await _look(PI / 2)
	_key(KEY_W, true)
	await _ticks(20)
	_key(KEY_W, false)
	_check(player.position.distance_to(place) > 0.5, "Ruch po ciosie")
	if not failed:
		print("OK: ciężki cios, kombinacja i cios z biegu")
	quit(1 if failed else 0)


func _stand(distance: float) -> void:
	await _until_free()
	player.place(dummy.position + Vector3.LEFT * distance, -PI / 2, Vector2(-PI / 2, -0.2))
	combat.stamina = 100.0
	await _ticks(20)


func _attack(button: MouseButton) -> void:
	_mouse(button, true)
	await _ticks(2)
	_mouse(button, false)
	_check(combat.state == combat.State.ATTACK, "Reakcja na przycisk")
	await _until_free()


func _hits(button: MouseButton) -> int:
	var before: int = dummy.hits
	await _attack(button)
	return dummy.hits - before


func _until_free() -> void:
	for i in 240:
		if combat.state == combat.State.FREE:
			return
		await _ticks(1)
	_check(false, "Gienia nie odzyskała sterowania")
