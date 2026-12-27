extends "res://tests/evening_test.gd"
## S16: Saturday with Mr Czesław and three ways to the square of the market. Everything goes
## through keys and mouse, from the shop to the first words of the Promocja sisters.
## Pass "-- 73 alarm" (or czeslaw, brama, patrol, skrzynka, tory, pociag, porazka) for one part.

const PARTS := ["czeslaw", "alarm", "brama", "patrol", "skrzynka", "tory", "pociag", "porazka"]
## Up the western lane, along the stalls and into the gap.
const LANE: Array[Vector3] = [Vector3(-9.4, 0, 10.6), Vector3(-9.0, 0, 3.4), Vector3(-7.35, 0, 1.6), Vector3(-7.35, 0, 0.2)]
## Behind the stalls to the grate, then along the tracks. Two heaps of pallets stand in the way.
const TRACKS: Array[Vector3] = [Vector3(13.1, 0, 9.6), Vector3(13.1, 0, 6.2), Vector3(13.1, 0, 1.4), Vector3(13.1, 0, -4.4), Vector3(11.4, 0, -5.0)]


func _run() -> void:
	_sandbox()
	var args := OS.get_cmdline_user_args()
	var chosen := args[1] if args.size() > 1 else ""
	_check(chosen == "" or chosen in PARTS, "Nieznana część: " + chosen)
	await _open()
	for part: String in PARTS:
		if chosen in ["", part] and not failed:
			await call("_part_" + part)
	_clean()
	quit(1 if failed else 0)


# --- Shared with the tests of the square and the album --------------------------

func _closed_case(more := {}) -> void:
	var saved := State.new()
	saved.stage = &"closed"
	saved.order = &"full"
	saved.clue = true
	saved.rewarded = true
	saved.money = 133
	for field: String in more:
		saved.set(field, more[field])
	saved.save()
	await _reload()
	_check(await _wait(200, func(): return main.menu.page == &"over"), "Podsumowanie drugiej sprawy")


## Somebody who presses the button while the summary still fades in. The shop of the evening
## must not wake up for a moment before the shop of the morning replaces it.
func _quick_hand() -> void:
	for label in ["Wróć do menu", "Następny dzień"]:
		await _closed_case()
		main.queue_free()
		await _ticks(3)
		await _open()
		await _press("Kontynuuj")
		_check(await _wait(200, func(): return main.menu.page == &"over"), "Podsumowanie po wczytaniu")
		await _press(label)
		_check(main.moving == (label == "Następny dzień"), "%s: przejście w toku: %s" % [label, main.moving])
		var old: Node3D = main.player
		for i in 60:
			_check(main.player == null or main.player != old or not main.player.control, "%s: stary sklep oddaje sterowanie" % label)
			_check(label != "Wróć do menu" or main.hud.fade == 0.0, "Menu główne ciemnieje po szybkim wyjściu")
			if failed:
				return
			await _ticks(1)


## From the summary of the second case through the shop to the market. 0 is the honest answer.
func _saturday(answer: int) -> void:
	await _press("Następny dzień")
	await _arrive("shop")
	_check(main.state.stage == &"saturday" and main.state.outfit == &"apron", "Sobota rano: %s" % main.state.stage)
	var money: int = main.state.money
	await _use("counter")
	await _talk(answer)
	await _wait(240, func(): return main.mode == &"play")
	_check(main.state.money == money + (28 if answer == 0 else 35), "Zamówienie Czesława: %d → %d zł" % [money, main.state.money])
	await _use("door")
	await _talk(0)
	await _arrive("market")
	_check(main.state.stage == &"market" and main.state.outfit == &"tracksuit", "Wieczór na bazarze")
	await _look_around()


## Straight to the market, as after "Spróbuj jeszcze raz".
func _evening(more := {}) -> void:
	var saved := State.new()
	saved.stage = &"market"
	saved.order = &"full"
	saved.clue = true
	saved.outfit = &"tracksuit"
	saved.money = 0
	for field: String in more:
		saved.set(field, more[field])
	saved.save()
	await _reload()
	await _arrive("market")
	await _look_around()


## Gienia says what she sees, unless she has already fallen here.
func _look_around() -> void:
	await _wait(60, func(): return main.mode == &"talk")
	if main.mode == &"talk":
		await _talk(0)


func _by_gate() -> void:
	await _walk_to(Vector3(1.6, 0, 12.6))
	await _walk_to(Vector3(2.4, 0, 6.0))
	await _win(func(): return main.squad.alerted and main.squad._standing() == 0)
	await _ticks(30)
	_check(main.place.gate_open, "Brama otwarta po walce")
	await _walk_to(Vector3(2.85, 0, -0.4), 0.6)
	await _on_the_square(&"gate")


## Waits until the guard has turned his back and walks along the stalls.
func _guard_leaves(x: float) -> void:
	var guard: Node3D = main.patrol.guard
	await _walk_to(LANE[0])
	_check(await _wait(3600, func(): return main.patrol.leg == 1 and guard.global_position.x > x and guard.global_position.x < x + 0.6), "Patrol rusza wzdłuż straganów")
	_check(not main.squad.alerted, "Czekanie za straganem jest bezpieczne")


func _past_patrol(keys: Array, x := -9.6) -> void:
	await _guard_leaves(x)
	for key: Key in keys:
		_key(key, true)
	for point in LANE.slice(1):
		if not main.squad.alerted and main.place_name == "market" and not main.moving:
			await _walk_to(point, 0.4)
	for key: Key in keys:
		_key(key, false)


func _by_tracks(take_photo := false) -> void:
	await _walk_to(Vector3(1.6, 0, 13.0))
	if take_photo:
		await _use("photo")
		await _talk(0)
		_check(main.state.photo, "Zdjęcie trafia do zeszytu")
	await _walk_to(Vector3(10.9, 0, 12.4))
	await _use("grate")
	_check(main.place.grate_open, "Krata przy torach otwarta")
	await _along_the_tracks()
	await _on_the_square(&"tracks")


## Waits at every heap of pallets until a train has just passed.
func _along_the_tracks() -> void:
	var train: Node3D = main.place.train
	for point in TRACKS:
		if main.moving or main.place_name != "market":
			return
		await _wait(60 * 30, func(): return train.until() > 6.0)
		await _walk_to(point, 0.5)


func _on_the_square(way: StringName) -> void:
	await _arrive("bazaar")
	_check(main.state.stage == &"bazaar" and main.state.way == way, "Na placu: %s, droga %s, miało być %s" % [main.state.stage, main.state.way, way])
	_check(not main.squad.alerted and not main.squad.danka.awake, "Siostry czekają")


# --- The parts --------------------------------------------------------------------

func _part_czeslaw() -> void:
	await _quick_hand()
	for answer in 2:
		var cash: int = [28, 35][answer]
		await _closed_case({"money": 0})
		await _press("Następny dzień")
		await _arrive("shop")
		_check(main.state.stage == &"saturday", "Sobota po podsumowaniu")
		_check(not main.place.spots.door.enabled, "Najpierw klient")
		var parsley: int = main.state.parsley
		await _use("counter")
		await _talk(answer)
		_check(main.state.money == cash and main.state.parsley == parsley - 1, "Rosół Czesława: %d zł" % main.state.money)
		await _reload()
		_check(main.state.money == cash and main.state.stage == &"saturday" and not main.place.spots.counter.enabled, "Zamówienie tylko raz: %d zł" % main.state.money)
		_check(main.state.card == (answer == 0) and main.state.crate == (answer == 1), "Karta albo skrzynka")
		await _open_notebook()
		_check(("kart" in _notes()) == (answer == 0) and ("skrzynk" in _notes()) == (answer == 1), "Czesław w zeszycie: %s" % _notes())
		await _close_notebook()
		await _use("door")
		await _talk(0)
		await _arrive("market")
		await _look_around()
		await _reload()
		await _arrive("market")
		_check(main.state.money == cash and main.state.stage == &"market", "Bazar po restarcie, %d zł" % main.state.money)
	# A save from before this evening stood on the square already.
	var saved := State.new()
	saved.stage = &"bazaar"
	saved.order = &"full"
	saved.outfit = &"tracksuit"
	saved.save()
	await _reload()
	await _arrive("bazaar")
	_check(main.squad.danka.global_position.distance_to(player.global_position) > 7.0, "Starszy zapis wczytuje się przed bramą")
	_report("Czesław: 28 zł i karta albo 35 zł i skrzynka, raz na zapis")


## The patrol notices her. The gap and the side door shut, the gate still leads to the square.
func _part_alarm() -> void:
	await _evening({"money": 35, "stew": &"crate"})
	_check(not _shut(main.place.GAP_AT) and not _shut(main.place.DOOR_AT) and _shut(main.place.GATE_AT), "Przed alarmem luka jest otwarta, a brama zamknięta")
	await _past_patrol([KEY_SHIFT])
	_check(main.squad.alerted and main.state.alarm, "Patrol wykrył Gienię")
	await _ticks(40)
	_check(main.place.locked and _shut(main.place.GAP_AT) and _shut(main.place.DOOR_AT), "Po alarmie luka i furtka są zamknięte")
	_check(not main.place.spots.grate.enabled, "Po alarmie krata zostaje zamknięta")
	_check(not main.place.gate_open, "Brama czeka na wynik walki")
	await _win(func(): return main.squad._standing() == 0)
	await _ticks(30)
	_check(main.place.gate_open and not _shut(main.place.GATE_AT), "Ochrona miała klucz")
	await _walk_to(Vector3(2.85, 0, -0.4), 0.6)
	await _on_the_square(&"gate")
	_check(main.state.money == 35 and main.state.stew == &"crate", "Sprzedaż bez powtórki: %d zł" % main.state.money)
	await _facing_the_gate()
	# The alarm finds her by the door at the far end of the tracks. The guards come the way
	# she came, and the train doesn't ask who is standing there.
	await _evening({"ferrule": true})
	await _walk_to(Vector3(1.6, 0, 13.0))
	await _walk_to(Vector3(10.9, 0, 12.4))
	await _use("grate")
	for point in TRACKS.slice(0, 4):
		await _wait(60 * 30, func(): return main.place.train.until() > 6.0)
		await _walk_to(point, 0.5)
	main.squad.alert()
	await _ticks(20)
	var reached := func(): return main.squad.members.any(func(foe): return foe.health > 0.0 and foe.global_position.x > 12.4)
	_check(await _wait(60 * 25, reached), "Ochrona dochodzi przez otwartą kratę")
	await _win(func(): return main.squad._standing() == 0)
	await _ticks(30)
	await _walk_to(Vector3(2.85, 0, -0.4), 0.6)
	await _on_the_square(&"gate")
	_report("alarm: patrol, zamknięta luka, walka i dalej przez bramę")


## Does something stand in this opening?
func _shut(at: Vector3) -> bool:
	var across := Vector3.RIGHT if at.x > 12.0 else Vector3.BACK
	var ray := PhysicsRayQueryParameters3D.create(at + across * 0.5 + Vector3.UP, at - across * 0.5 + Vector3.UP, 1)
	return not player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## No money, no felt, no steel tip, nothing from Mr Czesław.
func _part_brama() -> void:
	await _evening()
	await _by_gate()
	_check(main.state.money == 0 and main.state.alarm, "Pusta kasa, głośne wejście")
	await _facing_the_gate()
	_report("brama: pusta kasa, bez ulepszeń, siostry już czekają")


func _facing_the_gate() -> void:
	for sister in [main.squad.danka, main.squad.baska]:
		_check(-sister.figure.global_basis.z.dot(Vector3.BACK) > 0.7, "Siostry patrzą na bramę")
	await _walk_to(main.squad.danka.global_position, 5.0)
	_check(main.mode == &"talk", "Rozmowa przed walką")
	await _talk(0)
	await _ticks(3)
	_check(main.squad.alerted and main.squad.danka.state != main.squad.danka.State.STAGGER, "Siostry od razu gotowe")


## The same run at the same distance, once with a stall between them and once without.
func _walls_muffle() -> void:
	await _evening()
	var patrol: Node3D = main.patrol
	patrol.set_physics_process(false)
	patrol.guard.beat = Callable()
	for clear in [false, true]:
		player.place(Vector3(-6.4, 0, 7.0), -PI / 2, Vector2(-PI / 2, -0.16))
		await _ticks(2)
		_key(KEY_W, true)
		await _ticks(40)
		var here := player.global_position
		patrol.guard.global_position = here + (Vector3(4.6, 0, 0) if clear else Vector3(0, 0, -4.6))
		await _ticks(1)
		_check(patrol.hears(patrol.guard) == clear, "Bieg %s" % ("słychać na otwartej alejce" if clear else "cichnie za straganem"))
		_key(KEY_W, false)
		await _ticks(20)


func _part_patrol() -> void:
	await _walls_muffle()
	# The same steps at the same moment of his round. Only the felt differs.
	await _evening()
	await _past_patrol([KEY_C])
	_check(main.squad.alerted, "Bez filcu patrol słyszy spokojny krok")
	await _evening({"order": &"discount"})
	await _past_patrol([KEY_C])
	_check(not main.state.alarm, "Z filcem cisza za plecami patrolu")
	await _on_the_square(&"back")
	for sister in [main.squad.danka, main.squad.baska]:
		_check(-sister.figure.global_basis.z.dot(Vector3.FORWARD) > 0.7, "Siostry stoją plecami")
	await _walk_to(main.squad.danka.global_position, 4.4)
	_check(main.mode == &"play" and not main.squad.alerted, "Za plecami można podejść bliżej niż przez bramę")
	await _walk_to(main.squad.danka.global_position, 1.6)
	_check(main.mode == &"talk", "Rozmowa z zaskoczenia")
	await _talk(0)
	await _ticks(3)
	for sister in [main.squad.danka, main.squad.baska]:
		_check(sister.awake and sister.state == sister.State.STAGGER, "Zaskoczona siostra traci chwilę")
	await _walk_to(main.squad.danka.global_position, 1.4)
	await _click()
	_check(await _wait(60, func(): return main.squad.danka.health < main.squad.danka.max_health), "Pierwszy cios należy do Gieni")
	_check(not main.squad.danka.threat and not main.squad.baska.threat, "Siostry jeszcze nie oddają")
	# A blow before a word starts the same fight.
	await _reload()
	await _arrive("bazaar")
	main.squad.danka.take_hit({"damage": 5.0, "push": 1.0, "from": player.global_position})
	await _ticks(5)
	_check(main.mode == &"play" and main.squad.alerted and main.place.spots.rack.enabled and "klucze" in main.hud.objective, "Cios bez rozmowy zaczyna walkę: %s" % main.hud.objective)
	# With good timing nobody needs felt at all.
	await _evening()
	await _past_patrol([KEY_C], -3.4)
	_check(not main.state.alarm, "Bez filcu trzeba dłużej poczekać")
	await _on_the_square(&"back")
	_report("patrol: filc wycisza krok, siostry stoją plecami i tracą chwilę")


func _part_skrzynka() -> void:
	var spot := Vector3(-9.6, 0, 3.6)
	for covered in [false, true]:
		await _evening({"stew": &"crate", "money": 35})
		var guard: Node3D = main.patrol.guard
		await _guard_leaves(-3.4)
		_key(KEY_C, true)
		await _walk_to(spot)
		if not covered:
			_key(KEY_C, false)
		await _ticks(30)
		_check(main.chapter.crate.hiding == covered, "Skrzynka %s" % ("nakryła Gienię" if covered else "czeka"))
		# He comes back along the other lane, stops, and shines right at her.
		var lit := func(): return main.patrol._offset(guard).length() < 5.0 and (-guard.figure.global_basis.z).angle_to(main.patrol._offset(guard)) < 0.5 and not main.patrol._wall_between(guard)
		_check(await _wait(3600, func(): return main.squad.alerted or lit.call()), "Latarka na Gieni")
		if covered:
			await _ticks(90)
			_check(not main.squad.alerted, "Patrol widzi tylko skrzynkę")
			_check(await _wait(3600, func(): return main.squad.alerted or (main.patrol.leg == 1 and guard.global_position.x > -3.2)), "Patrol poszedł dalej")
			for point in LANE.slice(2):
				if main.place_name == "market" and not main.moving:
					await _walk_to(point, 0.4)
			_key(KEY_C, false)
			_check(not main.state.alarm, "Droga ze skrzynką bez alarmu")
			await _on_the_square(&"back")
		else:
			_check(await _wait(240, func(): return main.squad.alerted), "Bez skrzynki patrol widzi Gienię")
	# A crate that walks is not a crate.
	await _evening({"stew": &"crate"})
	_key(KEY_C, true)
	await _ticks(30)
	_check(main.chapter.crate.hiding, "Stoi i trzyma C")
	_key(KEY_W, true)
	await _ticks(10)
	_check(not main.chapter.crate.hiding, "W ruchu skrzynka nie działa")
	_key(KEY_W, false)
	_key(KEY_C, false)
	# Nobody else has one.
	await _evening({"stew": &"honest"})
	_key(KEY_C, true)
	await _ticks(30)
	_check(main.chapter.crate == null, "Skrzynka tylko od Czesława")
	_key(KEY_C, false)
	_report("skrzynka: stojącej Gieni latarka nie widzi, idącą tak")


func _part_tory() -> void:
	await _evening()
	await _walk_to(Vector3(1.6, 0, 13.0))
	await _walk_to(Vector3(10.9, 0, 12.4))
	await _use("grate")
	await _talk(0)
	_check(not main.place.grate_open and main.place.spots.grate.enabled, "Bez karty i okucia krata zostaje zamknięta")
	for tool in [{"stew": &"honest", "money": 28}, {"ferrule": true}]:
		await _evening(tool)
		await _by_tracks()
		_check(not main.state.alarm and combat.health == 100.0, "Tory bez alarmu i bez szwanku")
	_check(player.global_position.distance_to(main.place.spots.rack.global_position) < 5.0, "Od torów wychodzi się przy koszykach")
	await _walk_to(main.place.spots.rack.global_position, 1.0)
	_check(main.mode == &"talk", "Siostry zauważają ją przy stojaku")
	await _talk(0)
	await _ticks(2)
	_check(main.nearby == main.place.spots.rack, "Koszyki pod ręką od pierwszej chwili")
	_report("tory: karta albo okucie, wyjście przy koszykach")


func _part_pociag() -> void:
	await _evening({"stew": &"honest"})
	var train: Node3D = main.place.train
	await _walk_to(Vector3(1.6, 0, 13.0))
	await _walk_to(Vector3(10.9, 0, 12.4))
	await _use("grate")
	await _wait(60 * 30, func(): return train.until() > 9.0)
	await _walk_to(Vector3(13.1, 0, 9.6), 0.5)
	await _walk_to(Vector3(13.1, 0, 7.0), 0.5)
	# Beside the tracks it only makes noise.
	_check(await _wait(60 * 30, func(): return train.warning), "Ostrzeżenie przed pociągiem")
	var warned := frames
	_check(await _wait(60 * 10, func(): return train.passing(player.global_position.z)), "Pociąg jedzie")
	_check((frames - warned) / 60.0 > 2.0, "Ostrzeżenie %.1f s przed pociągiem" % ((frames - warned) / 60.0))
	_check(await _wait(600, func(): return not train.loud), "Pociąg odjechał")
	_check(combat.health == 100.0, "Obok torów jest bezpiecznie")
	# On the tracks it sweeps her aside, once, and not to death.
	var blows := [0]
	train.swept.connect(func(_who): blows[0] += 1)
	await _walk_to(Vector3(15.3, 0, 7.0), 0.4)
	_check(await _wait(60 * 30, func(): return combat.health < 100.0), "Pociąg potrąca")
	await _wait(600, func(): return not train.loud)
	_check(blows[0] == 1, "Uderzeń pociągu: %d" % blows[0])
	_check(combat.health >= 60.0 and combat.health <= 80.0, "Zdrowie po pociągu: %.0f" % combat.health)
	_check(player.global_position.x < 14.2, "Odrzucona z torów: %.1f" % player.global_position.x)
	# It drowns the steps the patrol would have heard.
	await _evening()
	train = main.place.train
	await _guard_leaves(-9.6)
	train.clock = train.EVERY - train.WARNING
	_key(KEY_C, true)
	for point in LANE.slice(1):
		if not main.moving and main.place_name == "market":
			train.clock = minf(train.clock, train.EVERY + 1.0)
			await _walk_to(point, 0.4)
	_key(KEY_C, false)
	_check(not main.state.alarm, "Pociąg zagłusza kroki")
	await _on_the_square(&"back")
	_report("pociąg: ostrzega, potrąca raz i zagłusza kroki")


## Whoever falls comes back to the same evening and by the same way.
func _part_porazka() -> void:
	await _evening({"money": 28, "stew": &"honest"})
	await _walk_to(Vector3(1.6, 0, 12.6))
	await _walk_to(Vector3(2.4, 0, 6.0))
	combat.health = 1.0
	_check(await _wait(3000, func(): return main.mode == &"fallen"), "Porażka przy bramie")
	await _wait(150, func(): return main.menu.visible)
	await _press("Spróbuj jeszcze raz")
	await _arrive("market")
	_check(main.mode == &"play" and main.state.money == 28 and main.state.card and not main.state.alarm and combat.health == 100.0, "Wieczór od nowa, sprzedaż zostaje")
	await _by_tracks()
	await _walk_to(main.place.spots.rack.global_position, 1.0)
	await _talk(0)
	combat.health = 1.0
	_check(await _wait(3000, func(): return main.mode == &"fallen"), "Porażka z siostrami")
	await _wait(150, func(): return main.menu.visible)
	await _press("Spróbuj jeszcze raz")
	await _arrive("bazaar")
	_check(main.state.way == &"tracks" and player.global_position.x > 9.0, "Powrót na plac tą samą drogą")
	_report("porażka: bazar od nowa bez drugiej sprzedaży, plac od tej samej strony")
