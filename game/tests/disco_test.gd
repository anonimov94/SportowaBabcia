extends "res://tests/mission_test.gd"
## The disco of block B: strips that warn before they boom, loudspeakers, blows on the beat
## and DJ Sebix with his slider. The whole evening is played with keys.

const Beat := preload("res://world/beat.gd")


func _run() -> void:
	_sandbox()
	await _open()
	var parts := {"calosc": _whole, "pasy": _strips, "parasolka": _umbrella, "rytm": _rhythm, "suwak": _slider, "kolumny": _speakers}
	var wanted := OS.get_cmdline_user_args().slice(1)
	for part in parts:
		if wanted.is_empty() or part in wanted:
			await parts[part].call()
	_clean()
	if not failed:
		print("OK: dyskoteka na podwórku ", " ".join(wanted))
	quit(1 if failed else 0)


func _start(stage: StringName, also := {}) -> void:
	var saved := State.new()
	saved.stage = stage
	saved.outfit = &"tracksuit" if stage in [&"yard", &"sebix"] else &"apron"
	saved.money = 50
	saved.respect = 125
	saved.falls = 1
	for field in also:
		saved.set(field, also[field])
	saved.save()
	await _reload()


func _whole() -> void:
	await _start(&"paper")
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Podsumowanie kolejki")
	await _press("Następny dzień")
	await _arrive("shop")
	_check(main.state.stage == &"noise", "Czwarty dzień: %s" % main.state.stage)
	await _use("counter")
	await _talk(1)
	var money: int = main.state.money
	await _use("door")
	await _arrive("courtyard")
	await _talk(0)
	await _walk_to(Vector3(0, 0, 4.0))
	await _win(func(): return main.chapter._wave == 3)
	for speaker: Node3D in main.place.speakers:
		await _break_down(speaker)
	_check(main.state.stage == &"sebix", "Kolumny i ochrona z głowy: %s, kolumn %d" % [main.state.stage, main.chapter._left])
	await _reload()
	_check(main.place_name == "courtyard" and main.state.stage == &"sebix", "Zapis przed Sebixem")
	await _wait(60, func(): return main.boss != null)
	await _walk_to(Vector3(0, 0, -1.6))
	await _talk(0)
	_check(squad.alerted and main.hud.boss == main.chapter.sebix, "Walka z Sebixem")
	await _win(func(): return main.chapter.sebix.health <= 0.0)
	_check(not main.place.clock.running, "Muzyka milknie")
	await _talk(0)
	_check(await _wait(200, func(): return main.state.stage == &"quiet"), "Cisza nocna")
	_check(main.state.money == money + 80 and main.state.respect == 125 + 40, "Nagroda: %d zł, respekt %d" % [main.state.money - money, main.state.respect])
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Ostatnie podsumowanie")
	_check(not main.menu.next_day, "Na razie to koniec albumu")


## Walks to the front of a column and hits it until it falls.
func _break_down(speaker: Node3D) -> void:
	var front := speaker.global_position + speaker.global_basis.z * 1.15
	for i in 20:
		if speaker.health <= 0.0:
			return
		combat.health = 100.0
		if player.global_position.distance_to(front) > 0.6:
			await _walk_to(front, 0.4)
		var way := speaker.global_position - player.global_position
		player.camera.yaw = atan2(-way.x, -way.z)
		_key(KEY_W, true)
		await _ticks(4)
		_key(KEY_W, false)
		for j in 6:
			await _click()
			await _ticks(16)
	_check(speaker.health <= 0.0, "Kolumna pada, zostało %.0f" % speaker.health)


func _alone() -> void:
	await _start(&"yard")
	squad.watching = false
	for foe in squad.members:
		foe.set_physics_process(false)
		foe.global_position = Vector3(0, 0, 10.5)
	_check(await _wait(120, func(): return main.chapter._wave == 1), "Podwórko gotowe")


## Stands still, sees the warning, feels the boom. Then does the same on a quiet strip.
func _strips() -> void:
	await _alone()
	var floor_: Node3D = main.place.dancefloor
	player.place(Vector3(3.0, 0, 1.0), 0.0, Vector2.ZERO)
	combat.health = 100.0
	_check(await _wait(400, func(): return floor_.warned(3)), "Pas pod Gienią ostrzega")
	_check(range(5).filter(floor_.warned).size() == 3, "Trzy kolumny, trzy pasy: %d" % range(5).filter(floor_.warned).size())
	var warned := 0
	while floor_.warned(3):
		warned += 1
		_check(combat.health == 100.0, "W czasie ostrzeżenia nic nie boli")
		await _ticks(1)
	_check(warned > 60 and warned < 80, "Ostrzeżenie: %.2f s" % (warned / 60.0))
	await _ticks(2)
	_check(combat.health < 95.0, "Bas boli: %.0f" % combat.health)
	_check(await _wait(400, func(): return floor_.warned(floor_.strip_at(player.global_position))), "Następne ostrzeżenie")
	var quiet: int = range(5).filter(func(i): return not floor_.warned(i))[0]
	combat.health = 100.0
	player.place(Vector3(floor_.middle(quiet), 0, 1.0), 0.0, Vector2.ZERO)
	await _ticks(90)
	_check(combat.health == 100.0, "Na ciemnym pasie spokój: %.0f" % combat.health)


func _umbrella() -> void:
	for row in [[&"bag", false], [&"umbrella", true]]:
		await _start(&"yard", {"owned": ["bag", "cane", "umbrella"], "weapon": row[0], "spare": &"cane"})
		squad.watching = false
		for foe in squad.members:
			foe.set_physics_process(false)
			foe.global_position = Vector3(0, 0, 10.5)
		player.place(Vector3(0, 0, 1.0), 0.0, Vector2.ZERO)
		combat.health = 100.0
		_press_guard(true)
		var floor_: Node3D = main.place.dancefloor
		_check(await _wait(500, func(): return floor_._hot[2] > 0.0), "Pas grzmi")
		await _ticks(3)
		_press_guard(false)
		_check((combat.health == 100.0) == row[1], "%s pod basem: zdrowie %.0f" % [row[0], combat.health])


func _press_guard(pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_RIGHT
	event.pressed = pressed
	Input.parse_input_event(event)


func _meet_sebix() -> Node3D:
	await _start(&"sebix")
	await _wait(120, func(): return main.boss != null)
	await _walk_to(Vector3(0, 0, -1.6))
	await _talk(0)
	return main.chapter.sebix


## His blows arrive on the beat and give at least as much time as promised.
func _rhythm() -> void:
	var sebix := await _meet_sebix()
	var clock: Node = main.place.clock
	var blows := 0
	for i in 60 * 40:
		combat.health = 100.0
		sebix._until_drop = 99.0
		if sebix.state == sebix.State.WINDUP and sebix.clock == 0.0:
			_check(sebix._spec.windup >= 0.479, "Zamach trwa %.2f s" % sebix._spec.windup)
		var before: int = sebix.state
		await _ticks(1)
		if before == sebix.State.WINDUP and sebix.state == sebix.State.STRIKE:
			var off := fposmod(clock.time, Beat.BEAT)
			_check(minf(off, Beat.BEAT - off) < 0.04, "Cios poza rytmem o %.2f s" % minf(off, Beat.BEAT - off))
			blows += 1
		if blows >= 6:
			break
	_check(blows >= 6, "Sebix bije: %d" % blows)
	# Gienia: on the beat one and a half, between beats as always.
	clock.set_physics_process(false)
	clock.time = 6.0
	_check(is_equal_approx(combat.tempo.call(), 1.5), "W rytmie: %.2f" % combat.tempo.call())
	clock.time = 6.3
	_check(is_equal_approx(combat.tempo.call(), 1.0), "Między uderzeniami: %.2f" % combat.tempo.call())
	clock.stop()
	clock.time = 6.0
	_check(is_equal_approx(combat.tempo.call(), 1.0), "Bez muzyki nie ma premii")


func _slider() -> void:
	var sebix := await _meet_sebix()
	var floor_: Node3D = main.place.dancefloor
	sebix._until_drop = 0.0
	_check(await _wait(900, func(): combat.health = 100.0; return sebix.calling), "Sebix podnosi suwak")
	sebix.take_hit({"damage": 5.0, "push": 1.0, "from": player.global_position})
	_check(sebix.calling, "Lekki cios nie przerywa")
	sebix.take_hit({"damage": 5.0, "push": 1.0, "from": player.global_position, "heavy": true})
	_check(sebix.state == sebix.State.DAZED, "Mocny cios przerywa")
	await _ticks(100)
	_check(range(5).filter(floor_.warned).is_empty(), "Po przerwaniu podłoga milczy")
	_check(await _wait(300, func(): combat.health = 100.0; return sebix.state != sebix.State.DAZED), "Sebix dochodzi do siebie")
	sebix._until_drop = 0.0
	_check(await _wait(900, func(): combat.health = 100.0; return sebix.calling), "Drugi raz")
	_check(await _wait(120, func(): combat.health = 100.0; return range(5).any(floor_.warned)), "Drop")
	var dark: Array = range(5).filter(func(i): return not floor_.warned(i))
	var here: int = floor_.strip_at(player.global_position)
	_check(dark.size() == 1 and absi(dark[0] - here) == 1, "Jeden ciemny pas tuż obok: %s, Gienia na %d" % [dark, here])


func _speakers() -> void:
	await _alone()
	var floor_: Node3D = main.place.dancefloor
	var counts := []
	for speaker: Node3D in main.place.speakers:
		await _break_down(speaker)
		player.place(Vector3(0, 0, 1.0), 0.0, Vector2.ZERO)
		await _wait(120, func(): return range(5).all(func(i): return not floor_.warned(i)))
		var found := false
		for i in 200:
			combat.health = 100.0
			if range(5).any(floor_.warned):
				found = true
				break
			await _ticks(1)
		counts.append(range(5).filter(floor_.warned).size() if found else 0)
	_check(counts == [2, 1, 0], "Mniej kolumn, mniej pasów: %s" % [counts])
	_check(main.hud.objective == "Rozpraw się z ochroną dyskoteki", "Cel po kolumnach: %s" % main.hud.objective)
