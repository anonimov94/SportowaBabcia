extends Node3D
## A garden sprinkler that throws one long jet. The nozzle turns first and the grass shows
## where the water will land, so there is time to step aside or to lure somebody in.

const Spot := preload("res://world/spot.gd")
const Sound := preload("res://core/sound.gd")
const TURN := 1.3
## Gienia only gives it a kick.
const KICK := 0.55
const SPRAY := 2.2
const REST := 5.0
const REACH := 9.5
## Seconds between two splashes against somebody who stays in the jet.
const PULSE := 0.3
const HALF := 0.75
const DROPS := 44
const WATER := Color("8fdcf2")

enum State { IDLE, TURNING, SPRAYING, RESTING, PARTY }

signal soaked

var state := State.IDLE
var clock := 0.0
var player: CharacterBody3D
var squad: Node
var damage_scale := 1.0
var spot: Marker3D

var _turn := TURN
var _pulse := 0.0
var _from := 0.0
var _to := 0.0
var _head := Node3D.new()
var _lane := MeshInstance3D.new()
var _paint := StandardMaterial3D.new()
var _drops := MultiMeshInstance3D.new()


static func create(parent: Node3D, at: Vector3, heading: float) -> Node3D:
	var sprinkler := new()
	sprinkler.position = at
	parent.add_child(sprinkler)
	sprinkler._head.rotation.y = heading
	return sprinkler


func _ready() -> void:
	add_child(_head)
	for part in [[Vector3(0, 0.3, 0), Vector3(0.1, 0.6, 0.1), Color("3f7d4e"), self], [Vector3(0, 0.04, 0), Vector3(0.5, 0.08, 0.5), Color("5b6a78"), self],
			[Vector3(0, 0.66, -0.12), Vector3(0.12, 0.12, 0.46), Color("e2b33c"), _head], [Vector3(0, 0.66, -0.38), Vector3(0.2, 0.2, 0.1), Color("ce2843"), _head]]:
		var bar := MeshInstance3D.new()
		bar.mesh = BoxMesh.new()
		bar.mesh.size = part[1]
		bar.position = part[0]
		var coat := StandardMaterial3D.new()
		coat.albedo_color = part[2]
		bar.material_override = coat
		part[3].add_child(bar)
	_lane.mesh = BoxMesh.new()
	_lane.mesh.size = Vector3(HALF * 2, 0.02, REACH)
	_lane.position = Vector3(0, 0.05, -REACH / 2)
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_lane.material_override = _paint
	_lane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lane.visible = false
	_head.add_child(_lane)
	var mesh := SphereMesh.new()
	mesh.radial_segments = 6
	mesh.rings = 3
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = mesh
	drops.instance_count = DROPS
	_drops.multimesh = drops
	_drops.custom_aabb = AABB(Vector3(-1, 0, -REACH), Vector3(2, 3, REACH))
	var wet := StandardMaterial3D.new()
	wet.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	wet.albedo_color = WATER
	_drops.material_override = wet
	_drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drops.visible = false
	_head.add_child(_drops)
	spot = Spot.create(self, "Kopnij zraszacz w stronę króla", Vector3.ZERO, 1.5)
	spot.in_fight = true


func ready_to_turn() -> bool:
	return state == State.IDLE


## Turns towards this point and sprays. Returns false while it is busy or empty.
func aim(point: Vector3, turn := TURN) -> bool:
	if state != State.IDLE:
		return false
	var way := point - global_position
	_from = _head.rotation.y
	_to = _from + wrapf(atan2(-way.x, -way.z) - _from, -PI, PI)
	_turn = turn
	_enter(State.TURNING)
	return true


## After the victory: water for everybody.
func celebrate() -> void:
	_enter(State.PARTY)


func holds(point: Vector3) -> bool:
	var local := (point - global_position).rotated(Vector3.UP, -_head.rotation.y)
	return absf(local.x) < HALF + 0.2 and local.z < -0.3 and local.z > -REACH


func _enter(next: State) -> void:
	state = next
	clock = 0.0
	_lane.visible = next == State.TURNING or next == State.SPRAYING
	_drops.visible = next == State.SPRAYING or next == State.PARTY


func _physics_process(delta: float) -> void:
	clock += delta
	match state:
		State.TURNING:
			var t := clampf(clock / (_turn * 0.6), 0.0, 1.0)
			_head.rotation.y = lerpf(_from, _to, smoothstep(0.0, 1.0, t))
			_paint.albedo_color = Color(WATER, 0.2 + 0.25 * absf(sin(clock * 9.0)))
			if clock >= _turn:
				_enter(State.SPRAYING)
				_paint.albedo_color = Color(WATER, 0.4)
				Sound.play(&"spray", global_position)
		State.SPRAYING:
			_pulse -= delta
			_soak()
			if clock >= SPRAY:
				_enter(State.RESTING)
		State.RESTING:
			if clock >= REST:
				_enter(State.IDLE)
		State.PARTY:
			_head.rotation.y += delta * 1.6
	if _drops.visible:
		_throw()


func _soak() -> void:
	if player and _pulse <= 0.0 and holds(player.global_position):
		_pulse = PULSE
		var result: StringName = player.take_hit({"damage": 5.0 * damage_scale, "push": 3.4, "from": global_position, "unblockable": true, "splash": true})
		if result == &"hit":
			soaked.emit()
	for foe in squad.members if squad else []:
		if foe.has_method("wet") and foe.health > 0.0 and holds(foe.global_position):
			foe.wet(global_position)


func _throw() -> void:
	var drops := _drops.multimesh
	for i in DROPS:
		var t := fposmod(clock * 1.5 + i / float(DROPS), 1.0)
		var side := sin(i * 12.9898) * HALF * t
		var at := Vector3(side, 0.66 + 1.5 * sin(PI * t) * (0.7 + 0.3 * sin(i * 4.1)) - 0.6 * t, -0.4 - (REACH - 0.4) * t)
		drops.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(0.06, 0.06, 0.15) * (0.7 + 0.6 * t)), at))
