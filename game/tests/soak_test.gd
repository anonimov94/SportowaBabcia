extends "res://tests/mission_test.gd"
## S12: half an hour of play without a restart. Whole missions by both routes, then a
## restless player who presses anything in every part of the story, with returns to the
## menu, saves and retries. Pass "-- 73 5" for five minutes.

const STAGES := [&"morning", &"gang", &"basement", &"night", &"boss", &"return", &"epilogue", &"order", &"evening", &"dusk", &"patrol", &"saturday", &"market", &"bazaar", &"keys", &"invoice", &"race", &"medal", &"errand", &"plots", &"king", &"jars", &"queue", &"paper", &"noise", &"yard", &"sebix", &"quiet"]
const KEYS := [KEY_W, KEY_A, KEY_S, KEY_D, KEY_SHIFT, KEY_C, KEY_F, KEY_SPACE, KEY_Q, KEY_TAB, KEY_E, KEY_G, KEY_ESCAPE]
const RESTLESS := 1200
## How far from the middle of each place Gienia can get: x, z to the north, z to the south.
const BOUNDS := {"market": Vector3(17, 8, 15), "stadium": Vector3(14, 54, 4), "allotment": Vector3(10, 27, 16), "queue": Vector3(11.5, 5.5, 11), "courtyard": Vector3(9.5, 9, 11.5)}

var _dice := RandomNumberGenerator.new()
var _seen := {}


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var minutes := float(args[1]) if args.size() > 1 else 30.0
	_dice.seed = int(args[0]) if args else 73
	_sandbox()
	var rounds := 0
	var sizes: Array[Dictionary] = []
	while frames < minutes * 3600 and not failed:
		await _mission(rounds % 2 == 0)
		for stage: StringName in STAGES:
			if not failed:
				await _restless(stage)
		rounds += 1
		main._on_menu(&"title")
		await _ticks(30)
		sizes.append(_size())
		main.queue_free()
		await _ticks(5)
	_clean()
	print("Rundy: %d, minuty gry: %d, tryby: %s" % [rounds, frames / 3600, _seen.keys()])
	# Sounds that still play make single rounds jump. A leak lifts the lowest value.
	var half := sizes.size() / 2
	for what: String in sizes[0]:
		var of := func(rows: Array) -> int: return rows.map(func(row): return row[what]).min()
		var early: int = of.call(sizes.slice(0, maxi(1, half)))
		var late: int = of.call(sizes.slice(half))
		print("%s: najmniej %d w pierwszej połowie, %d w drugiej" % [what, early, late])
		_check(late <= early * 1.03 + 2, "Rośnie: %s, z %d do %d" % [what, early, late])
	if not failed:
		print("OK: pół godziny gry bez wycieków i blokad" if minutes >= 30.0 else "OK: %d min gry bez wycieków i blokad" % minutes)
	quit(1 if failed else 0)


func _size() -> Dictionary:
	return {
		"obiekty": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"węzły": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"zasoby": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"sieroty": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"pamięć KiB": int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024),
	}


## Random keys and mouse for a while. The world must stay sane and the game must still
## listen afterwards: pause, go to the menu, continue.
func _restless(stage: StringName) -> void:
	var saved := State.new()
	saved.stage = stage
	saved.tip = _dice.randf() < 0.5
	saved.ferrule = _dice.randf() < 0.5
	if stage in [&"evening", &"dusk", &"patrol"]:
		saved.order = &"full" if saved.ferrule or _dice.randf() < 0.5 else &"discount"
	elif stage in [&"market", &"bazaar", &"keys"]:
		saved.clue = true
		saved.stew = [&"", &"honest", &"crate"][_dice.randi() % 3]
		saved.way = [&"", &"gate", &"back", &"tracks"][_dice.randi() % 4]
	if stage == &"race":
		saved.outfit = &"young"
	elif stage == &"queue":
		saved.outfit = &"coat"
	elif stage in [&"plots", &"king", &"yard", &"sebix"] or stage not in [&"morning", &"gang", &"basement", &"order", &"evening", &"dusk", &"saturday"] and not State.new().NEXT.has(stage) and stage not in [&"errand", &"noise", &"quiet"]:
		saved.outfit = &"tracksuit"
	if saved.album():
		# Somebody who has been shopping, with half of the walker in use.
		saved.money = 200
		saved.owned = ["bag", "cane", "beater", "pin", "umbrella", "potatoes"]
		saved.weapon = StringName(saved.owned[_dice.randi() % 6])
		saved.spare = StringName(saved.owned.filter(func(name): return name != String(saved.weapon))[_dice.randi() % 5])
		saved.respect = _dice.randi() % 200
		saved.rush = true
	saved.save()
	main._on_menu(&"continue")
	await _settle()
	var held := {}
	for i in RESTLESS:
		if i % 4 == 0:
			var input: int = KEYS[_dice.randi() % KEYS.size()] if _dice.randf() < 0.7 else [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT][_dice.randi() % 2]
			if input != KEY_ESCAPE or _dice.randf() < 0.15:
				_hold(held, input, not held.get(input, false))
		if i % 40 == 0 and main.player:
			main.player.camera.yaw += _dice.randf_range(-1.5, 1.5)
		await _ticks(1)
		_seen[main.mode] = true
		if main.mode == &"menu":
			# The title menu leads to the course and to the exit. Neither belongs to this test.
			for input in held:
				_hold(held, input, false)
			main._on_menu(&"continue")
			await _settle()
		_sane(stage)
		if failed:
			return
	for input in held:
		_hold(held, input, false)
	await _settle()
	for i in 6:
		if main.menu.visible:
			break
		await _tap(KEY_ESCAPE)
		await _ticks(10)
	_check(main.menu.visible, "%s: menu nie odpowiada, tryb %s" % [stage, main.mode])
	main._on_menu(&"title")
	await _ticks(5)
	_check(main.mode == &"menu" and main.menu.can_continue(), "%s: powrót do menu" % stage)


func _settle() -> void:
	_check(await _wait(600, func(): return not main.moving), "Przejście się nie kończy")
	await _ticks(10)


func _sane(stage: StringName) -> void:
	_check(current_scene == null, "%s: test uruchomił drugą scenę" % stage)
	_check(Engine.time_scale > 0.0 and Engine.time_scale <= 1.0, "%s: tempo %.2f" % [stage, Engine.time_scale])
	if not main.player:
		return
	var at: Vector3 = main.player.global_position
	var bounds: Vector3 = BOUNDS.get(main.place_name, Vector3(14, 28, 28))
	_check(at.is_finite() and absf(at.x) < bounds.x and at.z > -bounds.y and at.z < bounds.z and at.y > -0.5 and at.y < 4.0, "%s: Gienia poza światem %s" % [stage, at])
	_check(main.player.combat.health >= 0.0 and main.player.combat.health <= 100.0, "%s: zdrowie %.0f" % [stage, main.player.combat.health])
	_check(main.state.money >= 0 and main.state.parsley >= 0, "%s: kasa %d, pietruszka %d" % [stage, main.state.money, main.state.parsley])
