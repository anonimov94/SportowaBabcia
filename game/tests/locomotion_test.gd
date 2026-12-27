extends SceneTree

const Locomotion := preload("res://player/locomotion.gd")

var body := CharacterBody3D.new()
var motion := Locomotion.new()
var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


func _run() -> void:
	_box(Vector3(0, -0.5, 0), Vector3(40, 1, 40))
	_box(Vector3(0, 0.09, -4), Vector3(4, 0.18, 4))
	_box(Vector3(6, 0.3, -4), Vector3(4, 0.6, 4))
	_box(Vector3(-6, 0.09, -4), Vector3(4, 0.18, 4))
	_box(Vector3(-6, 2.2, -3), Vector3(4, 1, 6))
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.33
	capsule.height = 1.65
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	collider.position.y = capsule.height / 2.0
	body.collision_layer = 2
	body.add_child(collider)
	body.add_child(motion)
	root.add_child(body)

	await _start(0.0)
	await _move(1, Vector3.RIGHT)
	_check(body.velocity.x > 0.0 and body.velocity.x < 3.6, "Przyspieszenie")
	await _move(20, Vector3.RIGHT)
	_check(is_equal_approx(body.velocity.length(), 3.6), "Bieg")
	await _move(20, Vector3.RIGHT + Vector3.BACK)
	_check(is_equal_approx(body.velocity.length(), 3.6), "Skos")
	await _move(20, Vector3.LEFT * 0.5)
	_check(is_equal_approx(body.velocity.x, -1.8), "Zmiana kierunku i analog")
	await _move(20, Vector3.LEFT, true)
	_check(is_equal_approx(body.velocity.x, -1.7), "Chód")
	await _move(20, Vector3.LEFT, false, true)
	_check(is_equal_approx(body.velocity.x, -6.0), "Sprint")
	await _move(10, Vector3.ZERO)
	_check(body.velocity.is_zero_approx(), "Hamowanie")

	await _start(0.0)
	await _move(60, Vector3.FORWARD)
	_check(body.position.z < -3 and absf(body.position.y - 0.18) < 0.01, "Wejście na schodek")
	await _move(60, Vector3.BACK, false, true)
	_check(body.position.z > -1 and absf(body.position.y) < 0.01, "Zejście ze schodka")
	await _start(6.0)
	await _move(60, Vector3.FORWARD, false, true)
	_check(absf(body.position.z + 1.67) < 0.01, "Zatrzymanie na skrzynce")
	await _start(-6.0)
	await _move(60, Vector3.FORWARD, false, true)
	_check(body.position.z > -2.0 and body.position.y <= 0.051, "Schodek pod niskim sufitem")

	if not failed:
		print("OK: ruch, hamowanie i kolizje")
	quit(1 if failed else 0)


func _box(center: Vector3, size: Vector3) -> void:
	var obstacle := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	obstacle.add_child(collider)
	obstacle.position = center
	root.add_child(obstacle)


func _start(x: float) -> void:
	body.position = Vector3(x, 0.1, 0)
	body.velocity = Vector3.ZERO
	await _move(20, Vector3.ZERO)
	_check(body.is_on_floor() and absf(body.position.y) < 0.01, "Grawitacja")


func _move(ticks: int, direction: Vector3, walk := false, sprint := false) -> void:
	for i in ticks:
		await physics_frame
		motion.move(body, direction, walk, sprint, body.get_physics_process_delta_time())
		if not direction.is_zero_approx():
			_check(body.is_on_floor(), "Utrata kontaktu z podłożem")


func _check(condition: bool, label: String) -> void:
	if not condition:
		failed = true
		push_error("%s, pozycja %s, prędkość %s" % [label, body.position, body.velocity])
