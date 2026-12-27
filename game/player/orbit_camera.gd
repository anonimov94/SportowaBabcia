extends Camera3D

const DISTANCE := 3.45
const PIVOT_HEIGHT := 1.28
const SENSITIVITY := 0.003
const STICK_RATE := Vector2(3.2, 2.4)

var yaw := 0.0
var pitch := deg_to_rad(-12.0)
var distance := DISTANCE
## Player preference, one is the default speed.
var sensitivity := 1.0
var pivot: Vector3
var _shake := 0.0
var _probe := PhysicsShapeQueryParameters3D.new()


func _ready() -> void:
	top_level = true
	var sphere := SphereShape3D.new()
	# Enclose the near plane, including its corners at 21:9.
	sphere.radius = 0.18
	_probe.shape = sphere
	_probe.collision_mask = 1
	reset_view(get_parent().global_position, Vector2(yaw, pitch))


func reset_view(feet: Vector3, view: Vector2) -> void:
	yaw = view.x
	pitch = view.y
	distance = DISTANCE
	pivot = feet + Vector3.UP * PIVOT_HEIGHT
	follow(feet, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if OS.has_feature("web") and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion and get_parent().control:
		_turn(event.screen_relative * SENSITIVITY * sensitivity)


func read_stick(delta: float) -> void:
	var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	_turn(stick * STICK_RATE * sensitivity * delta)


func _turn(offset: Vector2) -> void:
	yaw = wrapf(yaw - offset.x, -PI, PI)
	pitch = clampf(pitch - offset.y, deg_to_rad(-62), deg_to_rad(38))


## Swing towards an enemy in focus. View from the side a little, so Gienia doesn't hide it.
func track(feet: Vector3, target: Vector3, delta: float) -> void:
	var offset := target - feet
	var wanted := atan2(-offset.x, -offset.z) + 0.22
	var ease_in := 1.0 - exp(-7.0 * delta)
	yaw = lerp_angle(yaw, wanted, ease_in)
	pitch = lerpf(pitch, -0.24, ease_in * 0.5)


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


func follow(feet: Vector3, delta: float) -> void:
	pivot.x = feet.x
	pivot.z = feet.z
	pivot.y = lerpf(pivot.y, feet.y + PIVOT_HEIGHT, 1.0 - exp(-18.0 * delta))
	rotation = Vector3(pitch, yaw, 0)
	_probe.transform = Transform3D(Basis.IDENTITY, pivot)
	_probe.motion = basis.z * DISTANCE
	var fraction := get_world_3d().direct_space_state.cast_motion(_probe)[0]
	# Retract immediately against an obstacle, ease back out when the view clears.
	distance = minf(fraction * DISTANCE, move_toward(distance, DISTANCE, 7.5 * delta))
	global_position = pivot + basis.z * distance
	_shake = move_toward(_shake, 0.0, delta * 0.9)
	h_offset = randf_range(-0.12, 0.12) * _shake
	v_offset = randf_range(-0.12, 0.12) * _shake
