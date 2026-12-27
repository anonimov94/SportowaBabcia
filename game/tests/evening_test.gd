extends "res://tests/mission_test.gd"
## S14: one order, three ways to settle it. Every variant starts from the same save with an
## empty till, survives a restart and changes what Gienia can do at night.

const ROUTE: Array[Vector3] = [Vector3(-5.9, 0, -5.0), Vector3(-5.7, 0, -12), Vector3(-5.7, 0, -18.5), Vector3(-4.6, 0, -23.2), Vector3(2, 0, -24.2), Vector3(8.4, 0, -24.5)]
const ALLEY: Array[Vector3] = [Vector3(10.6, 0, 8.8), Vector3(10.6, 0, -4), Vector3(10.9, 0, -19), Vector3(11.1, 0, -24.4), Vector3(9.4, 0, -24.5)]
const BUY := "Kup okucie laski · 10 zł"
const GIVE_BACK := "Oddaj okucie · 10 zł"


func _run() -> void:
	_sandbox()
	await _variants()
	_clean()
	quit(1 if failed else 0)


func _variants() -> void:
	await _open()
	await _follows_the_first_case()
	await _discount()
	_report("rabat: 20 zł, ciche trampki, patrol nie słyszy kroków, sprint słyszy")
	await _ferrule()
	_report("okucie: 20 zł po restarcie, krata otwarta, na trasie patrolu słychać kroki")
	await _plain()
	_report("pełna cena: 30 zł, bez ulepszenia, zostaje brama")


func _report(what: String) -> void:
	if not failed:
		print("OK: " + what)


## The summary of the first case leads to the next day. Money and stock carry over.
func _follows_the_first_case() -> void:
	var saved := State.new()
	saved.stage = &"done"
	saved.money = 103
	saved.rewarded = true
	saved.save()
	await _reload()
	_check(await _wait(200, func(): return main.menu.page == &"over"), "Podsumowanie pierwszej sprawy")
	await _press("Następny dzień")
	await _arrive("shop")
	_check(main.state.stage == &"order" and main.state.money == 103, "Drugi dzień, %s, %d zł" % [main.state.stage, main.state.money])


## Everyone starts here: no money, one order for 30 zł.
func _morning(answer: int) -> void:
	var saved := State.new()
	saved.stage = &"order"
	saved.money = 0
	saved.save()
	await _reload()
	var potatoes: int = main.state.potatoes
	await _use("counter")
	await _talk(answer)
	var cash: int = 20 if answer == 0 else 30
	_check(main.state.money == cash and main.state.potatoes == potatoes - 1, "Sprzedaż: %d zł, partie %d → %d" % [main.state.money, potatoes, main.state.potatoes])
	await _reload()
	_check(main.state.money == cash and main.state.potatoes == potatoes - 1 and main.state.stage == &"evening", "Sprzedaż po restarcie: %d zł" % main.state.money)
	_check(not main.place.spots.counter.enabled, "Zamówienie tylko raz")


func _notes() -> String:
	return "\n".join(main.menu.notes)


func _open_notebook() -> void:
	await _use("notebook")
	_check(main.menu.page == &"notebook" and paused, "Zeszyt otwarty")


func _close_notebook() -> void:
	await _tap(KEY_ESCAPE)
	await _ticks(3)
	_check(not main.menu.visible and main.mode == &"play" and not paused, "Zeszyt zamknięty")


## Down to the cellar, into the tracksuit, back up to lock the shop and out.
func _to_the_yard() -> void:
	await _use("cellar")
	await _arrive("basement")
	await _use("wardrobe")
	await _talk(0)
	await _use("exit")
	await _talk(0)
	_check(main.place_name == "basement", "Najpierw trzeba zamknąć sklep")
	await _use("trial")
	await _ticks(20)
	_check(main.place.trial_open == main.state.ferrule, "Próba okucia w piwnicy")
	await _use("stairs")
	await _arrive("shop")
	await _use("door")
	await _talk(0)
	_check(main.state.stage == &"dusk", "Sklep zamknięty")
	await _use("cellar")
	await _arrive("basement")
	await _use("exit")
	await _arrive("parking")
	_check(main.state.stage == &"patrol", "Drugi wieczór na podwórku")


## Behind the patrol's back, always at the same moment of his round.
func _sneak(keys: Array) -> void:
	await _use("passage")
	await _walk_to(Vector3(-5.9, 0, -1.2))
	var guard: Node3D = main.patrol.guard
	_check(await _wait(3600, func(): return main.patrol.leg == 1 and guard.global_position.z < -9.0 and guard.global_position.z > -9.6), "Patrol mija garaże")
	_check(not main.squad.alerted, "Przejście jest poza wzrokiem patrolu")
	for key: Key in keys:
		_key(key, true)
	for point in ROUTE:
		if not main.squad.alerted:
			await _walk_to(point, 0.4)
	for key: Key in keys:
		_key(key, false)


func _take_the_receipt() -> void:
	await _use("receipt")
	await _talk(0)
	await _arrive("shop")
	_check(main.state.stage == &"closed" and main.state.clue, "Kwit w zeszycie")
	_check(await _wait(300, func(): return main.menu.page == &"over"), "Podsumowanie wieczoru")
	await _press("Zajrzyj do zeszytu")
	_check("73" in _notes(), "Kwit wpięty do zeszytu: %s" % _notes())
	await _tap(KEY_ESCAPE)
	await _ticks(3)
	_check(main.menu.page == &"over", "Powrót z zeszytu do podsumowania")
	var money: int = main.state.money
	await _reload()
	_check(main.state.stage == &"closed" and main.state.money == money, "Zamknięta sprawa po restarcie")


func _discount() -> void:
	await _morning(0)
	_check(main.state.soles and not main.state.ferrule, "Podklejone trampki")
	await _open_notebook()
	_check("filc" in _notes().to_lower(), "Buty w zeszycie: %s" % _notes())
	_check(main.menu.button(BUY) == null, "Trampki u szewca, więc bez ślusarza")
	await _close_notebook()
	await _to_the_yard()
	await _sneak([KEY_SHIFT])
	_check(main.squad.alerted, "Sprint zdradza Gienię")
	await _reload()
	await _sneak([KEY_C])
	_check(not main.squad.alerted, "Spokojny krok za plecami patrolu")
	await _take_the_receipt()
	_check(not main.state.alarm, "Wieczór bez alarmu")


func _ferrule() -> void:
	await _morning(1)
	await _open_notebook()
	await _press(BUY)
	_check(main.state.money == 20 and main.state.ferrule, "Zakup okucia: %d zł" % main.state.money)
	_check(main.menu.button(BUY) == null, "Drugi raz nie da się kupić")
	await _press(GIVE_BACK)
	_check(main.state.money == 30 and not main.state.ferrule, "Zwrot okucia: %d zł" % main.state.money)
	await _press(BUY)
	await _close_notebook()
	await _reload()
	_check(main.state.money == 20 and main.state.ferrule, "Zakup po restarcie: %d zł" % main.state.money)
	await _to_the_yard()
	_check(main.state.money == 20, "Wieczorem nadal 20 zł")
	await _sneak([KEY_C])
	_check(main.squad.alerted, "Bez filcu patrol słyszy kroki na tej samej trasie")
	await _reload()
	await _use("grate")
	for point in ALLEY:
		await _walk_to(point, 0.4)
	_check(not main.squad.alerted, "Droga za kratą omija patrol")
	await _take_the_receipt()


func _plain() -> void:
	await _morning(1)
	await _open_notebook()
	_check("bez ulepszenia" in _notes().to_lower(), "Brak ulepszenia w zeszycie: %s" % _notes())
	await _close_notebook()
	await _to_the_yard()
	_check(main.state.money == 30, "30 zł w kasie")
	await _use("grate")
	await _talk(0)
	_check(main.place.spots.grate.enabled, "Bez okucia krata zostaje zamknięta")
	# The main gate is always there.
	await _walk_to(Vector3(6.6, 0, 1.6))
	await _walk_to(Vector3(6.6, 0, -4.0))
	await _win(func(): return main.squad.alerted and main.squad._standing() == 0)
	await _ticks(60)
	await _take_the_receipt()
	_check(main.state.alarm, "Wieczór z alarmem")
