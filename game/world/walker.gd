extends Node3D
## The walker: an arsenal on wheels. It waits where Gienia left it, comes when she
## whistles and knocks light enemies over on its way. main.gd opens the rack.

const Mesh_ := preload("res://world/walker_mesh.gd")
const Model := preload("res://player/visual/gienia_mesh.gd")
const Spot := preload("res://world/spot.gd")
const Sound := preload("res://core/sound.gd")
const SPEED := 8.5
const STOP := 1.25
const PATIENCE := 5.0
const SHOVE := {"damage": 12.0, "push": 6.5, "heavy": true}
## Where each weapon sits when it is not in her hands: place and lean.
const HOLDERS := {
	&"bag": [Vector3(0.0, 0.9, 0.2), 0.0], &"cane": [Vector3(-0.3, 1.0, 0.09), 0.0],
	&"beater": [Vector3(0.3, 0.34, 0.09), PI], &"pin": [Vector3(-0.3, 0.82, -0.12), 0.0],
	&"umbrella": [Vector3(0.3, 1.05, -0.12), 0.0], &"potatoes": [Vector3(0.0, 0.98, -0.02), 0.0],
}

var spot: Marker3D
var player: CharacterBody3D
var squad: Node
var rolling := false

var _props := {}
var _wheels: Array[Node3D] = []
var _path := PackedVector3Array()
var _clock := 0.0
var _rest := 0.0
var _full_rest := 0.0
var _bumped: Array[Node3D] = []


static func create(parent: Node3D, at: Vector3, heading := 0.0) -> Node3D:
	var walker := new()
	walker.position = at
	walker.rotation.y = heading
	parent.add_child(walker)
	return walker


func _ready() -> void:
	var mesh := Mesh_.new()
	mesh.frame(self)
	for x in [-1, 1]:
		for z in [-240.0, 250.0]:
			_wheels.append(mesh.wheel(self, Vector3(x * Mesh_.WIDE, 82, z)))
	var model := Model.new()
	model._begin("rack")
	_props = model.weapons(self)
	for weapon: StringName in _props:
		_props[weapon].position = HOLDERS[weapon][0]
		_props[weapon].rotation.x = HOLDERS[weapon][1]
	spot = Spot.create(self, "Sięgnij do chodzika", Vector3.ZERO, 1.9)
	spot.enabled = true
	spot.in_fight = true


## Shows everything she owns except what she is holding.
func stock(owned: Array, right: StringName, left: StringName) -> void:
	for weapon: StringName in _props:
		_props[weapon].visible = String(weapon) in owned and weapon != right and weapon != left


func racked() -> Array:
	return _props.keys().filter(func(weapon): return _props[weapon].visible)


## Seconds until it can be called again.
func waiting() -> float:
	return _rest


## How rested it is, from 0 to 1.
func rested() -> float:
	return 1.0 - _rest / _full_rest if _rest > 0.0 else 1.0


## Returns false if it is on its way or still resting.
func summon(rest: float) -> bool:
	if rolling or _rest > 0.0 or global_position.distance_to(player.global_position) < STOP + 0.4:
		return false
	rolling = true
	spot.enabled = false
	_clock = 0.0
	_full_rest = rest
	_bumped.clear()
	_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, player.global_position, true)
	Sound.play(&"wheels", global_position)
	return true


func _physics_process(delta: float) -> void:
	if not rolling:
		_rest = maxf(0.0, _rest - delta)
		return
	_clock += delta
	# She may have moved on in the meantime.
	if int(_clock * 5.0) != int((_clock - delta) * 5.0):
		_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, player.global_position, true)
	var next := _path[-1] if _path else global_position
	# The first point is where this way began. Going back to it would be a stutter.
	for point in _path.slice(1):
		if _flat(point - global_position).length() > 0.3:
			next = point
			break
	var way := _flat(next - global_position)
	if way.length() < 0.15 or _flat(player.global_position - global_position).length() < STOP or _clock > PATIENCE:
		_park()
		return
	way = way.normalized()
	global_position += way * minf(SPEED, _flat(next - global_position).length() / delta) * delta
	rotation.y = rotate_toward(rotation.y, atan2(-way.x, -way.z), delta * 14.0)
	for wheel in _wheels:
		wheel.rotation.x -= SPEED * delta / 0.08
	_bump(way)


func _bump(way: Vector3) -> void:
	for foe: Node3D in squad.members if squad else []:
		if foe in _bumped or foe.health <= 0.0 or _flat(foe.global_position - global_position).length() > 0.95:
			continue
		_bumped.append(foe)
		var hit := SHOVE.duplicate()
		hit["from"] = foe.global_position - way
		foe.take_hit(hit)


func _park() -> void:
	rolling = false
	_rest = _full_rest
	spot.enabled = true
	Sound.play(&"block", global_position, -8)


func _flat(way: Vector3) -> Vector3:
	return Vector3(way.x, 0, way.z)
