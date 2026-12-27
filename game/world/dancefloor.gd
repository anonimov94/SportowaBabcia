extends Node3D
## Five lit strips on the asphalt. A strip that is about to boom blinks first, then the
## bass throws everyone on it into the air, friend or foe.

const Sound := preload("res://core/sound.gd")
const COLORS := [Color("ff3f9a"), Color("ffd23f"), Color("45e0ff"), Color("9a5cff"), Color("5cff8f")]
const WIDTH := 3.0
const NORTH := -7.6
const SOUTH := 6.4
const HOT := 0.35
const DARK := Color("2b2a44")

signal shook

var player: CharacterBody3D
var squad: Node
var clock: Node
var damage_scale := 1.0

var _paint: Array[StandardMaterial3D] = []
## Seconds until each strip booms, INF when it is quiet.
var _fuse: Array[float] = []
var _hot: Array[float] = []


func _ready() -> void:
	for i in COLORS.size():
		var plate := MeshInstance3D.new()
		plate.mesh = BoxMesh.new()
		plate.mesh.size = Vector3(WIDTH - 0.14, 0.03, SOUTH - NORTH)
		plate.position = Vector3(middle(i), 0.02, (NORTH + SOUTH) / 2)
		plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.albedo_color = DARK
		plate.material_override = paint
		add_child(plate)
		_paint.append(paint)
		_fuse.append(INF)
		_hot.append(0.0)


static func middle(strip: int) -> float:
	return (strip - 2) * WIDTH


## The strip under this point, or -1.
static func strip_at(point: Vector3) -> int:
	if point.z < NORTH or point.z > SOUTH:
		return -1
	var strip := floori(point.x / WIDTH + 2.5)
	return strip if strip >= 0 and strip < COLORS.size() else -1


func call_out(strips: Array, lead: float) -> void:
	for strip: int in strips:
		if _fuse[strip] == INF:
			_fuse[strip] = lead


func quiet() -> void:
	for i in _fuse.size():
		_fuse[i] = INF


func warned(strip: int) -> bool:
	return _fuse[strip] < INF


func _physics_process(delta: float) -> void:
	var loud := false
	for i in _fuse.size():
		_hot[i] = maxf(0.0, _hot[i] - delta)
		if _fuse[i] < INF:
			_fuse[i] -= delta
			if _fuse[i] <= 0.0:
				_fuse[i] = INF
				_hot[i] = HOT
				loud = true
				_shake(i)
		var tint: Color = COLORS[i]
		var glow: float = 0.1 + 0.08 * (clock.pulse() if clock else 0.0)
		if _hot[i] > 0.0:
			glow = 1.0
		elif _fuse[i] < INF:
			# Four blinks a second at most, so it stays easy on the eyes.
			glow = 0.3 + 0.35 * absf(sin(_fuse[i] * PI / 0.3))
		_paint[i].albedo_color = DARK.lerp(tint, glow)
	if loud:
		Sound.play(&"boom", null, -7)


func _shake(strip: int) -> void:
	var from := Vector3(middle(strip), 0, NORTH - 1.0)
	if player and strip_at(player.global_position) == strip:
		var result: StringName = player.take_hit({"damage": 11.0 * damage_scale, "push": 3.0, "from": from, "unblockable": true, "splash": true})
		if result == &"hit":
			shook.emit()
	for foe in squad.members if squad else []:
		if foe.health > 0.0 and foe.awake and not foe.data.has("anchored") and strip_at(foe.global_position) == strip:
			foe.take_hit({"damage": 6.0, "push": 1.5, "from": from, "heavy": true})
