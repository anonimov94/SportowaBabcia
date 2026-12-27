extends StaticBody3D
## Shared kit for places made of coloured blocks. Boxes and balls are batched, so a
## whole place costs a few draw calls. All measurements are in metres.

const NAVY := Color("202a45")
const STEEL := Color("45556f")
const CREAM := Color("ffedc0")
const ORANGE := Color("ff902e")
const RED := Color("ce2843")
const BLUE := Color("347085")
const PRODUCE := [Color("de2830"), Color("a6c837"), Color("ff811c")]

var _rng := RandomNumberGenerator.new()
var _boxes: Array[Transform3D] = []
var _colors: Array[Color] = []
var _round: Array[Transform3D] = []
var _round_colors: Array[Color] = []
var _glow: Array[Transform3D] = []
var _glow_colors: Array[Color] = []


## Turn everything added since the last call into meshes. Compatibility lights at most
## eight lamps per mesh, so large places flush once per area.
func _flush(roughness := 0.82) -> void:
	_batch(BoxMesh.new(), _boxes, _colors, roughness)
	var ball := SphereMesh.new()
	ball.radial_segments = 8
	ball.rings = 4
	_batch(ball, _round, _round_colors, roughness)
	_batch(BoxMesh.new(), _glow, _glow_colors, roughness, true)
	for list in [_boxes, _colors, _round, _round_colors, _glow, _glow_colors]:
		list.clear()


func _ball(center: Vector3, size: Vector3, tint: Color) -> void:
	_round.append(Transform3D(Basis.from_scale(size), center))
	_round_colors.append(tint)


## An unlit block: lamps, screens and neon tubes.
func _lit(center: Vector3, size: Vector3, tint: Color, rotation_euler := Vector3.ZERO) -> void:
	_glow.append(Transform3D(Basis.from_euler(rotation_euler).scaled_local(size), center))
	_glow_colors.append(tint)


func _stack(base: Vector3, count: int, fruit: int) -> void:
	var x := base.x
	var y := base.y
	var z := base.z
	var height := 0.65 * count
	_collision(Vector3(x, y + height / 2 + 0.04, z), Vector3(1.2, height + 0.08, 0.92))
	for layer in count:
		var center := Vector3(x, y + 0.325 + layer * 0.65, z)
		_box(center, Vector3(1.09, 0.58, 0.81), Color("683932"))
		for side in [-1, 1]:
			for end in [-1, 1]:
				_box(center + Vector3(0.52 * side, 0, 0.39 * end), Vector3(0.11, 0.65, 0.11), Color("a3552d"))
			for j in 4:
				var wood := Color("e89248").darkened(0.06 * ((j + layer) % 3))
				_box(center + Vector3(0, j * 0.155 - 0.23, 0.43 * side), Vector3(1.2, 0.123, 0.05), wood)
				_box(center + Vector3(0.572 * side, j * 0.155 - 0.23, 0), Vector3(0.051, 0.123, 0.9), wood)
			_box(center + Vector3(0.16, 0.025, 0.458 * side), Vector3(0.4, 0.2, 0.01), CREAM)
			_box(center + Vector3(0.16, 0.026, 0.467 * side), Vector3(0.22, 0.065, 0.01), RED)
	for i in 6:
		for j in 4:
			var spot := Vector3(x + (i - 2.5) * 0.179, y + height, z + (j - 1.5) * 0.183)
			spot.y += _rng.randf_range(-0.02, 0.025)
			_round.append(Transform3D(Basis.from_scale(Vector3.ONE * 0.18), spot))
			if fruit != 2 and (i + j) % 2 == 0:
				_box(spot + Vector3(0.027, 0.091, 0), Vector3(0.083, 0.011, 0.04),
						Color("416235"), Vector3(0, j, 0.45))
			_round_colors.append(PRODUCE[fruit].darkened(_rng.randf_range(0, 0.18)))


func _lamp(x: float, z: float) -> void:
	var foot := Vector3(x, 0, z)
	var arm := Vector3(-signf(x) * 0.6, 0, 0)
	_solid(foot + Vector3.UP * 2.17, Vector3(0.14, 4.34, 0.14), NAVY)
	_solid(foot + arm + Vector3.UP * 4.36, Vector3(1.34, 0.12, 0.24), NAVY)
	_box(foot + arm * 1.6 + Vector3.UP * 4.25, Vector3(0.66, 0.13, 0.37), CREAM)
	_light(foot + arm * 1.6 + Vector3.UP * 4, Color("ffbb7a"), 3.5, 7)

func _light(at: Vector3, color: Color, energy: float, reach: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_energy = energy
	lamp.light_color = color
	lamp.omni_range = reach
	lamp.position = at
	add_child(lamp)


func _sign(text: String, at: Vector3, scale: float, yaw: float, tint := CREAM) -> void:
	var label := Label3D.new()
	label.position = at
	label.rotation.y = yaw
	label.text = text
	label.font_size = 82
	label.pixel_size = scale
	label.modulate = tint
	label.outline_modulate = NAVY
	label.outline_size = 8
	label.double_sided = false
	add_child(label)


func _solid(center: Vector3, size: Vector3, tint: Color) -> void:
	_collision(center, size)
	_box(center, size, tint)


func _collision(center: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.position = center
	collider.shape = shape
	add_child(collider)


func _box(center: Vector3, size: Vector3, tint: Color, rotation_euler := Vector3.ZERO) -> void:
	_boxes.append(Transform3D(Basis.from_euler(rotation_euler).scaled_local(size), center))
	_colors.append(tint)


## A barred door across a gap in a wall.
func _bars(at: Vector3, turn: float, wide := 1.5) -> StaticBody3D:
	var door := StaticBody3D.new()
	door.position = at
	door.rotation.y = turn
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(wide, 2.6, 0.2)
	shape.position.y = 1.3
	door.add_child(shape)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("4a5876")
	var gap := (wide - 0.18) / 4.0
	for i in 7:
		var bar := MeshInstance3D.new()
		bar.mesh = BoxMesh.new()
		bar.mesh.size = Vector3(0.07, 2.2, 0.07) if i < 5 else Vector3(wide, 0.08, 0.09)
		bar.material_override = paint
		bar.position = Vector3((i - 2) * gap, 1.1, 0) if i < 5 else Vector3(0, 0.3 + (i - 5) * 1.7, 0)
		door.add_child(bar)
	add_child(door)
	return door


## A flask of broth, hidden until somebody needs it.
func _flask(at: Vector3) -> Node3D:
	var flask := Node3D.new()
	flask.position = at
	add_child(flask)
	for part in [[0.09, 0.34, 0.17, RED], [0.075, 0.1, 0.39, CREAM], [0.092, 0.05, 0.2, ORANGE]]:
		var mesh := MeshInstance3D.new()
		mesh.mesh = CylinderMesh.new()
		mesh.mesh.top_radius = part[0]
		mesh.mesh.bottom_radius = part[0]
		mesh.mesh.height = part[1]
		mesh.position.y = part[2]
		var paint := StandardMaterial3D.new()
		paint.albedo_color = part[3]
		mesh.material_override = paint
		flask.add_child(mesh)
	flask.visible = false
	return flask


func _batch(mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color], roughness: float, unlit := false) -> void:
	if transforms.is_empty():
		return
	var material := StandardMaterial3D.new()
	if unlit:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = roughness
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.use_colors = true
	batch.instance_count = transforms.size()
	# Known bounds let the engine cull at once and the tests count lamps without a screen.
	var bounds := transforms[0] * mesh.get_aabb()
	for spot in transforms:
		bounds = bounds.merge(spot * mesh.get_aabb())
	for i in transforms.size():
		batch.set_instance_transform(i, transforms[i])
		batch.set_instance_color(i, colors[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.custom_aabb = bounds
	instance.material_override = material
	if unlit:
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
