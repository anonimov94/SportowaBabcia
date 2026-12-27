extends Node3D
## A pile of empty cardboard boxes. It gives way to anyone who runs into it, and an
## enemy thrown into it scatters it all over the place.

const Sound := preload("res://core/sound.gd")
const CARD := [Color("b98a55"), Color("a87a49"), Color("c69a66")]
const TAPE := Color("ecd3a0")
const PRINT := Color("a3245a")

static var _card: StandardMaterial3D

var burst := false
var boxes: Array[MeshInstance3D] = []
var _sizes: Array[Vector3] = []
var _speeds: Array[Vector3] = []
var _spins: Array[Vector3] = []
var _age := 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


static func create(parent: Node3D, at: Vector3, turn := 0.0) -> Node3D:
	var pile: Node3D = new()
	pile.position = at
	pile.rotation.y = turn
	parent.add_child(pile)
	return pile


func _ready() -> void:
	add_to_group(&"cartons")
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(position.snappedf(0.1))
	# Four at the bottom, two on them, one on top.
	for spot: Vector3 in [Vector3(-0.31, 0, -0.29), Vector3(0.32, 0, -0.27), Vector3(-0.29, 0, 0.32), Vector3(0.3, 0, 0.3),
			Vector3(-0.27, 1, 0.02), Vector3(0.3, 1, -0.04), Vector3(0.02, 2, 0.03)]:
		var size := Vector3(dice.randf_range(0.5, 0.58), dice.randf_range(0.42, 0.46), dice.randf_range(0.48, 0.56)) * (1.0 - 0.08 * spot.y)
		_box(spot * Vector3(1, 0.44, 1) + Vector3.UP * size.y / 2, size, dice)
	var reach := Area3D.new()
	reach.collision_layer = 0
	reach.collision_mask = 0xffff
	reach.monitorable = false
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.15, 1.4, 1.15)
	shape.position.y = 0.7
	reach.add_child(shape)
	add_child(reach)
	reach.body_entered.connect(_on_body_entered)
	set_physics_process(false)


func _box(at: Vector3, size: Vector3, dice: RandomNumberGenerator) -> void:
	var box := MeshInstance3D.new()
	# Card, tape and print in one mesh: a pile costs seven draws instead of twenty-one.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	_block(tool, Vector3.ZERO, size, CARD[dice.randi() % CARD.size()])
	_block(tool, Vector3.ZERO, Vector3(0.07, size.y + 0.006, size.z + 0.006), TAPE)
	_block(tool, Vector3(size.x * 0.27, -size.y * 0.12, 0), Vector3(0.15, 0.13, size.z + 0.004), PRINT)
	box.mesh = tool.commit()
	if not _card:
		_card = StandardMaterial3D.new()
		_card.vertex_color_use_as_albedo = true
		_card.vertex_color_is_srgb = true
		_card.roughness = 0.9
	box.material_override = _card
	# Boxes move, and reflections are taken only once.
	box.layers = 2
	box.position = at
	box.rotation.y = dice.randf_range(-0.16, 0.16)
	add_child(box)
	boxes.append(box)
	_sizes.append(size)
	_speeds.append(Vector3.ZERO)
	_spins.append(Vector3.ZERO)


func _block(tool: SurfaceTool, middle: Vector3, size: Vector3, tint: Color) -> void:
	var block := BoxMesh.new()
	block.size = size
	var data := block.get_mesh_arrays()
	tool.set_color(tint)
	for i: int in data[Mesh.ARRAY_INDEX]:
		tool.set_normal(data[Mesh.ARRAY_NORMAL][i])
		tool.add_vertex(data[Mesh.ARRAY_VERTEX][i] + middle)


func _on_body_entered(body: Node3D) -> void:
	if burst or body is not CharacterBody3D:
		return
	scatter(body.velocity)
	if body.has_method("into_cartons"):
		body.into_cartons()


func scatter(push: Vector3) -> void:
	if burst:
		return
	burst = true
	push.y = 0
	Sound.play(&"boxes", global_position)
	for i in boxes.size():
		var out := (boxes[i].global_position - global_position) * Vector3(1, 0, 1)
		_speeds[i] = push.limit_length(8.0) * randf_range(0.25, 0.7) + out * randf_range(2.0, 4.5) + Vector3.UP * randf_range(1.2, 3.8)
		_spins[i] = Vector3(randf_range(-7, 7), randf_range(-4, 4), randf_range(-7, 7))
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	_age += delta
	var space := get_world_3d().direct_space_state
	for i in boxes.size():
		var box := boxes[i]
		var size := _sizes[i]
		_speeds[i].y -= _gravity * delta
		var step := _speeds[i] * delta
		var flat := Vector3(step.x, 0, step.z)
		if flat.length() > 0.003:
			var ray := PhysicsRayQueryParameters3D.create(box.global_position, box.global_position + flat + flat.normalized() * 0.3, 1)
			var wall := space.intersect_ray(ray)
			if wall and absf(wall.normal.y) < 0.5:
				_speeds[i] = _speeds[i].bounce(wall.normal) * 0.4
				step = _speeds[i] * delta
		box.global_position += step
		if _spins[i].length() > 0.01:
			box.global_basis = Basis(_spins[i].normalized(), _spins[i].length() * delta) * box.global_basis
		# How far the box reaches below its middle in this position.
		var under := box.global_basis.orthonormalized().inverse() * Vector3.UP
		var low := (absf(under.x) * size.x + absf(under.y) * size.y + absf(under.z) * size.z) / 2.0
		if box.global_position.y - low < global_position.y:
			box.global_position.y = global_position.y + low
			_speeds[i] = Vector3(_speeds[i].x * 0.72, absf(_speeds[i].y) * 0.3, _speeds[i].z * 0.72)
			_spins[i] *= 0.6
			_settle(box, delta)
	if _age > 2.6:
		set_physics_process(false)


## On the ground a box tips over to its nearest side.
func _settle(box: MeshInstance3D, delta: float) -> void:
	var basis_now := box.global_basis.orthonormalized()
	var best := Vector3.UP
	for axis: Vector3 in [basis_now.x, basis_now.y, basis_now.z]:
		if absf(axis.y) > absf(best.y) or best == Vector3.UP:
			best = axis
	var goal := Vector3.UP * signf(best.y)
	var angle := best.angle_to(goal)
	if angle > 0.002:
		box.global_basis = Basis(best.cross(goal).normalized(), minf(angle, delta * 7.0)) * basis_now
