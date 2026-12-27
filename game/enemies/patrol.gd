extends Node3D
## Guards on the second evening. Each of them looks along his torch and listens for steps.
## One walks his round. Doubt grows while he sees or hears Gienia, and he stops to look
## before he raises the alarm.

const Steps := preload("res://player/visual/steps.gd")
const PACE := 1.25
const PAUSE := 4.0
const SIGHT := 8.0
const HALF_VIEW := 0.8
## A wall between them swallows more than half of the noise.
const MUFFLED := 0.4
const TIME_TO_SEE := 0.5
const TIME_TO_HEAR := 0.6
const CALM := Color("ffd98a")
const ALARM := Color("ff4a3d")

## The one who walks. `leg` is the corner he is heading for.
var guard: CharacterBody3D
var leg := 1
## A crate that Gienia may be under, see world/crate.gd.
var cover: Node3D
## Tells whether something louder than steps is going on.
var noise := Callable()

var _squad: Node
var _player: CharacterBody3D
var _route: Array[Vector3] = []
var _soles := false
var _rest := 0.0
var _doubt := {}
var _marks := {}
var _torches := {}


func _init(squad: Node, player: CharacterBody3D, route: Array[Vector3], soles: bool) -> void:
	_squad = squad
	_player = player
	_route = route
	_soles = soles
	squad.watching = false


func _ready() -> void:
	guard = _squad.members[0]
	guard.beat = _walk_round
	for foe: Node3D in _squad.members:
		_doubt[foe] = 0.0
		var mark := Label3D.new()
		mark.text = "?"
		mark.font_size = 150
		mark.pixel_size = 0.0036
		mark.outline_size = 34
		mark.outline_modulate = Color("11162e")
		mark.modulate = CALM
		mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		mark.no_depth_test = true
		mark.position.y = 2.02 * foe.data.size + 0.22
		mark.visible = false
		foe.add_child(mark)
		_marks[foe] = mark
		var torch := _torch()
		foe.figure.add_child(torch)
		# The figure is scaled to its size, the light is not.
		torch.scale = Vector3.ONE / foe.data.size
		_torches[foe] = torch


## A pool of light on the ground marks what he sees.
func _torch() -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 16:
		for corner in [[0.0, 0.0, 0.7], [i, 1.0, 0.34], [i + 1, 1.0, 0.34]]:
			tool.set_color(Color(1, 1, 1, corner[2]))
			tool.add_vertex(Vector3.FORWARD.rotated(Vector3.UP, lerpf(-HALF_VIEW, HALF_VIEW, corner[0] / 16.0)) * SIGHT * corner[1] + Vector3.UP * 0.045)
	var torch := MeshInstance3D.new()
	torch.mesh = tool.commit()
	torch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	torch.layers = 2
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.vertex_color_use_as_albedo = true
	paint.albedo_color = Color(CALM, 0.8)
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	torch.material_override = paint
	return torch


func _physics_process(delta: float) -> void:
	if _squad.alerted:
		for foe in _marks:
			if is_instance_valid(foe):
				_marks[foe].queue_free()
				_torches[foe].queue_free()
		_marks.clear()
		_torches.clear()
		set_physics_process(false)
		return
	for foe: Node3D in _squad.members:
		var gain := 0.0
		if sees(foe):
			gain = 1.0 / TIME_TO_SEE
		if hears(foe):
			gain = maxf(gain, 1.0 / TIME_TO_HEAR)
		_doubt[foe] = clampf(_doubt[foe] + (gain if gain > 0.0 else -0.6) * delta, 0.0, 1.0)
		var doubt: float = _doubt[foe]
		_marks[foe].visible = doubt > 0.05
		_marks[foe].modulate = CALM.lerp(ALARM, doubt)
		_marks[foe].scale = Vector3.ONE * (0.6 + 0.8 * doubt)
		_torches[foe].material_override.albedo_color = Color(CALM.lerp(ALARM, doubt), 0.8)
		if doubt >= 1.0:
			_squad.alert()
			return


func _offset(foe: Node3D) -> Vector3:
	return (_player.global_position - foe.global_position) * Vector3(1, 0, 1)


func sees(foe: Node3D) -> bool:
	return lights(foe) and not (cover and cover.hides(foe.global_position))


## His torch reaches her, whatever she looks like.
func lights(foe: Node3D) -> bool:
	var offset := _offset(foe)
	var ahead: Vector3 = -foe.figure.global_basis.z
	return offset.length() < SIGHT and ahead.angle_to(offset) < HALF_VIEW and not _wall_between(foe)


func hears(foe: Node3D) -> bool:
	if noise.is_valid() and noise.call():
		return false
	var speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	var reach: float = Steps.reach(speed, _soles)
	var distance := _offset(foe).length()
	return distance < reach and (distance < reach * MUFFLED or not _wall_between(foe))


func _wall_between(foe: Node3D) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(foe.global_position + Vector3.UP * 1.5, _player.global_position + Vector3.UP * 1.25, 1)
	return not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


## Corner to corner. At every other one he stops for a while and looks where he goes next.
func _walk_round(delta: float) -> Vector3:
	if _doubt[guard] > 0.2:
		guard._face(_offset(guard), delta * 3.0)
		return Vector3.ZERO
	var way := (_route[leg] - guard.global_position) * Vector3(1, 0, 1)
	if _rest > 0.0:
		_rest -= delta
		guard._face(way, delta * 2.5)
		return Vector3.ZERO
	if way.length() < 0.35:
		if leg % 2 == 1:
			_rest = PAUSE
		leg = (leg + 1) % _route.size()
		return Vector3.ZERO
	guard._face(way, delta * 4.0)
	return guard._travel(_route[leg], PACE, delta)
