extends CharacterBody3D

@onready var camera := $Camera
@onready var gienia := $Gienia
@onready var locomotion := $Locomotion


func _physics_process(delta: float) -> void:
	camera.read_stick(delta)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0, input.y).rotated(Vector3.UP, camera.yaw)
	locomotion.move(self, direction, Input.is_action_pressed("walk"),
			Input.is_action_pressed("sprint"), delta)
	if not direction.is_zero_approx():
		var heading := atan2(-direction.x, -direction.z)
		gienia.rotation.y = rotate_toward(gienia.rotation.y, heading, delta * 14.0)
	var speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	gienia.update_motion(speed, delta)
	camera.follow(global_position, delta)
	# If there's no space behind Gienia, don't look through the back of her head.
	gienia.visible = camera.distance > 0.78


func place(at: Vector3, heading: float, view: Vector2) -> void:
	position = at
	velocity = Vector3.ZERO
	gienia.rotation.y = heading
	camera.reset_view(global_position, view)
	reset_physics_interpolation()
