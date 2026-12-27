extends "res://tests/fight_fixture.gd"
## S08: Janusz drops his shoulder, charges, and opens up only after hitting something solid.

const Settings := preload("res://core/settings.gd")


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

	# The first bot only guards. It may lose, but a fight that never ends is a bug.
	# The second one answers the flash like a person and must do well.
	combat.parry_window = Settings.DIFFICULTY[1].parry
	await _match("Sama garda", 0.0, 1)
	await _match("Kontra po 0,25 s", 0.25, 3)
	quit(1 if failed else 0)


func _match(label: String, reflex: float, needed: int) -> void:
	var wins := 0
	var counters := [0]
	var count := func(_amount, result): counters[0] += int(result == &"parried")
	combat.hurt.connect(count)
	for i in 3:
		squad.clear()
		await _ticks(2)
		combat.reset()
		player.place(Vector3(0, 0, 4), 0.0, Vector2(0, -0.2))
		var boss: CharacterBody3D = squad.add(&"janusz", Vector3(0, 0, -5), PI)
		var beaten := [0]
		boss.beaten.connect(func(_foe): beaten[0] += 1)
		squad.alert()
		var start := frames
		var won := await _fight(60 * 75, func(): return boss.health <= 0.0, reflex)
		_check(won or combat.health <= 0.0, "Pojedynek %d bez rozstrzygnięcia" % [i + 1])
		await _ticks(30)
		_check(beaten[0] == int(won), "Zwycięstwo zgłoszone raz")
		wins += int(won)
		print("%s, pojedynek %d: %s, %.0f s, zdrowie %.0f" % [label, i + 1, "wygrany" if won else "przegrany", (frames - start) / 60.0, combat.health])
	combat.hurt.disconnect(count)
	_check(wins >= needed, "%s: wygrane %d/3, potrzeba %d" % [label, wins, needed])
	_check(reflex == 0.0 or counters[0] >= 6, "Kontry w pojedynkach: %d" % counters[0])
	if not failed:
		print("OK: %s, wygrane %d/3, kontry %d" % [label.to_lower(), wins, counters[0]])


func _blow() -> Dictionary:
	return {"damage": 10.0, "push": 1.0, "from": player.position, "weapon": &"bag"}
