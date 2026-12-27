extends Node3D
## A column of three loudspeakers. It hums, it booms, and it isn't bolted down.

const Sound := preload("res://core/sound.gd")
const BOX := Color("2a2438")
const CONE := Color("15121f")

signal silenced(speaker: Node3D)

var health := 60.0
var max_health := 60.0
var awake := true
var kind := &"kolumna"
var data := {"name": "Kolumna", "size": 1.1, "sturdy": true, "anchored": true}
var tint := Color("ff3f9a")
var clock: Node

var _cones: Array[MeshInstance3D] = []
var _tower := Node3D.new()
var _shiver := 0.0
var _fall := -1.0


static func create(parent: Node3D, at: Vector3, heading: float, light: Color) -> Node3D:
	var speaker := new()
	speaker.position = at
	speaker.rotation.y = heading
	speaker.tint = light
	parent.add_child(speaker)
	return speaker


func _ready() -> void:
	add_child(_tower)
	for i in 3:
		_part(BoxMesh.new(), Vector3(1.0, 0.78, 0.8), Vector3(0, 0.4 + i * 0.8, 0), BOX)
		var rim := _part(CylinderMesh.new(), Vector3(0.66, 0.05, 0.66), Vector3(0, 0.4 + i * 0.8, 0.41), tint, true)
		rim.rotation.x = PI / 2
		var cone := _part(CylinderMesh.new(), Vector3(0.54, 0.08, 0.54), Vector3(0, 0.4 + i * 0.8, 0.43), CONE)
		cone.rotation.x = PI / 2
		_cones.append(cone)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.0, 2.4, 0.8)
	shape.position.y = 1.2
	body.add_child(shape)
	body.name = "Body"
	add_child(body)
	var hurtbox := Area3D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	var target := CollisionShape3D.new()
	target.shape = BoxShape3D.new()
	target.shape.size = Vector3(1.0, 2.2, 0.8)
	target.position.y = 1.1
	hurtbox.add_child(target)
	add_child(hurtbox)
	add_to_group("foes")


func _part(mesh: PrimitiveMesh, size: Vector3, at: Vector3, paint: Color, bright := false) -> MeshInstance3D:
	if mesh is BoxMesh:
		mesh.size = size
	else:
		mesh.top_radius = size.x / 2
		mesh.bottom_radius = size.x / 2
		mesh.height = size.y
		mesh.radial_segments = 18
		mesh.rings = 0
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	var coat := StandardMaterial3D.new()
	coat.albedo_color = paint
	if bright:
		coat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	part.material_override = coat
	_tower.add_child(part)
	return part


func shielded() -> bool:
	return false


func take_hit(hit: Dictionary) -> StringName:
	if health <= 0.0:
		return &"none"
	health = maxf(0.0, health - hit.damage)
	_shiver = 1.0
	Sound.play(&"crash" if health <= 0.0 else hit.get("sound", &"hit_cane"), global_position)
	if health <= 0.0:
		_silence(0.0)
		silenced.emit(self)
	return &"hit"


## As left behind before the last save: no noise, no falling.
func lie_down() -> void:
	health = 0.0
	_silence(1.0)


func _silence(fallen: float) -> void:
	_fall = fallen
	remove_from_group("foes")
	$Hurtbox.collision_layer = 0


func _process(delta: float) -> void:
	_shiver = move_toward(_shiver, 0.0, delta * 3.0)
	if _fall >= 0.0:
		_fall = minf(1.0, _fall + delta * 1.6)
		# It lies down backwards, away from the dancers.
		_tower.rotation.x = -PI / 2 * _fall * _fall
		_tower.position.y = 0.4 * _fall
		return
	_tower.rotation.z = 0.06 * _shiver * sin(_shiver * 40.0)
	var pulse: float = clock.pulse() if clock else 0.0
	for cone in _cones:
		cone.scale = Vector3.ONE * (1.0 + 0.14 * pulse)
