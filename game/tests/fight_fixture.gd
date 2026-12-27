extends SceneTree
## A flat walled arena with Gienia, for tests of enemies and the boss.

const Squad := preload("res://enemies/squad.gd")

var arena := Node3D.new()
var player: CharacterBody3D
var combat: Node
var squad: Node
var failed := false
var frames := 0
## The automatic player lifts and throws whoever he counters.
var throws := false
## Whom the automatic player goes for first. Otherwise it takes the closest one.
var prey: Node3D
var _idle := 0


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	# Pass "-- 7" to try another sequence of enemy decisions.
	var chosen := OS.get_cmdline_user_args()
	seed(int(chosen[0]) if chosen else 73)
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


func _setup(crate := false) -> void:
	var ground := StaticBody3D.new()
	arena.add_child(ground)
	_box(ground, Vector3(0, -0.5, 0), Vector3(24, 1, 24))
	for side in [-1, 1]:
		_box(ground, Vector3(side * 12, 1.5, 0), Vector3(0.5, 3, 24))
		_box(ground, Vector3(0, 1.5, side * 12), Vector3(24, 3, 0.5))
	if crate:
		_box(ground, Vector3(0, 1, -3), Vector3(5, 2, 1))
	player = load("res://player/player.tscn").instantiate()
	arena.add_child(player)
	squad = Squad.new()
	arena.add_child(squad)
	root.add_child(arena)
	combat = player.get_node("Combat")
	squad.prepare(ground, player)
	await _ticks(4)


func _box(body: StaticBody3D, center: Vector3, size: Vector3) -> void:
	var collider := CollisionShape3D.new()
	collider.shape = BoxShape3D.new()
	collider.shape.size = size
	collider.position = center
	body.add_child(collider)


func _ticks(count: int) -> void:
	for i in count:
		await physics_frame
		frames += 1
		_idle = 0


func _wait(limit: int, done: Callable) -> bool:
	for i in limit:
		if done.call():
			return true
		await _ticks(1)
	return false


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)


func _mouse(button: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	Input.parse_input_event(event)


func _tap(code: Key) -> void:
	_key(code, true)
	await _ticks(2)
	_key(code, false)
	await _ticks(1)


func _click(button := MOUSE_BUTTON_LEFT) -> void:
	_mouse(button, true)
	await _ticks(2)
	_mouse(button, false)
	await _ticks(1)


func _check(condition: bool, message: String) -> void:
	if not condition and not failed:
		failed = true
		push_error("%s, klatka %d" % [message, frames])


## Looks for the closest standing enemy, walks up, hits, and defends against
## visible wind-ups. Uses input events only. With a `reflex` in seconds it waits for
## the flash like a person and raises the guard that much later.
func _fight(limit: int, done: Callable, reflex := 0.0) -> bool:
	var held := {}
	var seen := 0.0
	for i in limit:
		if done.call() or combat.health <= 0.0:
			break
		var foe: Node3D = prey if is_instance_valid(prey) and prey.is_in_group("foes") else combat.nearest(40.0, 0.0)
		var threat := false
		var flash := false
		for other in get_nodes_in_group("foes"):
			if other.get("threat") and other.threatens(player):
				threat = true
				flash = flash or other.cue
		seen = seen + 1.0 / 60.0 if flash else 0.0
		if throws and combat.catch():
			_hold(held, MOUSE_BUTTON_RIGHT, false)
			await _tap(KEY_E)
			continue
		if foe:
			var offset := foe.global_position - player.global_position
			player.camera.yaw = atan2(-offset.x, -offset.z)
			var near := offset.length() < 1.5 * maxf(1.0, foe.data.size * 0.9)
			if foe.has_method("charge_eta") and foe.charge_eta(player) < 0.34:
				# Roll sideways out of a charge.
				_hold(held, KEY_W, false)
				_hold(held, KEY_D, true)
				_hold(held, KEY_SPACE, true)
				await _ticks(3)
				_hold(held, KEY_SPACE, false)
				await _ticks(24)
				_hold(held, KEY_D, false)
				continue
			_hold(held, KEY_W, not near and not threat)
			_hold(held, MOUSE_BUTTON_RIGHT, threat and (reflex == 0.0 or seen >= reflex))
			var heavy: bool = foe.shielded() and combat.stamina > 45.0
			_hold(held, KEY_F, near and not threat and heavy and i % 12 < 4)
			_hold(held, MOUSE_BUTTON_LEFT, near and not threat and not heavy and i % 12 < 4)
		await _ticks(1)
	for input in held:
		_hold(held, input, false)
	return done.call()


func _hold(held: Dictionary, input: int, down: bool) -> void:
	if held.get(input, false) == down:
		return
	held[input] = down
	if input < 16:
		_mouse(input as MouseButton, down)
	else:
		_key(input as Key, down)
