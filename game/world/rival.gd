extends Node3D
## A runner in the race of 1971. She keeps her lane and her pace, hops over hurdles and
## trips over exactly one of them.

const Gienia := preload("res://player/visual/gienia.gd")
const Stadium := preload("res://world/stadium.gd")
const HOP := 0.46

var along := Stadium.START
var running := false
var figure: Node3D

var _lane := 0
var _pace := 5.0
var _speed := 0.0
var _clumsy := 0
var _hop := 0.0
var _down := 0.0


static func create(parent: Node3D, look: StringName, lane: int, pace: float, clumsy: int) -> Node3D:
	var rival := new()
	rival._lane = lane
	rival._pace = pace
	rival._clumsy = clumsy
	rival.figure = Gienia.new()
	rival.figure.outfit = look
	rival.add_child(rival.figure)
	parent.add_child(rival)
	return rival


## `other` is how far Gienia has got. Nobody runs away with the race or gives it up.
func chase(other: float, delta: float) -> void:
	_hop = maxf(0.0, _hop - delta)
	_down = maxf(0.0, _down - delta)
	if running and along < Stadium.LENGTH + 1.5:
		var wanted := _pace * clampf(1.0 + (other - along) * 0.008, 0.95, 1.05)
		if _down > 0.0:
			wanted = 1.2
		elif along > Stadium.FINISH:
			wanted = 1.6
		_speed = move_toward(_speed, wanted, delta * 9.0)
		var before := along
		along += _speed * delta
		for i in Stadium.HURDLES.size():
			var hurdle: float = Stadium.HURDLES[i]
			if i != _clumsy and before < hurdle - 1.1 and along >= hurdle - 1.1:
				_hop = HOP
			elif i == _clumsy and before < hurdle and along >= hurdle:
				_down = 0.7
				figure.flinch(1.0)
				for thing in get_parent().hurdles:
					if thing.lane == _lane and thing.along == hurdle:
						thing.topple()
		if before < Stadium.DITCH.x - 0.4 and along >= Stadium.DITCH.x - 0.4:
			_hop = HOP
	else:
		_speed = move_toward(_speed, 0.0, delta * 9.0)
	position = Stadium.at(along, Stadium.LANES[_lane]) + Vector3.UP * 0.55 * sin(PI * _hop / HOP)
	figure.rotation.y = Stadium.heading(along)
	figure.update_motion(_speed, delta)


func stand(at: Vector3, heading: float) -> void:
	position = at
	figure.rotation.y = heading
	for i in 20:
		figure.update_motion(0.0, 0.05)
