extends SceneTree
## Shared scene and simulated input for the integration tests.

const Course := preload("res://course/course.tscn")

var course := Course.instantiate()
var player: CharacterBody3D
var camera: Camera3D
var failed := false
var frames := 0
var _idle := 0
var near_plane := PhysicsShapeQueryParameters3D.new()


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


## A script error ends the test coroutine. Stop instead of idling forever.
func _physics_process(_delta: float) -> bool:
	_idle += 1
	if _idle > 60:
		push_error("Test przerwany w klatce %d" % frames)
		quit(1)
	return false


func _run() -> void:
	push_error("Missing test")
	quit(1)


func _setup() -> void:
	var clearance := SphereShape3D.new()
	clearance.radius = 0.11
	near_plane.shape = clearance
	near_plane.collision_mask = 1
	root.add_child(course)
	current_scene = course
	player = course.get_node("Player")
	camera = player.get_node("Camera")
	await _ticks(4)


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
		_idle = 0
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


func _mouse(button: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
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


func _tap(code: Key, gamepad := false) -> void:
	for pressed in [true, false]:
		if gamepad:
			var event := InputEventJoypadButton.new()
			event.button_index = JOY_BUTTON_BACK
			event.pressed = pressed
			Input.parse_input_event(event)
		else:
			_key(code, pressed)
		await _ticks(2)
