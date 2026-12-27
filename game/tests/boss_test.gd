extends "res://tests/fight_fixture.gd"
## S08: Janusz drops his shoulder, charges, and opens up only after hitting something solid.


func _run() -> void:
	await _setup()
	var boss: CharacterBody3D = squad.add(&"janusz", Vector3(0, 0, -6), PI)
	player.place(Vector3(0, 0, 4), 0.0, Vector2(0, -0.2))
	await _ticks(2)
	squad.alert()

	# From a distance he charges. Nobody can block it.
	_check(await _wait(600, func(): return boss.state == boss.State.CHARGE_WINDUP), "Zapowiedź szarży")
	var warned := frames
	_mouse(MOUSE_BUTTON_RIGHT, true)
	_check(await _wait(240, func(): return boss.state == boss.State.CHARGE), "Szarża")
	_check(frames - warned >= 36, "Czas na odczytanie szarży: %d klatek" % (frames - warned))
	_check(await _wait(240, func(): return combat.health < 100.0), "Szarża przechodzi przez blok")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	_check(boss.state != boss.State.DAZED, "Trafiona Gienia nie odsłania Janusza")

	# Armour: a normal hit does little and doesn't interrupt him.
	await _wait(240, func(): return boss.state == boss.State.APPROACH)
	var before: float = boss.health
	boss.take_hit(_blow())
	var armoured: float = before - boss.health
	_check(armoured > 0 and armoured < 6 and boss.state != boss.State.STAGGER, "Janusz twardy z przodu")

	# Side-step the next charge near the wall.
	combat.reset()
	player.place(Vector3(0, 0, 9.5), 0.0, Vector2(0, -0.2))
	boss.position = Vector3(0, 0, 0)
	boss.prefer_charge()
	_check(await _wait(900, func(): return boss.state == boss.State.CHARGE), "Druga szarża")
	await _wait(120, func(): return boss.position.distance_to(player.position) < 4.6)
	_key(KEY_D, true)
	await _tap(KEY_SPACE)
	_check(await _wait(180, func(): return boss.state == boss.State.DAZED), "Uderzenie w przeszkodę odsłania Janusza")
	_key(KEY_D, false)
	_check(combat.health == 100.0, "Unik przed szarżą")
	before = boss.health
	boss.take_hit(_blow())
	_check(before - boss.health > armoured * 3.0, "Odsłonięty dostaje mocniej")
	var dazed := frames
	await _wait(400, func(): return boss.state != boss.State.DAZED)
	_check(frames - dazed > 90, "Okno na atak")
	if not failed:
		print("OK: szarża, unik i odsłonięcie")

	# The bot may lose. A fight that never ends is a bug.
	var wins := 0
	for i in 3:
		squad.clear()
		await _ticks(2)
		combat.reset()
		player.place(Vector3(0, 0, 4), 0.0, Vector2(0, -0.2))
		boss = squad.add(&"janusz", Vector3(0, 0, -5), PI)
		var beaten := [0]
		boss.beaten.connect(func(_foe): beaten[0] += 1)
		squad.alert()
		var start := frames
		var won := await _duel(boss, 60 * 75)
		_check(won or combat.health <= 0.0, "Pojedynek %d bez rozstrzygnięcia" % [i + 1])
		await _ticks(30)
		_check(beaten[0] == int(won), "Zwycięstwo zgłoszone raz")
		wins += int(won)
		print("Pojedynek %d: %s, %.0f s, zdrowie %.0f" % [i + 1, "wygrany" if won else "przegrany", (frames - start) / 60.0, combat.health])
	_check(wins >= 1, "Janusza da się pokonać")
	if not failed:
		print("OK: wygrane pojedynki %d/3" % wins)
	quit(1 if failed else 0)


func _blow() -> Dictionary:
	return {"damage": 10.0, "push": 1.0, "from": player.position, "weapon": &"bag"}


func _duel(boss: CharacterBody3D, limit: int) -> bool:
	return await _fight(limit, func(): return boss.health <= 0.0)
