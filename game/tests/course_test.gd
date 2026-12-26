extends "res://tests/course_fixture.gd"


func _run() -> void:
	await _setup()
	_check(not course.started, "Stoper wystartował przed ruchem")
	for lap in 3:
		if lap == 1:
			_key(KEY_SHIFT, true)
		if lap == 2:
			# Walk along the curb, then go around the left side of the stack.
			await _leg(0, 0.5)
			_key(KEY_SPACE, true)
			await _leg(PI / 2, -2.35)
			_key(KEY_SPACE, false)
		await _leg(0, -6.5)
		_check(absf(player.position.y - 0.18) < 0.01, "Schodek")
		await _leg(-PI / 2, 16)
		_check(course.returning, "Brak zmiany celu za bramą")
		await _leg(PI / 2, 0)
		await _leg(PI, 6)
		_check(course.completed == lap + 1 and not course.returning, "Powrót na start")
		_key(KEY_SHIFT, false)
		if failed:
			quit(1)
			return
		print("OK: tam i z powrotem ", lap + 1, "/3")
	var finish: float = course.elapsed
	await _look(0)
	_key(KEY_S, true)
	await _ticks(120)
	_key(KEY_S, false)
	_check(absf(player.position.z - 10.67) < 0.02, "Cofanie pod ścianę")
	_check(camera.distance < 0.2, "Skrócenie kamery")
	_check(course.elapsed == finish, "Zatrzymanie stopera")
	await _look(0, 1.5)
	_check(is_equal_approx(camera.pitch, deg_to_rad(38)), "Górny limit pochylenia")
	await _look(0, -1.5)
	_check(is_equal_approx(camera.pitch, deg_to_rad(-62)), "Dolny limit pochylenia")
	await _look(PI, -0.5)
	await _ticks(35)
	_check(is_equal_approx(camera.distance, camera.DISTANCE), "Powrót kamery")
	await _look(0)
	_key(KEY_W, true)
	await _ticks(35)
	_key(KEY_ESCAPE, true)
	await _ticks(2)
	_key(KEY_ESCAPE, false)
	var before := player.position
	await _ticks(10)
	_check(paused and player.position == before, "Pauza")
	_key(KEY_W, false)
	_key(KEY_ESCAPE, true)
	await _ticks(2)
	_key(KEY_ESCAPE, false)
	_check(not paused, "Wznowienie")
	await _ticks(8)
	var old_yaw: float = camera.yaw
	_axis(JOY_AXIS_LEFT_X, 1)
	_axis(JOY_AXIS_RIGHT_X, 0.8)
	_axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	await _ticks(14)
	_check(camera.yaw < old_yaw - 0.3 and player.velocity.length() > 5.0, "Osie pada i sprint")
	if not failed:
		print("OK: kamera, pauza, symulowane osie pada. Klatki fizyki: ", frames)
	quit(1 if failed else 0)
