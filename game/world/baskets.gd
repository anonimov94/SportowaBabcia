extends Node3D
## Shopping baskets spilled in a row between Gienia and whoever chases her. She steps over
## them. Danka has to clear them away, which takes her about five seconds. Baśka hops over
## single ones, but not over the pile in the middle. They hurt nobody.

const Sound := preload("res://core/sound.gd")
const HALF := 2.6
const PILE := 0.65
const FALL := 0.4
const HOLD := 5.0
const TOSS := 0.7
const TINTS := [Color("8f2438"), Color("d8405a"), Color("30384c")]

static var _mesh: ArrayMesh

var up: bool:
	get:
		return _age >= FALL and _age < FALL + HOLD
var _age := 0.0
var _boxes: Array[MeshInstance3D] = []
var _from: Array[Vector3] = []
var _to: Array[Vector3] = []
var _tossed := false


## Tips baskets from the rack into a line across the way from Gienia to `to`.
static func spill(parent: Node3D, duet: Node, rack: Vector3, gienia: Vector3, to: Vector3) -> Node3D:
	var row: Node3D = new()
	var way := (to - gienia) * Vector3(1, 0, 1)
	var gap := way.length()
	way = way.normalized() if gap > 0.1 else Vector3.FORWARD
	row.position = gienia * Vector3(1, 0, 1) + way * clampf(gap * 0.55, 0.9, 1.7)
	row.rotation.y = atan2(-way.x, -way.z)
	if is_instance_valid(duet.barrier):
		duet.barrier.queue_free()
	duet.barrier = row
	parent.add_child(row)
	row._drop_from(rack)
	return row


func _drop_from(rack: Vector3) -> void:
	for i in 7:
		var x := lerpf(-HALF + 0.25, HALF - 0.25, i / 6.0)
		for layer in (4 if i == 3 else 1):
			var box := MeshInstance3D.new()
			box.mesh = basket_mesh()
			box.rotation.y = randf_range(-0.35, 0.35)
			add_child(box)
			_boxes.append(box)
			_from.append(to_local(rack) + Vector3.UP * randf_range(0.5, 1.4))
			_to.append(Vector3(x, layer * 0.2, randf_range(-0.12, 0.12)))
	Sound.play(&"boxes", global_position)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < FALL + HOLD:
		var t := minf(1.0, _age / FALL)
		for i in _boxes.size():
			_boxes[i].position = _from[i].lerp(_to[i], t) + Vector3.UP * 0.7 * sin(PI * t)
		return
	if not _tossed:
		_tossed = true
		Sound.play(&"boxes", global_position, -3)
	var t := (_age - FALL - HOLD) / TOSS
	for i in _boxes.size():
		var out := Vector3(signf(_to[i].x) if absf(_to[i].x) > 0.1 else (1.0 if i % 2 else -1.0), 0, 0.5 if i % 3 else -0.6)
		_boxes[i].position = _to[i] + out * 1.3 * t + Vector3.UP * 0.6 * sin(PI * minf(t, 1.0))
		_boxes[i].rotation.x = 5.0 * t
		_boxes[i].scale = Vector3.ONE * maxf(0.01, 1.0 - smoothstep(0.5, 1.0, t))
	if t >= 1.0:
		queue_free()


## Which side of the row this place is on: one or minus one.
func side(at: Vector3) -> float:
	return 1.0 if to_local(at).z >= 0.0 else -1.0


## What is left of a sister's movement near the row.
func filter(foe: Node3D, wish: Vector3, target: Vector3) -> Vector3:
	var at := to_local(foe.global_position)
	var way := global_basis.inverse() * wish
	if at.z * way.z >= 0.0 or absf(at.z) > 0.85 or absf(at.x) > HALF + 0.3:
		return wish
	if foe.kind == &"danka":
		if side(foe.global_position) == side(target):
			return wish
		foe.clear_away()
		return Vector3.ZERO
	if absf(at.x) < PILE + 0.3:
		return global_basis * Vector3((1.0 if at.x >= 0.0 else -1.0) * wish.length(), 0, 0)
	foe.hop()
	return wish


## A plastic basket with a handle, drawn once and shared.
static func basket_mesh() -> ArrayMesh:
	if _mesh:
		return _mesh
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A bottom, slatted sides under a thick rim and a raised handle.
	var parts := [[Vector3(0, 0.02, 0), Vector3(0.5, 0.03, 0.34), 0], [Vector3(0, 0.4, 0), Vector3(0.36, 0.03, 0.04), 2],
			[Vector3(0.18, 0.33, 0), Vector3(0.03, 0.16, 0.04), 2], [Vector3(-0.18, 0.33, 0), Vector3(0.03, 0.16, 0.04), 2]]
	for side in [-1, 1]:
		for row in 3:
			parts.append([Vector3(0, 0.06 + row * 0.09, side * 0.18), Vector3(0.56, 0.055 if row < 2 else 0.06, 0.025), 1])
			parts.append([Vector3(side * 0.27, 0.06 + row * 0.09, 0), Vector3(0.025, 0.055 if row < 2 else 0.06, 0.36), 1])
		for x in [-0.27, -0.09, 0.09, 0.27]:
			parts.append([Vector3(x, 0.13, side * 0.175), Vector3(0.03, 0.22, 0.02), 0])
	for part in parts:
		var block := BoxMesh.new()
		block.size = part[1]
		var data := block.get_mesh_arrays()
		tool.set_color(TINTS[part[2]])
		for i: int in data[Mesh.ARRAY_INDEX]:
			tool.set_normal(data[Mesh.ARRAY_NORMAL][i])
			tool.add_vertex(data[Mesh.ARRAY_VERTEX][i] + part[0])
	var plastic := StandardMaterial3D.new()
	plastic.vertex_color_use_as_albedo = true
	plastic.vertex_color_is_srgb = true
	plastic.roughness = 0.9
	tool.set_material(plastic)
	_mesh = tool.commit()
	return _mesh
