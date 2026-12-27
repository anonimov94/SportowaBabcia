extends "res://enemies/squad.gd"
## Danka and Baśka as a pair. Their blows never fall at the same moment. From time to time
## Baśka rings the bell: then both take their places and strike one after the other. The
## bell can be stopped, and whoever is left alone doesn't ring any more.

signal rang
signal called_off
signal left_alone(foe: Node3D)

enum Act { NONE, BELL, PLACES, TOGETHER }

const Sister := preload("res://enemies/sister.gd")
const State := Sister.State
## Seconds between a blow of one sister and the wind-up of the other, by difficulty.
const GAP := [1.0, 0.45, 0.25]
const FIRST_BELL := 4.5
## She rings from here: too far for a blow, near enough to run up and stop her.
const RINGS_FROM := Vector2(2.4, 3.2)
const SLIP_EVERY := 1.6
const GATHERING := 2.6
const BUSY := [State.WINDUP, State.STRIKE]
## Danka holds back this long to let her sister ring.
const PATIENCE := 3.0
const OUT_OF_IT := [State.STAGGER, State.DOWN, State.RISE, State.OUT, State.HELD, State.THROWN]

var danka: CharacterBody3D
var baska: CharacterBody3D
var act := Act.NONE
## A row of spilled baskets, see world/baskets.gd.
var barrier: Node3D
## An awning that can hide Gienia, see world/awning.gd.
var awning: Node3D

var _act_clock := 0.0
var _until_bell := FIRST_BELL
var _since_blow := INF
var _since_slip := INF


func add(kind: StringName, at: Vector3, heading: float) -> CharacterBody3D:
	var foe := super(kind, at, heading)
	if kind == &"danka":
		danka = foe
	else:
		baska = foe
	return foe


func _create(_kind: StringName) -> CharacterBody3D:
	return Sister.new()


func clear() -> void:
	super()
	act = Act.NONE
	_until_bell = FIRST_BELL
	_since_blow = INF


## Baśka rings as soon as she has enough room.
func call_bell() -> void:
	_until_bell = 0.0


func _physics_process(delta: float) -> void:
	super(delta)
	if not alerted or members.is_empty():
		return
	_since_blow = 0.0 if members.any(func(foe): return foe.state == State.STRIKE) else _since_blow + delta
	if _standing() < 2:
		return
	_act_clock += delta
	match act:
		Act.NONE:
			_wait_for_bell(delta)
		Act.BELL:
			if baska.state != State.RING:
				_call_off()
		Act.PLACES:
			_gather()
		Act.TOGETHER:
			_strike_together()


func _wait_for_bell(delta: float) -> void:
	if barrier_up() or blind(baska) or _player.combat.health <= 0.0:
		return
	_until_bell -= delta
	_since_slip += delta
	baska.data.ring = 2.9 if _until_bell <= 0.0 else sister_ring()
	if _until_bell > 0.0 or baska.state != State.APPROACH:
		return
	var room := _away(baska).length()
	if room < RINGS_FROM.x and _since_slip > SLIP_EVERY:
		_since_slip = 0.0
		baska.slip_away()
	elif room > RINGS_FROM.x and room < RINGS_FROM.y and danka.state not in BUSY + OUT_OF_IT and not _player.combat.reeling():
		_start(Act.BELL)
		baska.ring()
		rang.emit()


static func sister_ring() -> float:
	return Sister.Kinds.DATA[&"baska"].ring


func bell_heard() -> void:
	_start(Act.PLACES)
	baska.gather()


func _gather() -> void:
	if baska.state in OUT_OF_IT or barrier_up() or blind(baska) or blind(danka) or _act_clock > GATHERING:
		_call_off()
		return
	# Danka may still be reeling, or busy with a blow of her own.
	if danka.state == State.APPROACH or danka.state == State.RETREAT:
		release(danka)
		danka.gather()
	var front := _away(danka)
	var side := _away(baska)
	if danka.state == State.GATHER and front.length() < 2.9 and side.length() < 2.6 and front.angle_to(side) > 1.05:
		_start(Act.TOGETHER)
		for foe in [danka, baska]:
			foe.begin(Sister.TOGETHER[foe.kind])


func _strike_together() -> void:
	var busy := false
	for foe in [danka, baska]:
		if foe.state == State.WINDUP or foe.state == State.STRIKE:
			busy = true
		elif not foe.struck:
			_call_off()
			return
	if not busy:
		_rest()


func _call_off() -> void:
	_rest()
	for foe in [danka, baska]:
		if foe.health > 0.0:
			foe.give_up()
	called_off.emit()


func _rest() -> void:
	_start(Act.NONE)
	_until_bell = randf_range(8.0, 12.0)
	baska.data.ring = sister_ring()


func _start(next: Act) -> void:
	act = next
	_act_clock = 0.0


func _away(foe: Node3D) -> Vector3:
	return (foe.global_position - _player.global_position) * Vector3(1, 0, 1)


## Danka in front, Baśka on the side she is already on.
func place_of(foe: Node3D) -> Vector3:
	var front := _away(danka).normalized()
	if foe == danka:
		return _player.global_position + front * 2.2
	var hand := signf(front.cross(_away(baska)).y)
	var best := Vector3.ZERO
	var nearest := INF
	for side: float in [hand if hand else 1.0, -hand if hand else -1.0]:
		var place: Vector3 = _player.global_position + front.rotated(Vector3.UP, 1.8 * side) * 2.3
		# Behind a wall there is no place to stand. Then she takes the other side.
		var gap := place.distance_to(_open_ground(place))
		if gap < nearest - 0.4:
			nearest = gap
			best = place
	return best


func _open_ground(at: Vector3) -> Vector3:
	return NavigationServer3D.map_get_closest_point(baska.get_world_3d().navigation_map, at)


## One after the other: the next wind-up starts only when the last blow has fallen.
func grants(foe: Node3D) -> bool:
	if act != Act.NONE or foe not in members or _player.combat.health <= 0.0:
		return false
	if foe in _turns and not blind(foe):
		return true
	if _until_bell <= 0.0 and _standing() > 1 and (foe == baska or (_until_bell > -PATIENCE and baska.state in [State.APPROACH, State.RETREAT])):
		return false
	if _cut_off(foe) or blind(foe):
		return false
	for other in _turns:
		if attackers == 1 or other.state in [State.APPROACH, State.WINDUP, State.STRIKE]:
			return false
	if _since_blow < GAP[clampi(attackers - 1, 0, 2)]:
		return false
	_turns.append(foe)
	return true


func bearing(foe: Node3D) -> Vector3:
	if foe == baska and _standing() > 1:
		return (place_of(foe) - _player.global_position).normalized()
	return _away(foe).normalized() if _away(foe).length() > 0.1 else Vector3.BACK


func _on_beaten(foe: Node3D) -> void:
	if act != Act.NONE:
		_call_off()
	for other in members:
		if other != foe and other.health > 0.0:
			other.alone = true
			left_alone.emit(other)
	super(foe)


## She can't see Gienia behind the cloth, unless she stands there too.
func blind(foe: Node3D) -> bool:
	return is_instance_valid(awning) and awning.hides(_player.global_position) and not awning.shades(foe.global_position)


## Where she waits for the cloth to go up again.
func lookout(foe: Node3D) -> Vector3:
	var way: Vector3 = (foe.global_position - awning.global_position) * Vector3(1, 0, 1)
	return awning.global_position + (way.normalized() if way.length() > 0.2 else Vector3.RIGHT) * 3.9


# --- Baskets -------------------------------------------------------------------

func barrier_up() -> bool:
	return is_instance_valid(barrier) and barrier.up


func _cut_off(foe: Node3D) -> bool:
	return foe == danka and barrier_up() and barrier.side(foe.global_position) != barrier.side(_player.global_position) \
			and _away(foe).length() > 2.0


func held_back(foe: Node3D, wish: Vector3) -> Vector3:
	if not barrier_up():
		return wish
	if _cut_off(foe) and foe.state == State.APPROACH:
		release(foe)
	return barrier.filter(foe, wish, _player.global_position)
