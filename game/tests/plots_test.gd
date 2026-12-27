extends "res://tests/mission_test.gd"
## Allotments: a morning in the shop, two groups of collectors, the king and his sprinklers.
## Everything with keys, as a player would.

const Sprinkler := preload("res://world/sprinkler.gd")


func _run() -> void:
	_sandbox()
	await _open()
	var parts := {"calosc": _whole, "gotowka": _for_cash, "poslizg": _slip, "parasolka": _umbrella, "krzyk": _shout, "kopniak": _kick, "rosol": _broth, "zakupy": _shopping}
	var wanted := OS.get_cmdline_user_args().slice(1)
	for part in parts:
		if wanted.is_empty() or part in wanted:
			await parts[part].call()
	_clean()
	if not failed:
		print("OK: działki, król i zraszacze ", " ".join(wanted))
	quit(1 if failed else 0)


func _start(stage: StringName, also := {}) -> void:
	var saved := State.new()
	saved.stage = stage
	saved.outfit = &"tracksuit" if stage in [&"plots", &"king"] else &"apron"
	saved.money = 40
	saved.rewarded = true
	saved.falls = 1
	for field in also:
		saved.set(field, also[field])
	saved.save()
	await _reload()


func _favour(answer: int) -> void:
	await _start(&"medal", {"respect": 70})
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Podsumowanie wyścigu")
	await _press("Następny dzień")
	await _arrive("shop")
	_check(main.state.stage == &"errand" and main.state.money == 40 + main.state.takings(), "Poranny utarg: %d zł" % main.state.money)
	_check(not main.place.spots.door.enabled, "Najpierw klientka")
	await _use("counter")
	# One conversation leads straight into the next.
	await _talk(answer)


func _whole() -> void:
	await _favour(0)
	var money: int = main.state.money
	_check(main.state.respect == 80, "Przysługa: respekt %d" % main.state.respect)
	await _reload()
	_check(main.state.respect == 80 and not main.place.spots.counter.enabled and main.place.spots.door.enabled, "Po wczytaniu przysługa się nie powtarza")
	await _use("door")
	await _arrive("allotment")
	_check(main.state.stage == &"plots" and main.state.outfit == &"tracksuit", "Droga na działki")
	await _talk(0)
	await _walk_to(Vector3(0, 0, 6))
	await _win(func(): return main.chapter._wave == 2 and squad.members.size() == 5)
	await _walk_to(Vector3(0, 0, -2))
	await _win(func(): return main.state.stage == &"king")
	await _reload()
	_check(main.state.stage == &"king" and main.place_name == "allotment", "Zapis przed królem")
	await _wait(60, func(): return main.boss != null)
	await _walk_to(Vector3(0, 0, -17))
	await _talk(0)
	_check(squad.alerted and main.hud.boss == main.chapter.king, "Walka z królem")
	await _win(func(): return main.chapter.king.health <= 0.0)
	await _talk(0)
	await _use("valve")
	_check(main.state.stage == &"jars" and main.state.respect == 80 + 35, "Woda wróciła: respekt %d" % main.state.respect)
	_check(main.state.money == money + 60, "Składka sąsiadów: %d zł" % (main.state.money - money))
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Podsumowanie działek")


func _for_cash() -> void:
	await _favour(1)
	_check(main.state.money == 40 + main.state.takings() + 20 and main.state.respect == 70, "Za gotówkę: %d zł, respekt %d" % [main.state.money, main.state.respect])


func _throne(also := {}) -> Node3D:
	await _start(&"king", also)
	await _wait(120, func(): return main.boss != null)
	await _walk_to(Vector3(0, 0, -16.6))
	await _talk(0)
	return main.chapter.king


## Stands in one line with the king, steps aside and lets him run into his own water.
func _slip() -> void:
	var king := await _throne()
	combat.health = 100.0
	king._until_call = 0.0
	_check(await _wait(600, func(): combat.health = 100.0; return king.calling), "Król woła wodę")
	_check(await _wait(120, func(): return main.place.sprinklers.any(func(s): return s.state == Sprinkler.State.TURNING)), "Zraszacze się obracają")
	var busy: Array = main.place.sprinklers.filter(func(s): return s.state == Sprinkler.State.TURNING)
	_check(busy.size() == 2, "Na początku dwa zraszacze, jest %d" % busy.size())
	var warned := 0
	while busy[0].state == Sprinkler.State.TURNING:
		warned += 1
		await _ticks(1)
	_check(warned > 60, "Ostrzeżenie trwa %.2f s" % (warned / 60.0))
	king.global_position = busy[0].global_position - busy[0]._head.global_basis.z * 3.0
	await _ticks(3)
	_check(king.state == king.State.DAZED, "Król się ślizga, stan %d" % king.state)
	var before: float = king.health
	king.take_hit({"damage": 10.0, "push": 1.0, "from": player.global_position})
	_check(absf(before - king.health - 17.0) < 0.1, "Na mokrym boli bardziej: %.1f" % (before - king.health))
	_check(await _wait(240, func(): combat.health = 100.0; return king.state != king.State.DAZED), "Król wstaje")
	before = king.health
	king.state = king.State.APPROACH
	king.take_hit({"damage": 10.0, "push": 1.0, "from": player.global_position})
	_check(absf(before - king.health - 4.5) < 0.1, "Na suchym brzuch chroni: %.1f" % (before - king.health))


func _in_the_jet(guard: bool) -> float:
	squad.clear()
	main.boss = null
	main.hud.boss = null
	combat.health = 100.0
	combat.stamina = 100.0
	var sprinkler: Node3D = main.place.sprinklers[1]
	player.place(Vector3(1.0, 0, -17.0), 0.0, Vector2(-PI / 2, -0.2))
	player.gienia.rotation.y = -PI / 2
	await _ticks(5)
	if guard:
		_guard(true)
		await _ticks(5)
		_check(combat.state == combat.State.BLOCK, "Garda podniesiona")
	sprinkler.aim(player.global_position)
	await _wait(400, func(): return sprinkler.state == Sprinkler.State.RESTING)
	if guard:
		_guard(false)
	return combat.health


func _guard(pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = pressed
	Input.parse_input_event(event)


func _umbrella() -> void:
	await _throne()
	var dry: float = await _in_the_jet(false)
	_check(dry < 96.0, "Strumień boli: zdrowie %.0f" % dry)
	await _throne()
	var bag: float = await _in_the_jet(true)
	_check(bag < 96.0, "Torebka nie chroni przed wodą: zdrowie %.0f" % bag)
	await _throne({"owned": ["bag", "cane", "umbrella"], "weapon": &"umbrella", "spare": &"bag"})
	_check(combat.weapon == &"umbrella", "Parasolka w ręce")
	var held: float = await _in_the_jet(true)
	_check(held == 100.0, "Parasolka chroni przed wodą: zdrowie %.0f" % held)


func _shout() -> void:
	var king := await _throne()
	king._until_call = 0.0
	_check(await _wait(600, func(): combat.health = 100.0; return king.calling), "Król woła wodę")
	king.take_hit({"damage": 6.0, "push": 1.0, "from": player.global_position})
	king.take_hit({"damage": 6.0, "push": 1.0, "from": player.global_position, "finisher": true})
	_check(king.calling, "Lekki cios nie przerywa, nawet ostatni w serii")
	king.take_hit({"damage": 6.0, "push": 1.0, "from": player.global_position, "heavy": true})
	_check(not king.calling, "Mocny cios przerywa wołanie")
	await _ticks(90)
	_check(main.place.sprinklers.all(func(s): return s.state == Sprinkler.State.IDLE), "Po przerwaniu nie ma wody")


## E at a sprinkler sends the water at the king.
func _kick() -> void:
	var king := await _throne()
	var sprinkler: Node3D = main.place.sprinklers[1]
	king._until_call = 99.0
	king.set_physics_process(false)
	king.global_position = Vector3(0.5, 0, -18.0)
	await _walk_to(sprinkler.global_position, 1.0)
	_check(main.nearby == sprinkler.spot and main.hud.prompt != "", "Podpowiedź przy zraszaczu w walce")
	await _tap(KEY_E)
	_check(sprinkler.state == Sprinkler.State.TURNING, "Kopnięty zraszacz się obraca")
	king.set_physics_process(true)
	_check(await _wait(120, func(): return king.state == king.State.DAZED), "Woda trafia króla")


## The neighbours throw a jar when she is in trouble, as often as her rank says.
func _broth() -> void:
	for row in [[0, 0], [60, 1], [180, 2]]:
		await _throne({"respect": row[0]})
		squad.members[0].set_physics_process(false)
		var caught := 0
		for i in 4:
			combat.health = 20.0
			await _ticks(30)
			if combat.health > 50.0:
				caught += 1
		_check(caught == row[1], "Respekt %d: słoików %d, ma być %d" % [row[0], caught, row[1]])


## A purchase in the shop, then a change of weapon in the field.
func _shopping() -> void:
	await _start(&"errand", {"honours": ["favour_errand"], "money": 80, "falls_before": 1})
	await _use("walker")
	_check(main.menu.page == &"arsenal" and paused, "Chodzik otwarty")
	await _press("Kup: %s   · %d zł" % [State.Weapons.DATA[&"beater"].name, State.Weapons.DATA[&"beater"].price])
	_check("beater" in main.state.owned and main.state.money == 80 - State.Weapons.DATA[&"beater"].price, "Trzepaczka kupiona, w kasie %d zł" % main.state.money)
	await _press(State.Weapons.DATA[&"beater"].name)
	_check(main.state.weapon == &"beater" and not paused, "Trzepaczka w ręce: %s" % main.state.weapon)
	await _use("door")
	await _arrive("allotment")
	_check(combat.weapon == &"beater", "Trzepaczka na działkach")
	await _talk(0)
	squad.watching = false
	await _walk_to(Vector3(0, 0, 8.5))
	await _tap(KEY_G)
	_check(main.chapter.walker.rolling, "Chodzik jedzie na wezwanie")
	_check(await _wait(400, func(): return not main.chapter.walker.rolling), "Chodzik dojechał")
	await _ticks(10)
	_check(main.nearby == main.chapter.walker.spot, "Chodzik obok Gieni")
	await _tap(KEY_E)
	await _ticks(3)
	_check(main.menu.page == &"arsenal", "Arsenał w polu")
	_check(main.menu.button("Kup: %s   · %d zł" % [State.Weapons.DATA[&"pin"].name, State.Weapons.DATA[&"pin"].price]) == null, "W polu nie ma sklepu")
	await _press(State.Weapons.DATA[&"cane"].name)
	_check(combat.weapon == &"cane" and combat.spare == &"beater", "Ręce po zmianie: %s, %s" % [combat.weapon, combat.spare])
