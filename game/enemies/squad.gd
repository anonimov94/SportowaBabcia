extends Node
## Spawns enemies, bakes their navigation mesh and shares out turns to attack.

signal cleared
signal alarmed
signal joined(foe: Node3D)

const Enemy := preload("res://enemies/enemy.gd")
const Boss := preload("res://enemies/boss.gd")
const King := preload("res://enemies/king.gd")
const Cutter := preload("res://enemies/cutter.gd")
const Sebix := preload("res://enemies/sebix.gd")
const SIGHT := 8.5

var members: Array[Node3D] = []
var attackers := 2
var damage_scale := 1.0
var health_scale := 1.0
var alerted := false
## Off while the mission decides when a fight begins.
var watching := true

var _player: CharacterBody3D
var _region: NavigationRegion3D
var _turns: Array[Node3D] = []


func prepare(geometry: Node3D, player: CharacterBody3D) -> void:
	_player = player
	if _region:
		_region.queue_free()
	var mesh := NavigationMesh.new()
	mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.agent_radius = 0.5
	mesh.agent_height = 1.75
	mesh.agent_max_climb = 0.25
	var source := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh, source, geometry)
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	_region = NavigationRegion3D.new()
	_region.navigation_mesh = mesh
	add_child(_region)


func add(kind: StringName, at: Vector3, heading: float) -> CharacterBody3D:
	var foe := _create(kind)
	foe.kind = kind
	foe.player = _player
	foe.squad = self
	foe.position = at
	foe.damage_scale = damage_scale
	foe.max_health = health_scale
	members.append(foe)
	add_child(foe)
	foe.figure.rotation.y = heading
	foe.beaten.connect(_on_beaten)
	joined.emit(foe)
	return foe


func _create(kind: StringName) -> CharacterBody3D:
	match kind:
		&"janusz":
			return Boss.new()
		&"krol":
			return King.new()
		&"sebix":
			return Sebix.new()
		&"cwaniak", &"spryciarz", &"kierownik":
			return Cutter.new()
	return Enemy.new()


func clear() -> void:
	for foe in members:
		foe.queue_free()
		foe.remove_from_group("foes")
	members.clear()
	_turns.clear()
	alerted = false


func alert() -> void:
	if alerted:
		return
	alerted = true
	for foe in members:
		foe.rouse()
	alarmed.emit()


func _physics_process(_delta: float) -> void:
	if alerted or not _player or not watching:
		return
	for foe in members:
		if foe.health <= 0.0:
			continue
		var offset := _player.global_position - foe.global_position
		offset.y = 0
		var ahead: Vector3 = -foe.figure.global_basis.z
		var quiet := Vector2(_player.velocity.x, _player.velocity.z).length() < 2.0
		var hearing := 1.3 if quiet else 3.2
		if offset.length() < hearing or (offset.length() < SIGHT and ahead.angle_to(offset) < deg_to_rad(62)):
			alert()
			return


## At most `attackers` enemies commit at once. A runner waits until somebody else keeps Gienia busy.
func grants(foe: Node3D) -> bool:
	if foe in _turns:
		return true
	# A removed enemy still thinks until the end of the frame.
	if foe not in members:
		return false
	if _turns.size() >= attackers or _player.combat.health <= 0.0:
		return false
	if foe.data.has("flanker") and _standing() > 1 and _turns.is_empty() and foe.clock < 4.0:
		return false
	_turns.append(foe)
	return true


func release(foe: Node3D) -> void:
	_turns.erase(foe)


func _standing() -> int:
	var count := 0
	for foe in members:
		if foe.health > 0.0:
			count += 1
	return count


## Direction from Gienia in which this enemy should wait. Flankers go around to
## the side away from everyone else, the rest keep apart from each other.
func bearing(foe: Node3D) -> Vector3:
	var others := Vector3.ZERO
	for other in members:
		if other != foe and other.health > 0.0:
			var side := other.global_position - _player.global_position
			side.y = 0
			others += side.normalized()
	var own := foe.global_position - _player.global_position
	own.y = 0
	own = own.normalized() if own.length() > 0.1 else Vector3.BACK
	if others.length() < 0.1:
		return own
	others = others.normalized()
	var turn := signf(others.cross(own).y)
	if turn == 0.0:
		turn = 1.0
	var spread := 2.2 if foe.data.has("flanker") else 0.9
	return others.rotated(Vector3.UP, turn * spread)


func _on_beaten(foe: Node3D) -> void:
	release(foe)
	if _standing() == 0:
		cleared.emit()
