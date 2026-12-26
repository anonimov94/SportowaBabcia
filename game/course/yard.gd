extends StaticBody3D
## All measurements in metres. Only the raised L-shaped pavement connects both ends.

const NAVY := Color("202a45")
const STEEL := Color("45556f")
const CREAM := Color("ffedc0")
const ORANGE := Color("ff902e")
const RED := Color("ce2843")
const BLUE := Color("347085")
const CURB := 0.18
const PRODUCE := [Color("de2830"), Color("a6c837"), Color("ff811c")]

var _rng := RandomNumberGenerator.new()
var _boxes: Array[Transform3D] = []
var _colors: Array[Color] = []
var _round: Array[Transform3D] = []
var _round_colors: Array[Color] = []


func _ready() -> void:
	_rng.seed = 94
	_sidewalk()
	_shop()
	_fences()
	_gate()
	_crate(-1.55, 3.4, 2, 0)
	_crate(2.4, 4.4, 1, 1)
	_crate(1.05, -0.7, 2, 2)
	_crate(-1.05, -3.8, 1, 1)
	_crate(2.6, -8.0, 2, 0)
	_crate(5.8, -5.0, 2, 2)
	_crate(12.5, -8.5, 1, 1)
	_crate(15.7, -4.1, 2, 0)
	_crate(16.95, -4.1, 1, 2)
	_lamp(-4.15, 2.1)
	_lamp(4.15, -2.6)
	_lamp(18.9, -9.5)
	_details()
	_batch(BoxMesh.new(), _boxes, _colors)
	var ball := SphereMesh.new()
	ball.radial_segments = 8
	ball.rings = 4
	_batch(ball, _round, _round_colors)


func _details() -> void:
	# Foliage behind the concrete fence. Keep the route and sight line to the sign clear.
	for trunk in [Vector3(-6.7, 0, 0), Vector3(6.7, 0, -0.5), Vector3(-6.7, 0, -6.5),
			Vector3(14, 0, -13.1), Vector3(6.7, 0, 9), Vector3(17, 0, 0.1)]:
		_box(trunk + Vector3.UP * 1.75, Vector3(0.35, 3.5, 0.35), NAVY)
		for i in 12:
			var offset := Vector3(_rng.randf_range(-0.88, 0.88), _rng.randf_range(3.2, 4.9), _rng.randf_range(-1.7, 1.7))
			var size := Vector3(1.75, 2.1, 2.2) * _rng.randf_range(0.8, 1.3)
			_round.append(Transform3D(Basis.from_scale(size), trunk + offset))
			_round_colors.append(Color("226568").darkened(_rng.randf_range(0, 0.47)))
	for i in 65:
		var x := _rng.randf_range(2.8, 4.45) * (-1 if i % 2 else 1)
		var z := _rng.randf_range(-9.0, 10.5)
		var y := 0.01 + (CURB if z < 1 else 0.0)
		var leaf := ORANGE if i % 3 else RED
		_box(Vector3(x, y, z), Vector3(0.075, 0.009, 0.14), leaf.darkened(0.22), Vector3(0, i, 0))
	# Enamel street sign and turn arrows.
	_box(Vector3(4.438, 1.82, 0.9), Vector3(0.055, 0.61, 2.04), NAVY)
	_box(Vector3(4.41, 1.56, 0.9), Vector3(0.016, 0.082, 2.04), RED)
	_sign("ul. Sportowa", Vector3(4.39, 1.87, 0.9), 0.0035, -PI / 2)
	_box(Vector3(5.62, 1.84, -9.93), Vector3(2.0, 1.05, 0.075), NAVY)
	for i in 3:
		for side in [-1, 1]:
			_box(Vector3(5.05 + i * 0.54, 1.84 + side * 0.16, -9.88),
					Vector3(0.19, 0.47, 0.05), ORANGE, Vector3(0, 0, side * 0.68))


func _sidewalk() -> void:
	_solid(Vector3(0, -0.25, 0.5), Vector3(9, 0.5, 21), Color("343f54"))
	_solid(Vector3(0, 0.09, -4.5), Vector3(9, CURB, 11), STEEL)
	_solid(Vector3(12.25, -0.16, -6.5), Vector3(15.5, 0.68, 7), STEEL)
	for row in 11:
		for col in (25 if row < 7 else 9):
			var x := -4.0 + col
			if col == 24:
				x -= 0.25
			var slab := Color("697389").darkened(_rng.randf_range(0.0, 0.11))
			_box(Vector3(x, CURB - 0.011, -9.5 + row), Vector3(0.486 if col == 24 else 0.986, 0.025, 0.986), slab)
	for i in 9:
		_box(Vector3(i - 4, 0.09, 0.95), Vector3(0.984, 0.186, 0.12), CREAM if i % 2 == 0 else ORANGE)
	for side in [-1, 1]:
		_box(Vector3(3.55 * side, 0, 6), Vector3(0.09, 0.007, 10), Color("bfb3a1"))
		for i in 5:
			_box(Vector3(side * 3.92, 0, i * 2 + 2), Vector3(0.64, 0.007, 0.08), Color("bfb3a1"))
	for i in 16:
		_box(Vector3(-3.2, 0, 1.5 + i * 0.048), Vector3(0.38, 0.01, 0.024), NAVY)


func _shop() -> void:
	_solid(Vector3(0, 2.05, -11), Vector3(9, 4.1, 2), Color("c37c55"))
	_box(Vector3(0, 4.1, -10.8), Vector3(9.3, 0.2, 2.7), NAVY)
	_solid(Vector3(0, 3.48, -9.89), Vector3(8.65, 1.0, 0.22), RED)
	_box(Vector3(0, 3.48, -9.77), Vector3(8.46, 0.87, 0.04), Color("8c203e"))
	_sign("WARZYWNIAK", Vector3(0, 3.46, -9.72), 0.012, 0)
	for side in [-1, 1]:
		for i in 3:
			_box(Vector3(3.79 * side, 3.22 + 0.23 * i, -9.73), Vector3(0.37, 0.065, 0.04), ORANGE)
		var x: float = 2.57 * side
		_solid(Vector3(x, 1.67, -9.93), Vector3(3.22, 1.94, 0.14), BLUE)
		_box(Vector3(x, 1.67, -9.85), Vector3(3.04, 1.75, 0.04), Color("ffb856"))
		for i in 4:
			_box(Vector3(x + i - 1.5, 1.65, -9.81), Vector3(0.055, 1.8, 0.045), NAVY)
		for y in [1.12, 1.52, 2.22]:
			_box(Vector3(x, y, -9.81), Vector3(3.08, 0.075, 0.05), NAVY)
		_light(Vector3(x, 2.37, -8.9), Color("ff9443"), 3.2, 4)
	_solid(Vector3(0, 1.37, -9.92), Vector3(1.54, 2.4, 0.16), BLUE)
	_box(Vector3(0, 1.66, -9.81), Vector3(1.29, 1.58, 0.08), NAVY)
	_sign("ZAMKNIĘTE", Vector3(0, 1.61, -9.74), 0.0026, 0)
	_box(Vector3(0.59, 1.29, -9.75), Vector3(0.064, 0.35, 0.1), CREAM)
	_collision(Vector3(0, 2.79, -9.57), Vector3(8.8, 0.39, 0.92))
	for i in 22:
		var color := RED if i % 2 else CREAM
		_box(Vector3(-4.2 + i * 0.4, 2.83, -9.57), Vector3(0.4, 0.12, 0.95), color, Vector3(0.25, 0, 0))
		_box(Vector3(-4.2 + i * 0.4, 2.62, -9.13), Vector3(0.4, 0.22, 0.055), color)


func _fences() -> void:
	for wall in [
		[Vector3(-4.68, 1.3, 0.5), Vector3(0.36, 2.6, 21)],
		[Vector3(4.68, 1.3, 4), Vector3(0.36, 2.6, 14)],
		[Vector3(12.25, 1.3, -2.82), Vector3(15.5, 2.6, 0.36)],
		[Vector3(12.25, 1.3, -10.18), Vector3(15.5, 2.6, 0.36)],
		[Vector3(20.18, 1.3, -6.5), Vector3(0.36, 2.6, 7)],
		[Vector3(0, 1.3, 11.18), Vector3(9, 2.6, 0.36)],
	]:
		var center: Vector3 = wall[0]
		var size: Vector3 = wall[1]
		var along := Vector3.RIGHT if size.x > size.z else Vector3.BACK
		var length := size.dot(along)
		_solid(center, size, Color("7887a1"))
		_box(center + Vector3.DOWN * 0.78, size * Vector3(1, 0.4, 1) + Vector3(0.02, 0, 0.02), BLUE)
		_box(center + Vector3.UP * 1.3, size * Vector3(1, 0.06, 1) + Vector3(0.08, 0, 0.08), STEEL)
		for i in ceili(length / 2.5):
			var point := center + along * (i * 2.5 + 0.15 - length / 2.0)
			_box(point, Vector3(0.43, 2.76, 0.43), STEEL)
			for j in 3:
				_box(point + along * 1.23 + Vector3.UP * (0.03 + j * 0.45),
						along * 2.24 + Vector3(0.37, 0.025, 0.37), STEEL)
	_sign("ŻELAZOGRÓD", Vector3(0, 1.79, 10.93), 0.011, PI)
	_sign("01", Vector3(19.92, 1.72, -6.5), 0.023, -PI / 2)


func _gate() -> void:
	for side in [-1, 1]:
		# Two open metal doors on the far side of the passage.
		var leaf := Vector3(9.76, 1.38, -6.5 + side * 1.045)
		_solid(leaf, Vector3(1, 2.4, 0.1), BLUE)
		for i in 3:
			_box(leaf + Vector3.UP * (i - 1), Vector3(0.96, 0.09, 0.14), STEEL)
		_box(leaf + Vector3(0.35, 0, 0), Vector3(0.07, 0.32, 0.2), CREAM)
		_solid(Vector3(9, 1.6, -6.5 + side * 2.25), Vector3(0.5, 3.2, 2.5), Color("a64f43"))
		_box(Vector3(9, 1.4, -6.5 + side * 1.06), Vector3(0.54, 2.45, 0.15), NAVY)
		for i in 4:
			_box(Vector3(9, 0.45 + i * 0.58, -6.5 + side * 1.12), Vector3(0.56, 0.28, 0.15), ORANGE)
	_solid(Vector3(9, 2.94, -6.5), Vector3(0.5, 0.72, 2.0), NAVY)
	_sign("BRAMA", Vector3(8.71, 2.93, -6.5), 0.0058, -PI / 2)
	_sign("POWRÓT", Vector3(9.29, 2.93, -6.5), 0.005, PI / 2)
	_light(Vector3(8, 2.45, -6.5), Color("ffab55"), 2, 4)
	_light(Vector3(10, 2.45, -6.5), Color("ffab55"), 2, 4)


func _crate(x: float, z: float, count: int, fruit: int) -> void:
	var y := CURB if z < 1 else 0.0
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


func _sign(text: String, at: Vector3, scale: float, yaw: float) -> void:
	var label := Label3D.new()
	label.position = at
	label.rotation.y = yaw
	label.text = text
	label.font_size = 82
	label.pixel_size = scale
	label.modulate = CREAM
	label.outline_modulate = NAVY
	label.outline_size = 8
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


func _batch(mesh: Mesh, transforms: Array[Transform3D], colors: Array[Color]) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.82
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.use_colors = true
	batch.instance_count = transforms.size()
	for i in transforms.size():
		batch.set_instance_transform(i, transforms[i])
		batch.set_instance_color(i, colors[i])
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = batch
	instance.material_override = material
	add_child(instance)
