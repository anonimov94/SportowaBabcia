extends SceneTree
## Drive the real scene through the InputMap. No teleportation between legs.

const Course := preload("res://course/course.tscn")

var course := Course.instantiate()
var player: CharacterBody3D
var camera: Camera3D
var failed := false
var frames := 0
var near_plane := PhysicsShapeQueryParameters3D.new()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var clearance := SphereShape3D.new()
	clearance.radius = 0.11
	near_plane.shape = clearance
	near_plane.collision_mask = 1
	root.add_child(course)
	current_scene = course
	player = course.get_node("Player")
	camera = player.get_node("Camera")
	await _ticks(4)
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


func _leg(yaw: float, goal: float) -> void:
	await _look(yaw)
	var axis := Vector3.AXIS_X if absf(sin(yaw)) > 0.5 else Vector3.AXIS_Z
	var sign_to_goal := signf(goal - player.position[axis])
	var stopping_distance := 0.48 if Input.is_action_pressed("sprint") else 0.19
	if Input.is_action_pressed("walk"):
		stopping_distance = 0.05
	_key(KEY_W, true)
	for i in 350:
		await _ticks(1)
		if (goal - player.position[axis]) * sign_to_goal < stopping_distance:
			break
	_key(KEY_W, false)
	await _ticks(10)
	_check(absf(goal - player.position[axis]) < 0.11, "Osiągnięcie celu %s" % goal)


func _look(yaw: float, pitch := -0.21) -> void:
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(camera.yaw - yaw, camera.pitch - pitch) / camera.SENSITIVITY
	mouse.relative = mouse.screen_relative
	Input.parse_input_event(mouse)
	await _ticks(2)
	_check(absf(angle_difference(camera.yaw, yaw)) < 0.001, "Obrót myszy")


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame
		frames += 1
		var ray := PhysicsRayQueryParameters3D.create(camera.pivot, camera.global_position, 1)
		ray.hit_from_inside = true
		var space := player.get_world_3d().direct_space_state
		_check(space.intersect_ray(ray).is_empty(), "Przeszkoda między kamerą i Gienią")
		near_plane.transform = camera.global_transform
		_check(space.intersect_shape(near_plane, 1).is_empty(), "Kamera w przeszkodzie")
		_check(player.position.y >= -0.01 and player.position.y <= 0.19, "Wysokość podłoża")


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)


func _check(condition: bool, message: String) -> void:
	if not condition and not failed:
		failed = true
		push_error("%s, klatka %d, pozycja %s" % [message, frames, player.position])
