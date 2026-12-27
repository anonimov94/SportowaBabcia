extends "res://tests/fight_fixture.gd"
## S03–S04: one real duel, three different behaviours, teamwork and navigation.


func _run() -> void:
	await _setup(true)
	await _telegraph()
	await _parry()
	await _kinds()
	await _stale_turns()
	await _obstacle()
	await _teamwork()
	# The bot may lose. A fight that never ends is a bug.
	var wins := 0
	for i in 3:
		wins += int(await _brawl(i))
	_check(wins >= 2, "Wygrane walki: %d/3" % wins)
	quit(1 if failed else 0)


func _alone(kind: StringName, distance := 1.2) -> CharacterBody3D:
	squad.clear()
	await _ticks(2)
	combat.reset()
	player.place(Vector3(0, 0, 4), 0.0, Vector2(0, -0.2))
	var foe: CharacterBody3D = squad.add(kind, Vector3(0, 0, 4 - distance), PI)
	await _ticks(2)
	return foe


func _telegraph() -> void:
	var foe := await _alone(&"napastnik")
	_check(foe.health > 0 and foe.is_in_group("foes"), "Napastnik gotowy")
	squad.alert()
	_check(await _wait(400, func(): return foe.state == foe.State.WINDUP), "Napastnik zapowiada cios")
	_check(foe.threat and combat.health == 100.0, "Zapowiedź przed obrażeniami")
	var warned := frames
	_check(await _wait(120, func(): return combat.health < 100.0), "Cios bez obrony trafia")
	_check(frames - warned >= 20, "Czas na reakcję: %d klatek" % (frames - warned))

	# Holding the guard: the same attacks cost stamina only.
	foe = await _alone(&"napastnik")
	squad.alert()
	_mouse(MOUSE_BUTTON_RIGHT, true)
	_check(await _wait(500, func(): return combat.stamina < 95.0), "Cios w blok")
	_check(combat.health == 100.0, "Blok chroni zdrowie")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	if not failed:
		print("OK: zapowiedź, cios i blok")


func _parry() -> void:
	var foe := await _alone(&"ochroniarz")
	squad.alert()
	_check(await _wait(600, func(): return foe.state == foe.State.WINDUP), "Ochroniarz zapowiada cios")
	_check(await _wait(120, func(): return foe.time_to_impact() < 0.09), "Moment na parowanie")
	_mouse(MOUSE_BUTTON_RIGHT, true)
	_check(await _wait(20, func(): return combat.counter > 0.0), "Kontra we właściwym momencie")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	await _ticks(2)
	_check(foe.state == foe.State.STAGGER and combat.health == 100.0, "Ochroniarz odsłonięty")
	var before: float = foe.health
	await _click()
	_check(await _wait(60, func(): return foe.health < before), "Kontra trafia odsłoniętego")
	_check(before - foe.health >= 18.0, "Podwójna siła kontry")
	if not failed:
		print("OK: parowanie i kontra")


func _kinds() -> void:
	# The guard covers his front. Light hits bounce off, a heavy one opens him up.
	var foe := await _alone(&"ochroniarz", 1.0)
	_check(foe.take_hit(_blow(player.position)) == &"blocked", "Ochroniarz osłania przód")
	_check(foe.take_hit(_blow(foe.position + Vector3.FORWARD)) == &"hit", "Ochroniarz odsłonięty z tyłu")
	await _ticks(90)
	var heavy := _blow(player.position)
	heavy.heavy = true
	_check(foe.take_hit(heavy) == &"hit", "Ciężki cios przełamuje gardę")

	# The cane stops a runner in his tracks.
	foe = await _alone(&"biegacz", 1.4)
	var swipe := _blow(player.position)
	swipe.weapon = &"cane"
	foe.take_hit(swipe)
	_check(foe.state == foe.State.DOWN, "Laska zatrzymuje biegacza")
	_check(await _wait(260, func(): return foe.state != foe.State.DOWN and foe.state != foe.State.RISE), "Biegacz wstaje")

	# A finished enemy stays down and leaves the target list.
	foe = await _alone(&"napastnik")
	var beaten := [0]
	foe.beaten.connect(func(_foe): beaten[0] += 1)
	for i in 12:
		foe.take_hit(_blow(player.position))
	await _ticks(120)
	_check(foe.health == 0.0 and foe.state == foe.State.OUT and beaten[0] == 1, "Powalenie zgłoszone raz")
	_check(not foe.is_in_group("foes") and combat.nearest(30, 0) == null, "Powalony nie jest celem")
	if not failed:
		print("OK: trzy odporności i powalenie")


## A removed enemy asks for a turn once more before it disappears. It must not keep one.
func _stale_turns() -> void:
	var old: Array[Node3D] = [await _alone(&"napastnik")]
	old.append(squad.add(&"napastnik", Vector3.ZERO, PI))
	squad.clear()
	for foe in old:
		squad.grants(foe)
	var fresh: CharacterBody3D = squad.add(&"napastnik", Vector3(0, 0, 2), PI)
	_check(squad.grants(fresh), "Nowa grupa dostaje swoją turę")


func _obstacle() -> void:
	# The crate between them is 5 m wide, so there's no straight way.
	squad.clear()
	await _ticks(2)
	combat.reset()
	player.place(Vector3(0, 0, 0), 0.0, Vector2(0, -0.2))
	var foe: CharacterBody3D = squad.add(&"napastnik", Vector3(0, 0, -6), PI)
	squad.alert()
	_check(await _wait(600, func(): return foe.position.distance_to(player.position) < 1.8), "Obejście przeszkody")
	if not failed:
		print("OK: nawigacja wokół przeszkody")


func _teamwork() -> void:
	squad.clear()
	await _ticks(2)
	combat.reset()
	player.place(Vector3(0, 0, 4), 0.0, Vector2(0, -0.2))
	var guard: CharacterBody3D = squad.add(&"ochroniarz", Vector3(0, 0, 1.5), PI)
	var runner: CharacterBody3D = squad.add(&"biegacz", Vector3(1.5, 0, 0), PI)
	squad.add(&"napastnik", Vector3(-1.5, 0, 0), PI)
	combat.enabled = false
	squad.alert()
	var flanked := false
	var most := 0
	var moved := {}
	var last := {}
	for i in 900:
		await _ticks(1)
		var attacking := 0
		for foe in squad.members:
			if foe.state == foe.State.WINDUP or foe.state == foe.State.STRIKE:
				attacking += 1
			moved[foe] = moved.get(foe, 0.0) + foe.position.distance_to(last.get(foe, foe.position))
			last[foe] = foe.position
		most = maxi(most, attacking)
		if runner.state == runner.State.STRIKE and is_instance_valid(guard):
			var a: Vector3 = (guard.position - player.position).normalized()
			var b: Vector3 = (runner.position - player.position).normalized()
			flanked = flanked or rad_to_deg(a.angle_to(b)) > 55.0
	_check(flanked, "Biegacz atakuje z boku podczas nacisku ochroniarza")
	_check(most <= squad.attackers, "Limit jednoczesnych ataków: %d" % most)
	for foe in moved:
		_check(moved[foe] > 4.0, "%s stoi i czeka na swoją kolej" % foe.kind)
	combat.enabled = true
	if not failed:
		print("OK: oskrzydlanie, najwięcej naraz atakujących: ", most)


func _brawl(round_index: int) -> bool:
	squad.clear()
	await _ticks(2)
	combat.reset()
	player.place(Vector3(0, 0, 6), 0.0, Vector2(0, -0.2))
	squad.add(&"ochroniarz", Vector3(0, 0, 1), PI)
	squad.add(&"biegacz", Vector3(2, 0, 0), PI)
	squad.add(&"napastnik", Vector3(-2, 0, 0), PI)
	var cleared := [0]
	var count := func(): cleared[0] += 1
	squad.cleared.connect(count)
	squad.alert()
	var start := frames
	var won := await _fight(60 * 60, func(): return cleared[0] > 0)
	_check(won or combat.health <= 0.0, "Walka %d bez rozstrzygnięcia" % [round_index + 1])
	_check(cleared[0] == int(won), "Koniec walki zgłoszony raz")
	squad.cleared.disconnect(count)
	print("Walka %d: %s, %.0f s, zdrowie %.0f" % [round_index + 1, "wygrana" if won else "przegrana", (frames - start) / 60.0, combat.health])
	return won


func _blow(from: Vector3) -> Dictionary:
	return {"damage": 10.0, "push": 1.0, "from": from, "weapon": &"bag"}
