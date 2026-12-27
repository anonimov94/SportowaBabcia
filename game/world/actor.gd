extends Node3D
## A character in a scene: stands, walks in and leaves. No collisions or fighting.

const Gienia := preload("res://player/visual/gienia.gd")
const Thug := preload("res://enemies/thug.gd")

var figure: Node3D
var _goal: Vector3
var _leave := false
var _delay := 0.0


static func create(parent: Node3D, who: StringName, at: Vector3, heading: float) -> Node3D:
	var actor := new()
	if who == &"halina" or Gienia.Model.LOOKS.has(who):
		actor.figure = Gienia.new()
		actor.figure.outfit = who
		actor.figure.scale = Vector3.ONE * 0.96
	else:
		actor.figure = Thug.new()
		actor.figure.kind = who
		actor.figure.scale = Vector3.ONE * 1.08
	actor.position = at
	actor._goal = at
	actor.add_child(actor.figure)
	actor.figure.rotation.y = heading
	parent.add_child(actor)
	return actor


func walk(to: Vector3, delay := 0.0, leave := false) -> void:
	_goal = to
	_delay = delay
	_leave = leave


func _physics_process(delta: float) -> void:
	_delay -= delta
	var way := _goal - position
	var speed := 0.0
	if way.length() > 0.05 and _delay <= 0.0:
		speed = 2.4
		position = position.move_toward(_goal, speed * delta)
		figure.rotation.y = rotate_toward(figure.rotation.y, atan2(-way.x, -way.z), delta * 9.0)
	elif _leave and _delay <= 0.0:
		queue_free()
	figure.update_motion(speed, delta)
