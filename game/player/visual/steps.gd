extends MeshInstance3D
## A ring on the ground shows how far Gienia's steps carry. Felt under the trainers
## hushes a calm step, but not a sprint.

const TINT := Color("8fe8ff")

var _player: CharacterBody3D
var _soles := false
var _radius := 0.0


## How far away a step can be heard, in metres.
static func reach(speed: float, soles: bool) -> float:
	if speed < 0.4:
		return 0.0
	if speed < 2.2:
		return 1.3 if soles else 5.6
	if speed < 4.4:
		return 3.2 if soles else 7.5
	return 11.0


func _init(player: CharacterBody3D, soles: bool) -> void:
	_player = player
	_soles = soles
	mesh = _ring()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layers = 2
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.vertex_color_use_as_albedo = true
	paint.albedo_color = TINT
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = paint


func _ring() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		var way := [Vector3.RIGHT.rotated(Vector3.UP, TAU * i / 64.0), Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + 1) / 64.0)]
		# A sharp edge that fades towards the middle.
		for corner in [[0, 1.0, 0.75], [1, 1.0, 0.75], [1, 0.72, 0.0], [0, 1.0, 0.75], [1, 0.72, 0.0], [0, 0.72, 0.0]]:
			tool.set_color(Color(1, 1, 1, corner[2]))
			tool.add_vertex(way[corner[0]] * corner[1])
	return tool.commit()


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_player):
		return
	var speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	_radius = lerpf(_radius, reach(speed, _soles), 1.0 - exp(-delta * 9.0))
	visible = _radius > 0.15
	global_position = _player.global_position + Vector3.UP * 0.05
	scale = Vector3(maxf(_radius, 0.01), 1, maxf(_radius, 0.01))
