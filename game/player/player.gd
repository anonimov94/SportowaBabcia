extends CharacterBody3D

const Sound := preload("res://core/sound.gd")

## Cleared while Gienia talks or a menu covers the game.
var control := true
## Under a crate, see world/crate.gd.
var hidden := false

@onready var camera := $Camera
@onready var gienia := $Gienia
@onready var locomotion := $Locomotion
@onready var combat := $Combat


func _ready() -> void:
	gienia.stepped.connect(func(speed: float): Sound.play(&"step", global_position, -20 + speed * 1.6, 0.14))


func _physics_process(delta: float) -> void:
	if control:
		camera.read_stick(delta)
	var input := Vector2.ZERO
	if control:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0, input.y).rotated(Vector3.UP, camera.yaw)
	combat.step(delta, direction)
	if combat.busy():
		locomotion.glide(self, combat.drive, delta)
	else:
		var guarding: bool = combat.state == combat.State.BLOCK
		var sprinting: bool = Input.is_action_pressed("sprint") and not guarding
		locomotion.move(self, direction, guarding or Input.is_action_pressed("walk"), sprinting, delta)
		_turn(direction, guarding, sprinting, delta)
	var speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	gienia.update_motion(speed, delta)
	if is_instance_valid(combat.focus):
		camera.track(global_position, combat.focus.global_position, delta)
	camera.follow(global_position, delta)
	# If there's no space behind Gienia, don't look through the back of her head.
	gienia.visible = camera.distance > 0.78 and not hidden


func _turn(direction: Vector3, guarding: bool, sprinting: bool, delta: float) -> void:
	var facing := direction
	# A guard goes up towards the blow. After that she keeps facing the same way.
	var striker: Node3D = combat.attacker() if guarding and combat.clock < 0.3 else null
	if striker:
		facing = striker.global_position - global_position
	elif is_instance_valid(combat.focus) and not sprinting:
		facing = combat.focus.global_position - global_position
	elif guarding:
		var foe: Node3D = combat.nearest(4.0, 0.3)
		facing = foe.global_position - global_position if foe else Vector3.ZERO
	if Vector2(facing.x, facing.z).length() > 0.05:
		gienia.rotation.y = rotate_toward(gienia.rotation.y, atan2(-facing.x, -facing.z), delta * (22.0 if striker else 14.0))


func take_hit(hit: Dictionary) -> StringName:
	return combat.take_hit(hit)


func place(at: Vector3, heading: float, view: Vector2) -> void:
	position = at
	velocity = Vector3.ZERO
	gienia.rotation.y = heading
	camera.reset_view(global_position, view)
	reset_physics_interpolation()
