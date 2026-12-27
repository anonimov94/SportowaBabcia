extends Node3D
## A neon sign: dark board, glowing frame, letters, a halo around it and light on whatever
## stands in front. A worn sign dips now and then, never faster than three times a second.

const BOARD := Color("121729")
const DIP := 0.12
## The cone fades towards its outline and its foot, so it has no visible edge.
const BEAM := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform vec4 tint : source_color;
void fragment() {
	float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = tint.rgb;
	ALPHA = tint.a * pow(facing, 2.2) * COLOR.r * COLOR.r;
}
"""

var _parts: Array[GeometryInstance3D] = []
var _labels: Array[Label3D] = []
var _lamp: OmniLight3D
var _energy := 0.0
var _worn := false
var _wait := 0.0
var _dips := 0
var _rng := RandomNumberGenerator.new()


## `lines` holds [text, height above the middle, letter size, tint].
static func create(parent: Node3D, at: Vector3, yaw: float, size: Vector2, tint: Color,
		lines: Array, energy := 2.0, worn := false) -> Node3D:
	var sign_board: Node3D = new()
	sign_board.position = at
	sign_board.rotation.y = yaw
	sign_board._worn = worn
	sign_board._energy = energy
	sign_board._build(size, tint, lines)
	parent.add_child(sign_board)
	return sign_board


func _build(size: Vector2, tint: Color, lines: Array) -> void:
	_rng.seed = hash(lines[0][0])
	_wait = _rng.randf_range(1.0, 3.0)
	var board := MeshInstance3D.new()
	board.mesh = BoxMesh.new()
	board.mesh.size = Vector3(size.x, size.y, 0.16)
	board.material_override = StandardMaterial3D.new()
	board.material_override.albedo_color = BOARD
	add_child(board)
	for side in [-1, 1]:
		_tube(Vector3(0, side * (size.y / 2 - 0.05), 0.1), Vector3(size.x - 0.1, 0.045, 0.045), tint)
		_tube(Vector3(side * (size.x / 2 - 0.05), 0, 0.1), Vector3(0.045, size.y - 0.1, 0.045), tint)
	for line in lines:
		var label := Label3D.new()
		label.text = line[0]
		label.position = Vector3(0, line[1], 0.1)
		label.font_size = 82
		label.pixel_size = line[2]
		label.modulate = line[3]
		label.outline_modulate = Color(line[3].darkened(0.62), 0.9)
		label.outline_size = 14
		_labels.append(label)
		add_child(label)
	var halo := glow(Vector2(size.x + 2.2, size.y + 2.0), Color(tint, 0.34))
	halo.position.z = 0.09
	_parts.append(halo)
	add_child(halo)
	_lamp = OmniLight3D.new()
	_lamp.position = Vector3(0, -0.2, 1.4)
	_lamp.light_color = tint
	_lamp.light_energy = _energy
	_lamp.omni_range = 8.0
	add_child(_lamp)


func _tube(at: Vector3, size: Vector3, tint: Color) -> void:
	var tube := MeshInstance3D.new()
	tube.mesh = BoxMesh.new()
	tube.mesh.size = size
	tube.position = at
	tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = tint.lightened(0.25)
	tube.material_override = paint
	_parts.append(tube)
	add_child(tube)


func _process(delta: float) -> void:
	if not _worn:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if _lamp.light_energy < _energy:
		_shine(1.0)
		_dips -= 1
		_wait = 0.3 if _dips > 0 else _rng.randf_range(2.5, 6.0)
	else:
		if _dips <= 0:
			_dips = _rng.randi_range(1, 3)
		_shine(0.25)
		_wait = DIP


func _shine(level: float) -> void:
	_lamp.light_energy = _energy * level
	for part in _parts:
		part.transparency = 0.75 * (1.0 - level)
	for label in _labels:
		label.transparency = 0.6 * (1.0 - level)


## A soft round patch of light on a flat quad.
static func glow(size: Vector2, tint: Color, flat := false) -> MeshInstance3D:
	var fade := Gradient.new()
	fade.offsets = [0.0, 0.35, 0.7, 1.0]
	fade.colors = [Color.WHITE, Color(1, 1, 1, 0.42), Color(1, 1, 1, 0.09), Color(1, 1, 1, 0)]
	var texture := GradientTexture2D.new()
	texture.gradient = fade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	var patch := MeshInstance3D.new()
	patch.mesh = QuadMesh.new()
	patch.mesh.size = size
	patch.material_override = shine(tint)
	patch.material_override.albedo_texture = texture
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if flat:
		patch.rotation.x = -PI / 2
	return patch


## Light added on top of the picture, for halos and beams.
static func shine(tint: Color) -> StandardMaterial3D:
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	paint.disable_receive_shadows = true
	paint.disable_fog = true
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.albedo_color = tint
	return paint


## The visible cone of dusty air under a street lamp.
static func beam(height: float, radius: float, tint: Color) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		for corner in [[i, 1], [i + 1, 1], [i + 1, 0], [i, 1], [i + 1, 0], [i, 0]]:
			var around := Vector3(cos(TAU * corner[0] / 24.0), 0, sin(TAU * corner[0] / 24.0))
			tool.set_color(Color.WHITE if corner[1] else Color.BLACK)
			tool.set_normal(around)
			tool.add_vertex(around * (0.16 if corner[1] else radius) + Vector3.DOWN * (0.0 if corner[1] else height))
	var cone := MeshInstance3D.new()
	cone.mesh = tool.commit()
	# The code must be in place before the material takes the shader, or it draws as plain grey.
	var shader := Shader.new()
	shader.code = BEAM
	var paint := ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter("tint", tint)
	cone.material_override = paint
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cone
