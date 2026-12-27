extends Node3D
## Temporary articulated figure. Local forward is -Z and the origin is at the soles.
## Combat poses are layered over the walk cycle, so an attack can start from a run.

signal stepped(speed: float)

const Model := preload("res://player/visual/gienia_mesh.gd")
const SPRINT := 6.0
const LEG_LENGTH := 2.0 * Model.LEG_SEGMENT_MM / 1000.0
const ANKLE_HEIGHT := 0.096

var outfit := &"tracksuit"
## A dodge backwards is a back flip.
var flip_back := false
var _body := Node3D.new()
var _grips: Array[Node3D] = []
var _weapons := {}
var _held := &""
var _blow := {}
var _blow_phase := 0
var _blow_time := 0.0
var _guarding := false
var _guard := 0.0
var _flinch := 0.0
var _fall := 0.0
var _roll := -1.0
var _reach := 0.0
var _hips: Node3D
var _chest: Node3D
var _head: Node3D
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _phase := 0.0
var _breath := 0.0
var _motion := 0.0


func _ready() -> void:
	add_child(_body)
	_build(_model())
	update_motion(0.0, 0.0)


func _model() -> Model:
	var model := Model.new()
	model.dress(outfit)
	return model


func _build(model: Model) -> void:
	_hips = model.hips(_body)
	_chest = model.jacket(_hips)
	_head = model.head(_chest)
	_arms.clear()
	_legs.clear()
	_grips.clear()
	for side in [-1, 1]:
		_arms.append(model.arm(_chest, side))
		_legs.append(model.leg(_hips, side))
		var grip := Node3D.new()
		grip.position = Vector3(0, -0.27, -0.03)
		_arms[-1].get_node("Elbow").add_child(grip)
		_grips.append(grip)
	_weapons = model.weapons(_body)
	hold(_held)


## Swap the whole figure, for instance from the shop apron to the tracksuit.
func wear(clothes: StringName) -> void:
	outfit = clothes
	for part in _body.get_children():
		_body.remove_child(part)
		part.queue_free()
	_build(_model())
	update_motion(0.0, 0.0)


## The other weapon hangs from her left hand. An empty name puts both away.
func hold(weapon: StringName) -> void:
	_held = weapon
	for kind in _weapons:
		_weapons[kind].visible = weapon != &""


func strike(spec: Dictionary, phase: int, t: float) -> void:
	_blow = spec
	_blow_phase = phase
	_blow_time = t


func relax() -> void:
	_blow = {}
	_roll = -1.0
	_fall = 0.0


func guard(raised: bool) -> void:
	_guarding = raised


func flinch(strength: float) -> void:
	_flinch = strength


## Zero stands, one lies on her back.
func fall(amount: float) -> void:
	_fall = clampf(amount, -1.0, 1.0)


func somersault(t: float) -> void:
	_roll = clampf(t, 0.0, 1.0)


func weapon_segment() -> PackedVector3Array:
	var node: Node3D = _weapons[_held]
	return [node.global_position, node.global_transform * Vector3(0, -Model.WEAPON_LENGTH[_held], 0)]


## The hand that strikes.
func fist() -> Vector3:
	return _grips[1].global_position


func update_motion(speed: float, delta: float) -> void:
	_motion = move_toward(_motion, clampf(speed, 0.0, SPRINT), delta * 36.0)
	var stride := minf(1.0, _motion / 1.7)
	var pace := _motion / SPRINT
	_breath += delta * 2.7
	# Fractions of one gait cycle. Shift contact toward the middle of each
	# half-cycle as Gienia speeds up; shorten the reach for small stick inputs.
	var cadence := 1.08 + 1.35 * pace
	var stance := minf(0.5, 0.60 * cadence / maxf(1.7, _motion))
	var before := _phase
	_phase = fmod(_phase + delta * cadence, 1.0)
	if stride > 0.5 and int(before * 2.0) != int(_phase * 2.0):
		stepped.emit(_motion)
	var swing := sin(TAU * _phase) * stride
	var contact := minf(absf(swing) / sin(PI * stance), stride)
	_hips.position.y = 0.78 - 0.025 * stride - 0.05 * contact * contact
	_chest.position.y = sin(_breath) * 0.006 * (1.0 - stride)
	_chest.rotation.x = -0.035 - 0.24 * pace
	_chest.rotation.y = -0.18 * swing
	_chest.rotation.z = 0.0
	_head.rotation.x = -0.8 * _chest.rotation.x
	_head.rotation.y = -0.7 * _chest.rotation.y

	for i in 2:
		var side := 2 * i - 1
		var cycle := fmod(_phase + 0.5 * (stance + i), 1.0)
		_step(_legs[i], cycle, stance, cadence, stride, pace)
		_arms[i].rotation.z = side * (0.13 + 0.04 * pace)
		_arms[i].rotation.x = -0.14 - 0.46 * pace - side * swing * (0.23 + 0.62 * pace)
		_arms[i].get_node("Elbow").rotation.x = 0.32 + 1.06 * pace
	_pose(delta)


func _pose(delta: float) -> void:
	_body.transform = Transform3D.IDENTITY
	_guard = move_toward(_guard, 1.0 if _guarding else 0.0, delta * 10.0)
	_flinch = move_toward(_flinch, 0.0, delta * 3.6)
	_reach = 0.0
	if _guard > 0.0:
		_chest.rotation.x -= 0.16 * _guard
		_hips.position.y -= 0.03 * _guard
		_aim(1, Vector2(0.55, 0.06), 1.75, _guard)
		_aim(0, Vector2(-0.42, -0.2), 1.9, _guard)
	if not _blow.is_empty():
		_swing()
	if _flinch > 0.0:
		_chest.rotation.x += 0.5 * _flinch
		_chest.rotation.y += 0.3 * _flinch
		_head.rotation.x += 0.3 * _flinch
	if _roll >= 0.0:
		_tumble()
	if _fall != 0.0:
		_lie()
	_carry()


# Aim an arm in chest space and blend it over the walk.
func _aim(index: int, at: Vector2, elbow: float, weight: float) -> void:
	var arm := _arms[index]
	var wanted := Basis(Vector3.UP, at.x) * Basis(Vector3.RIGHT, PI / 2.0 + at.y)
	arm.basis = arm.basis.orthonormalized().slerp(wanted, weight)
	var joint: Node3D = arm.get_node("Elbow")
	joint.rotation.x = lerpf(joint.rotation.x, elbow, weight)


func _swing() -> void:
	var sweep := 0.0
	var weight := 1.0
	match _blow_phase:
		0:
			weight = ease(_blow_time, 0.45)
		1:
			sweep = _blow_time
		2:
			sweep = 1.0
			weight = 1.0 - smoothstep(0.3, 1.0, _blow_time)
	var from: Vector2 = _blow.from
	var to: Vector2 = _blow.to
	var twist: float = _blow.get("twist", 0.0)
	_chest.rotation.y += lerpf(-twist, twist * 0.75, sweep) * weight
	_head.rotation.y -= lerpf(-twist, twist * 0.75, sweep) * weight * 0.8
	_chest.rotation.x -= _blow.get("bend", 0.0) * sweep * weight
	_hips.position.y -= 0.035 * weight
	var folded: float = 2.1 if _blow.has("thrust") else _blow.get("folded", 0.75)
	_aim(1, from.lerp(to, sweep), lerpf(folded, 0.06, minf(1.0, sweep * 2.2)), weight)
	_aim(0, Vector2(-0.25 - 0.5 * sweep, -0.75), 1.5, weight * 0.8)
	if _blow.has("spin"):
		var turned := 0.45 * weight if _blow_phase == 0 else lerpf(0.45, 1.0, sweep)
		_body.rotation.y = TAU * turned if _blow_phase < 2 else 0.0
	_reach = weight


# Gienia tucks and turns over around her own middle.
func _tumble() -> void:
	var tuck := sin(PI * _roll)
	var turn := TAU * smoothstep(0.0, 1.0, _roll) * (1.0 if flip_back else -1.0)
	var middle := Vector3(0, 0.62, 0)
	var spin := Basis(Vector3.RIGHT, turn)
	_body.transform = Transform3D(spin, middle - spin * middle + Vector3.UP * (0.3 if flip_back else -0.08) * tuck)
	_chest.rotation.x -= 0.75 * tuck
	for i in 2:
		_legs[i].rotation.x = lerpf(_legs[i].rotation.x, 1.7, tuck)
		_legs[i].get_node("Knee").rotation.x = lerpf(_legs[i].get_node("Knee").rotation.x, -2.1, tuck)
		_aim(i, Vector2(0.2 if i else -0.2, -0.5), 1.3, tuck)


func _lie() -> void:
	var amount := absf(_fall)
	# A small bounce as she lands.
	var tilt := amount * amount * (PI / 2.0 - 0.05) - 0.12 * sin(PI * clampf(amount * 2.0 - 1.0, 0.0, 1.0))
	_body.transform = Transform3D(Basis(Vector3.RIGHT, tilt * signf(_fall)), Vector3.UP * 0.17 * amount)
	_chest.rotation.x *= 1.0 - amount
	for i in 2:
		_aim(i, Vector2(0.9 if i == 0 else -0.9, 0.4), 0.5, amount)
		_legs[i].rotation.x = lerpf(_legs[i].rotation.x, 0.35 + 0.3 * i, amount)
		_legs[i].get_node("Knee").rotation.x = lerpf(_legs[i].get_node("Knee").rotation.x, -0.7, amount)


# At rest a weapon hangs straight down. In a swing it lines up with the forearm.
func _carry() -> void:
	if _held == &"" or not is_inside_tree():
		return
	var upright := Basis(Vector3.UP, global_rotation.y) * Basis(Vector3.RIGHT, -0.08)
	for kind in _weapons:
		var active: bool = kind == _held
		var grip := _grips[1 if active else 0]
		var follow := _reach if active else 0.0
		follow = maxf(follow, maxf(absf(_fall), 1.0 if _roll >= 0.0 else 0.0))
		var turned := upright.slerp(grip.global_basis.orthonormalized(), clampf(follow * 1.6, 0.0, 1.0))
		var slide: float = lerpf(Model.CARRY[kind], Model.EXTEND[kind], follow)
		_weapons[kind].global_transform = Transform3D(turned.scaled(global_basis.get_scale()),
				grip.global_position + turned.y * slide)


func _step(leg: Node3D, cycle: float, stance: float, cadence: float,
		stride: float, pace: float) -> void:
	# Plant the sole at ground level, moving it back at exactly the player's
	# speed during contact. Lift the foot and swing it forwards on recovery.
	var reach := 0.5 * stance * _motion / cadence
	var forward := reach - cycle * _motion / cadence
	var lift := 0.0
	var pitch := 0.0
	if cycle > stance:
		var t := inverse_lerp(stance, 1.0, cycle)
		forward = -reach * cos(PI * t)
		lift = stride * sin(PI * t) * (0.03 + 0.23 * pace)
		pitch = -lift * (1.0 - t) * 4.0
	var down := _hips.position.y - ANKLE_HEIGHT - lift
	var extension := Vector2(forward, down).length() / LEG_LENGTH
	var knee := 2.0 * acos(minf(1.0, extension))
	var thigh := atan2(forward, down) + knee * 0.5
	leg.rotation.x = thigh
	leg.get_node("Knee").rotation.x = -knee
	leg.get_node("Knee/Ankle").rotation.x = knee - thigh + pitch
