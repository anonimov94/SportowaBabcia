extends Node3D

const TRIM := Color("364262")
const GLASS := Color("243558")
const LIT_WINDOWS := [Color("ffcc88"), Color("ffc49d"), Color("ffe4ac")]

var _rng := RandomNumberGenerator.new()
var _boxes: Array[Transform3D] = []
var _colors: Array[Color] = []


func _ready() -> void:
	_rng.seed = 73
	_block(Vector3(-16, 0, -28), 0.25, 6, 4, Color("8990af"))
	_block(Vector3(-2, 0, -52), -0.12, 6, 5, Color("757ba2"))
	_block(Vector3(27, 0, -33), -0.36, 7, 5, Color("8784a6"))
	_chimney(Vector3(14, 0, -56))
	_block(Vector3(42, 0, 3), -1.6, 8, 6, Color("737ea2"))
	_block(Vector3(-28, 0, 4), 1.4, 8, 5, Color("7988a4"))
	_block(Vector3(-5, 0, 34), 3.4, 6, 4, Color("8982a3"))
	_block(Vector3(23, 0, 43), 2.9, 7, 6, Color("707ba0"))


# The origin is at the foot of the facade. Batch concrete and lit panes separately.
func _block(origin: Vector3, yaw: float, columns: int, floors: int, paint: Color) -> void:
	var facade := Transform3D(Basis(Vector3.UP, yaw), origin)
	var width := columns * 3.5
	var height := floors * 2.8
	var lit: Array[Vector3] = []
	_box(Vector3(0, height / 2, -4.5), Vector3(width, height, 9), paint)
	_box(Vector3(0, height, -4.5), Vector3(width + 0.4, 0.36, 9.4), TRIM)
	_box(Vector3(-3, height + 0.6, -3), Vector3(3.6, 1.2, 4), paint.darkened(0.18))
	_box(Vector3(4, height + 1.5, -2), Vector3(0.08, 3, 0.08), TRIM)
	for i in 3:
		_box(Vector3(4, height + 2.8 - i * 0.32, -2), Vector3(1.7 - i * 0.3, 0.07, 0.07), TRIM)
	for col in columns:
		var x := (col + 0.5) * 3.5 - width / 2
		var balcony := col == 1 or col == columns - 2
		if balcony:
			_box(Vector3(x, height / 2, 0), Vector3(3.2, height, 0.1), TRIM)
		for floor_index in floors:
			var y := 1.55 + floor_index * 2.8
			_box(Vector3(x, y, 0.08), Vector3(2.1, 1.56, 0.12), GLASS)
			if _rng.randf() < 0.34:
				lit.append(Vector3(x, y, 0.18))
				_box(Vector3(x - 0.34, y, 0.24), Vector3(0.08, 1.5, 0.06), TRIM)
			if balcony:
				_box(Vector3(x, y - 1.4, 0.65), Vector3(3.3, 0.16, 1.3), TRIM)
				_box(Vector3(x, y - 0.88, 1.22), Vector3(3.2, 0.92, 0.16), paint.lightened(0.16))
				_box(Vector3(x, y - 0.34, 1.22), Vector3(3.2, 0.14, 0.16), TRIM)
	_batch(facade, false)
	for pane in lit:
		_box(pane, Vector3(1.94, 1.4, 0.04), LIT_WINDOWS[_rng.randi_range(0, 2)])
	_batch(facade, true)


func _box(center: Vector3, size: Vector3, color: Color) -> void:
	_boxes.append(Transform3D(Basis.from_scale(size), center))
	_colors.append(color)


func _batch(placement: Transform3D, unshaded: bool) -> void:
	if _boxes.is_empty():
		return
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	if unshaded:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = BoxMesh.new()
	batch.instance_count = _boxes.size()
	for i in _boxes.size():
		batch.set_instance_transform(i, _boxes[i])
		batch.set_instance_color(i, _colors[i])
	var instance := MultiMeshInstance3D.new()
	instance.transform = placement
	instance.multimesh = batch
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	_boxes.clear()
	_colors.clear()


func _chimney(origin: Vector3) -> void:
	for band in 7:
		var section := CylinderMesh.new()
		section.radial_segments = 12
		section.rings = 0
		section.height = 3.0
		section.bottom_radius = 1.6 - band * 0.12
		section.top_radius = section.bottom_radius - 0.12
		section.cap_top = band == 6
		section.cap_bottom = false
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color("c34c5b") if band % 2 == 0 else Color("ccc6ca")
		section.material = paint
		var stack := MeshInstance3D.new()
		stack.mesh = section
		stack.position = origin + Vector3.UP * (band * 3.0 + 1.5)
		stack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(stack)
	_box(Vector3(0, 21.3, 0), Vector3(0.18, 0.6, 0.18), TRIM)
	_batch(Transform3D(Basis.IDENTITY, origin), false)
	_box(Vector3(0, 21.8, 0), Vector3.ONE * 0.4, Color("ff4236"))
	_batch(Transform3D(Basis.IDENTITY, origin), true)
