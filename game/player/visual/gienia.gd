extends Node3D
## Temporary articulated figure. Local forward is -Z and the origin is at the soles.

const Model := preload("res://player/visual/gienia_mesh.gd")
const SPRINT := 6.0
const LEG_LENGTH := 2.0 * Model.LEG_SEGMENT_MM / 1000.0
const ANKLE_HEIGHT := 0.096

var _hips: Node3D
var _chest: Node3D
var _head: Node3D
var _arms: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _phase := 0.0
var _breath := 0.0
var _motion := 0.0


func _ready() -> void:
	var model := Model.new()
	_hips = model.hips(self)
	_chest = model.jacket(_hips)
	_head = model.head(_chest)
	for side in [-1, 1]:
		_arms.append(model.arm(_chest, side))
		_legs.append(model.leg(_hips, side))
	update_motion(0.0, 0.0)


func update_motion(speed: float, delta: float) -> void:
	_motion = move_toward(_motion, clampf(speed, 0.0, SPRINT), delta * 36.0)
	var stride := minf(1.0, _motion / 1.7)
	var pace := _motion / SPRINT
	_breath += delta * 2.7
	# Fractions of one gait cycle. Shift contact toward the middle of each
	# half-cycle as Gienia speeds up; shorten the reach for small stick inputs.
	var cadence := 1.08 + 1.35 * pace
	var stance := minf(0.5, 0.60 * cadence / maxf(1.7, _motion))
	_phase = fmod(_phase + delta * cadence, 1.0)
	var swing := sin(TAU * _phase) * stride
	var contact := minf(absf(swing) / sin(PI * stance), stride)
	_hips.position.y = 0.78 - 0.025 * stride - 0.05 * contact * contact
	_chest.position.y = sin(_breath) * 0.006 * (1.0 - stride)
	_chest.rotation.x = -0.035 - 0.24 * pace
	_chest.rotation.y = -0.18 * swing
	_head.rotation.x = -0.8 * _chest.rotation.x
	_head.rotation.y = -0.7 * _chest.rotation.y

	for i in 2:
		var side := 2 * i - 1
		var cycle := fmod(_phase + 0.5 * (stance + i), 1.0)
		_step(_legs[i], cycle, stance, cadence, stride, pace)
		_arms[i].rotation.z = side * (0.13 + 0.04 * pace)
		_arms[i].rotation.x = -0.14 - 0.46 * pace - side * swing * (0.23 + 0.62 * pace)
		_arms[i].get_node("Elbow").rotation.x = 0.32 + 1.06 * pace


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
