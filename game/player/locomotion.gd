extends Node

const WALK_SPEED := 1.7
const RUN_SPEED := 3.6
const SPRINT_SPEED := 6.0
const ACCELERATION := 30.0
const BRAKING := 48.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	var body := get_parent() as CharacterBody3D
	# A 33 cm capsule meets an 18 cm curb at acos((33 - 18) / 33) ≈ 63°.
	# Let its rounded foot follow that edge, including on the way down.
	body.floor_max_angle = deg_to_rad(67.0)
	body.floor_snap_length = 0.21
	body.floor_constant_speed = true


func move(body: CharacterBody3D, direction: Vector3, walking: bool, sprinting: bool, delta: float) -> void:
	var speed := RUN_SPEED
	if walking:
		speed = WALK_SPEED
	elif sprinting:
		speed = SPRINT_SPEED

	var target := direction.limit_length() * speed
	var horizontal := Vector3(body.velocity.x, 0.0, body.velocity.z)
	var braking := target.is_zero_approx() or horizontal.dot(target) < 0.0
	var rate := BRAKING if braking else ACCELERATION
	horizontal = horizontal.move_toward(target, rate * delta)
	body.velocity.x = horizontal.x
	body.velocity.z = horizontal.z
	if not body.is_on_floor():
		body.velocity.y -= gravity * delta
	body.move_and_slide()
