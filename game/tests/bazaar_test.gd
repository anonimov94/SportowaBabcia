extends "res://tests/market_test.gd"
## All three approaches, a lost duel, a rematch, two keys and the original invoice.
## Pass "-- 73 sprzet", "walka" (tracks), "bez" (gate) or "luka" for one part.

const Duet := preload("res://enemies/duet.gd")


func _run() -> void:
	_sandbox()
	var args := OS.get_cmdline_user_args()
	var part := args[1] if args.size() > 1 else ""
	_check(part in ["", "sprzet", "walka", "bez", "luka"], "Nieznana część: " + part)
	await _open()
	if part in ["", "sprzet"]:
		await _rack()
		await _awning()
	if part in ["", "walka"]:
		await _duel(true)
	if part in ["", "bez"]:
		await _duel(false)
	if part in ["", "luka"]:
		await _closed_case({"order": &"discount"})
		await _saturday(1)
		await _past_patrol([KEY_C])
		await _on_the_square(&"back")
		await _rematch(false)
	_clean()
	quit(1 if failed else 0)


## Straight to the square, as after "Spróbuj jeszcze raz".
func _square(talk := true) -> void:
	var saved := State.new()
	saved.stage = &"bazaar"
	saved.order = &"full"
	saved.clue = true
	saved.outfit = &"tracksuit"
	saved.save()
	await _reload()
	await _arrive("bazaar")
	if talk:
		await _challenge()


func _challenge() -> void:
	_check(not main.squad.alerted and not main.squad.danka.awake, "Siostry czekają na rozmowę")
	await _walk_to(main.squad.danka.global_position, 1.6 if main.state.way == &"back" else 5.0)
	_check(main.mode == &"talk", "Rozmowa przed walką")
	await _talk(0)
	_check(main.squad.alerted and main.squad.danka.awake and main.squad.baska.awake, "Początek walki")


## The rack holds two rows of baskets. The prompt shows in the middle of a fight.
func _rack() -> void:
	await _square()
	for charge in 2:
		combat.enabled = false
		await _walk_to(main.place.spots["rack"].global_position, 1.0)
		await _ticks(2)
		_check(main.nearby == main.place.spots["rack"] and main.hud.prompt != "", "Podpowiedź przy stojaku w czasie walki")
		await _tap(KEY_E)
		_check(is_instance_valid(main.squad.barrier), "Koszyki lecą po raz %d" % (charge + 1))
		var at: Vector3 = player.global_position
		await _wait(60 * 9, func(): return not is_instance_valid(main.squad.barrier))
		_check(player.global_position.distance_to(at) < 0.3, "Koszyki nie przesuwają Gieni")
	_check(not main.place.spots["rack"].enabled, "Pusty stojak")
	combat.enabled = true
	_report("stojak: dwa rzędy koszyków, potem pusty")


## Behind the cloth nobody sees her for six seconds. Out of its shadow it does nothing.
func _awning() -> void:
	await _square()
	var awning: Node3D = main.place.awning
	combat.enabled = false
	# A knock on the way stops the cranking.
	await _walk_to(main.place.spots["crank"].global_position, 0.6)
	await _tap(KEY_E)
	await _ticks(30)
	_check(awning.state == awning.State.CRANKING, "Kręcenie korbą trwa")
	combat.hurt.emit(5.0, &"hit")
	await _ticks(2)
	_check(awning.state == awning.State.ROLLED, "Cios przerywa kręcenie")
	await _tap(KEY_E)
	await _ticks(10)
	_key(KEY_D, true)
	await _wait(90, func(): return awning.state != awning.State.CRANKING)
	_key(KEY_D, false)
	_check(awning.state == awning.State.ROLLED, "Odejście od korby przerywa kręcenie")

	# Danka is lured under the cloth, Baśka stays outside.
	await _walk_to(main.place.spots["crank"].global_position, 0.6)
	var start := frames
	await _tap(KEY_E)
	main.squad.danka.global_position = awning.global_position
	main.squad.baska.global_position = awning.global_position + Vector3(5.5, 0, 0)
	await _wait(120, func(): return awning.state == awning.State.DOWN)
	var cranked := (frames - start) / 60.0
	_check(absf(cranked - 1.2) < 0.15, "Kręcenie trwa %.2f s" % cranked)
	await _ticks(2)
	var danka: CharacterBody3D = main.squad.danka
	var baska: CharacterBody3D = main.squad.baska
	_check(danka.state == danka.State.STAGGER, "Płótno spada na Dankę")
	_check(baska.state != baska.State.STAGGER, "Poza cieniem markiza nie działa")
	var tangled := frames
	await _wait(200, func(): return danka.state != danka.State.STAGGER)
	_check(absf((frames - tangled) / 60.0 - 1.5) < 0.2, "Danka traci %.2f s" % ((frames - tangled) / 60.0))

	# Hidden: no new blows and no bell. Then she steps out and they see her again.
	danka.global_position = awning.global_position + Vector3(5.0, 0, 1.5)
	await _ticks(20)
	main.squad.call_bell()
	var attacks := 0
	while awning.state == awning.State.DOWN and (frames - tangled) < 60 * 5:
		attacks += int(danka.threat or baska.threat or baska.calling)
		await _ticks(1)
	_check(attacks == 0, "Zasłonięta Gienia jest niewidoczna: %d klatek ataku" % attacks)
	_check(awning.hides(player.global_position) and not awning.hides(player.global_position + Vector3(4, 0, 0)), "Cień kończy się na krawędzi")
	await _wait(200, func(): return awning.state != awning.State.DOWN)
	_check(await _wait(60 * 8, func(): return danka.threat or baska.threat or baska.calling), "Po zwinięciu markizy walka trwa dalej")
	combat.enabled = true
	_report("markiza: 1,2 s korby, 6 s zasłony, 1,5 s dla siostry pod płótnem")


func _duel(rack: bool) -> void:
	await _closed_case({"hits": 91, "counters": 19, "falls": 8})
	await _market(rack)
	_check(main.menu.summary[2] == "Celne ciosy: %d     Kontry: %d     Upadki: %d" % [main.state.hits - 91, main.state.counters - 19, main.state.falls - 8], "Ciosy, kontry i upadki tylko z soboty")


## The whole way from the summary to the cashier, with one defeat on purpose. Once along the
## tracks with the card, once through the gate.
func _market(rack: bool) -> void:
	await _saturday(0 if rack else 1)
	if rack:
		await _by_tracks(true)
	else:
		await _by_gate()
	await _rematch(rack)


func _rematch(rack: bool) -> void:
	var money: int = main.state.money
	var way: StringName = main.state.way
	var start := player.global_position
	var photo: bool = main.state.photo
	_check(not main.place.spots.cashier.enabled, "Kasa zamknięta przed pojedynkiem")
	await _challenge()
	_check(main.hud.rivals.size() == 2, "Dwa paski zdrowia")
	_check(not main.place.spots.cashier.enabled, "Kasa zamknięta w trakcie pojedynku")

	combat.health = 1.0
	_check(await _wait(3000, func(): return main.mode == &"fallen"), "Porażka z siostrami")
	await _wait(150, func(): return main.menu.visible)
	await _press("Spróbuj jeszcze raz")
	await _arrive("bazaar")
	_check(main.state.way == way and start.distance_to(player.global_position) < 0.3, "Powrót tą samą drogą: " + way)
	_check(main.state.stage == &"bazaar" and combat.health == 100.0 and main.squad.danka.health == main.squad.danka.max_health, "Ponowienie walki")
	await _challenge()
	if rack:
		await _walk_to(main.place.spots["rack"].global_position, 1.0)
		await _tap(KEY_E)
		_check(is_instance_valid(main.squad.barrier), "Koszyki w czasie walki")
	else:
		main.place.spots["rack"].enabled = false
		main.place.spots["crank"].enabled = false
	# The automatic player may lose. A person would press the same button.
	for attempt in 4:
		await _fight(60 * 110, func(): return main.state.stage == &"keys", 0.25)
		if main.state.stage == &"keys":
			break
		_check(await _wait(200, func(): return main.menu.visible), "Koniec walki")
		await _press("Spróbuj jeszcze raz")
		await _arrive("bazaar")
		await _challenge()
	_check(main.state.stage == &"keys", "Oba klucze")
	_check(await _wait(300, func(): return main.mode == &"talk"), "Rozmowa po walce")
	await _talk(0)
	_check(main.place_name == "bazaar" and not main.moving and main.mode == &"play", "Gienia sama idzie do budki")
	_check(main.state.money == money and main.place.spots.cashier.enabled, "Dwa klucze bez pieniędzy")
	var hits: int = main.state.hits
	_check(State.read().hits == hits, "Ostatni cios trafił do zapisu")
	await _use("cashier")
	_check(main.mode == &"talk" and main.state.money == money, "Wymiana przy okienku")
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(200, func(): return main.menu.page == &"over"), "Podsumowanie wieczoru")
	_check(main.state.stage == &"invoice" and main.state.money == money + 30, "Zwrot po wymianie")
	_check(main.state.photo == photo and _notes().count("ROD Jutrzenka, działka 17") == 1, "Jeden kwit, zdjęcie opcjonalne")
	await _reload()
	_check(main.state.stage == &"invoice" and main.state.money == money + 30, "Rozliczenie po restarcie")
	_check(main.state.hits == hits, "Celne ciosy po restarcie: %d, było %d" % [main.state.hits, hits])
	_report("droga %s, porażka, rewanż, budka i rozliczenie, %d s gry" % [way, frames / 60])
