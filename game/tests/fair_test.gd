extends "res://tests/mission_test.gd"
## Can each new fight be won with the bag, the cane and an empty till? The bot guards when
## it sees the flash, steps out of water and off the booming strips, and is never healed.
## -- seed name

const REFLEX := 0.25

var _dodged := 0


func _run() -> void:
	_sandbox()
	await _open()
	var part := OS.get_cmdline_user_args()[1]
	seed(int(OS.get_cmdline_user_args()[0]))
	var saved := State.new()
	saved.stage = StringName(part)
	saved.outfit = &"tracksuit"
	saved.falls = 1
	saved.money = 0
	saved.save()
	await _reload()
	var chapter: Node = main.chapter
	if part in ["king", "sebix", "boss"]:
		await _wait(120, func(): return main.boss != null)
		await _walk_to(main.boss.global_position + Vector3.BACK * 3.4)
		await _talk(0)
	combat.parry_window = Settings.DIFFICULTY[1].parry
	var from := frames
	var wounds := [0.0, 0, 0]
	combat.hurt.connect(func(amount: float, result: StringName):
		wounds[0] += amount
		if result in [&"hit", &"broken"]:
			wounds[1] += 1
		elif result == &"parried":
			wounds[2] += 1)
	var done := {"king": func(): return main.state.stage == &"king" and squad._standing() == 0,
		"sebix": func(): return squad._standing() == 0,
		"boss": func(): return squad._standing() == 0,
		"plots": func(): return main.state.stage == &"king",
		"yard": func(): return chapter._wave == 3,
		"market": func(): return main.place.gate_open}
	var won := false
	while frames - from < 60 * 150 and combat.health > 0.0 and main.mode in [&"play", &"talk"]:
		if done[part].call():
			won = true
			break
		if await _evade():
			continue
		if part == "market" and not squad.alerted:
			# Straight to the guards at the gate, the loudest of the three ways.
			await _walk_to(Vector3(2.6, 0, 12.4) if player.global_position.x < 1.5 else Vector3(2.8, 0, 5.0), 0.6)
			continue
		if squad._standing() == 0 or not squad.alerted:
			await _walk_to(Vector3(0, 0, player.global_position.z - 2.0 if player.global_position.z > -5.0 else -5.0), 0.5)
			continue
		await _fight(400, func(): return done[part].call() or _danger(), REFLEX)
	print("%s ziarno %s: %s, stracone zdrowie %.0f, trafień %d, kontr %d, %.0f s, uników %d" % [part, OS.get_cmdline_user_args()[0], "WYGRANA" if won else "przegrana", wounds[0], wounds[1], wounds[2], (frames - from) / 60.0, _dodged])
	_check(won, "Uczciwa walka przegrana: " + part)
	_clean()
	quit(1 if failed else 0)


func _danger() -> bool:
	if main.place_name in ["parking", "market"]:
		return false
	if main.place_name == "courtyard":
		var strip: int = main.place.dancefloor.strip_at(player.global_position)
		return strip >= 0 and main.place.dancefloor.warned(strip)
	return main.place.sprinklers.any(func(s): return s.state in [1, 2] and s.holds(player.global_position))


## Runs sideways out of the marked ground.
func _evade() -> bool:
	if not _danger():
		return false
	_dodged += 1
	var goal := player.global_position
	if main.place_name == "courtyard":
		var floor_: Node3D = main.place.dancefloor
		var here: int = floor_.strip_at(goal)
		var free := range(5).filter(func(i): return not floor_.warned(i))
		if free.is_empty():
			return false
		free.sort_custom(func(a, b): return absi(a - here) < absi(b - here))
		goal.x = floor_.middle(free[0])
	else:
		for s in main.place.sprinklers:
			if s.state in [1, 2] and s.holds(goal):
				goal += s._head.global_basis.x * (2.0 if (goal - s.global_position).dot(s._head.global_basis.x) >= 0.0 else -2.0)
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	for i in 50:
		var way := goal - player.global_position
		way.y = 0
		if way.length() < 0.35 or combat.health <= 0.0:
			break
		player.camera.yaw = atan2(-way.x, -way.z)
		await _ticks(1)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	await _ticks(1)
	return true
