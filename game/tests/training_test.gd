extends "res://tests/course_fixture.gd"


func _run() -> void:
	await _setup()
	_key(KEY_W, true)
	await _ticks(40)
	_key(KEY_W, false)
	await _ticks(10)
	_check(course.elapsed > 0.5 and player.velocity.is_zero_approx(), "Bieg i hamowanie")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_T)
	_check(paused and not course.training, "Pauza powinna blokować trening")
	await _tap(KEY_ESCAPE)
	_check(not paused, "Wznowienie przez Esc")
	await _look(0.35, -0.5)
	await _training(false)

	# Check Back on the return leg of the second lap, with nonzero progress.
	await _leg(0, -6.5)
	await _leg(-PI / 2, 16)
	await _leg(PI / 2, 0)
	await _leg(PI, 6)
	await _leg(0, -6.5)
	await _leg(-PI / 2, 16)
	_check(course.returning and course.completed == 1, "Powrót w drugim okrążeniu")
	await _training(true)
	if not failed:
		print("OK: pauza i trening, T i symulowany Back, powrót na tor")
	quit(1 if failed else 0)


func _training(gamepad: bool) -> void:
	var origin := player.position
	var facing: float = player.gienia.rotation.y
	var view := camera.rotation
	var progress := [course.completed, course.returning, course.target.position]
	var elapsed: float = course.elapsed
	await _tap(KEY_T, gamepad)
	_check(course.training and not course.target.visible, "Przejście na trening")
	var start := player.position
	var dummy := course.get_node("Dummy") as Node3D
	_check(absf(start.distance_to(dummy.position) - 0.98) < 0.03, "Pozycja przy manekinie")
	var frozen: float = course.elapsed
	_check(absf(frozen - elapsed) < 0.03, "Zachowanie wyniku stopera")
	_axis(JOY_AXIS_LEFT_X, 1)
	_axis(JOY_AXIS_RIGHT_X, 0.8)
	await _ticks(14)
	_axis(JOY_AXIS_LEFT_X, 0)
	_axis(JOY_AXIS_RIGHT_X, 0)
	await _ticks(10)
	_check(player.position.distance_to(start) > 0.4, "Ruch na treningu")
	_check(course.elapsed == frozen, "Zatrzymanie czasu treningu")
	await _tap(KEY_T, gamepad)
	_check(not course.training and course.target.visible and course.elapsed > frozen, "Wznowienie toru")
	_check(player.position.distance_to(origin) < 0.01, "Pozycja po treningu")
	_check(absf(angle_difference(player.gienia.rotation.y, facing)) < 0.001, "Obrót Gieni")
	_check(camera.rotation.is_equal_approx(view), "Obrót kamery")
	_check(progress == [course.completed, course.returning, course.target.position], "Postęp na torze")
