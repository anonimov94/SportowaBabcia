extends "res://enemies/enemy.gd"
## A queue-jumper of 1981. He wants the door, not a fight. Hit him and he argues with his
## elbows for a while, then remembers why he came.

const ANGER := 3.5
const DOOR_REACH := 0.8

signal slipped_in(foe: Node3D)

var door := Vector3.ZERO
var anger := 0.0


func _physics_process(delta: float) -> void:
	anger = maxf(0.0, anger - delta)
	super(delta)


func _think(delta: float) -> Vector3:
	if state != State.APPROACH or anger > 0.0:
		return super(delta)
	squad.release(self)
	var way := door - global_position
	way.y = 0
	if way.length() < DOOR_REACH:
		slipped_in.emit(self)
		return Vector3.ZERO
	var wish := _travel(door, data.speed, delta)
	_face(wish, delta * 8.0)
	return wish


func take_hit(hit: Dictionary) -> StringName:
	var result := super(hit)
	if result == &"hit" and health > 0.0 and data.has("quarrelsome"):
		anger = ANGER
		_cooldown = minf(_cooldown, 0.5)
	return result
