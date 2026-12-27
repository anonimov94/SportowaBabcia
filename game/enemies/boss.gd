extends "res://enemies/enemy.gd"
## Janusz Beton. His armour shrugs off normal hits. Before a charge he drops one
## shoulder. If he misses Gienia and runs into something solid, he is wide open.

const SWAT := {"windup": 0.62, "active": 0.14, "recover": 0.4, "damage": 14.0, "push": 4.0, "reach": 1.75, "lunge": 0.7,
	"from": Vector2(-1.5, 0.1), "to": Vector2(0.8, -0.05), "twist": 0.6, "bend": 0.12}
const BACKHAND := {"windup": 0.42, "active": 0.14, "recover": 0.75, "damage": 14.0, "push": 4.0, "reach": 1.75, "lunge": 0.6,
	"from": Vector2(1.2, 0.0), "to": Vector2(-0.9, 0.0), "twist": -0.55, "bend": 0.1}
const POUND := {"windup": 0.95, "active": 0.16, "recover": 1.05, "damage": 26.0, "push": 6.5, "reach": 1.95, "lunge": 0.8,
	"heavy": true, "from": Vector2(-0.3, 2.2), "to": Vector2(0.1, -0.5), "twist": 0.3, "bend": 0.5}
## Only the pose. The charge has its own movement and hit test.
const SHOULDER := {"from": Vector2(0.9, -0.7), "to": Vector2(0.9, -0.7), "twist": 0.9, "bend": 0.55, "folded": 1.9}

const AIM_TIME := 0.95
const CHARGE_SPEED := 10.5
const CHARGE_TIME := 1.6
const DAZE_TIME := 2.6
## After a charge he has to come and fight at close range for a while.
const CHARGE_REST := 6.0
const WINDED := 0.9

signal crashed(at: Vector3)

var _charge := Vector3.ZERO
var _until_charge := 2
var _struck := false
var _again := false
var _rest := 0.0


func prefer_charge() -> void:
	_until_charge = 0
	_cooldown = 0.0
	_rest = 0.0


func _approach(offset: Vector3, delta: float) -> Vector3:
	var distance := offset.length()
	if distance > 5.0 and _rest > 0.0:
		return _travel(player.global_position, data.speed * 1.7, delta)
	if _cooldown > 0.0 or not squad.grants(self):
		return super(offset, delta)
	if _rest <= 0.0 and ((_until_charge <= 0 and distance > 2.0) or distance > 6.0):
		if _clear_run(offset):
			_struck = false
			_enter(State.CHARGE_WINDUP)
			_mark.modulate = Color("ff3b46")
			Sound.play(&"boss_warn", global_position)
			return Vector3.ZERO
	elif _rest <= 0.0 and _until_charge <= 0 and distance <= 2.0 and _room_behind(offset):
		# Make room for a run-up.
		return _travel(global_position - offset.normalized() * 2.0, data.speed, delta)
	if distance < 1.95:
		_until_charge -= 1
		_mark.modulate = Color("ffba4a")
		data = data.duplicate()
		data.combo = [POUND] if randf() < 0.35 else [SWAT, BACKHAND]
		_wind_up(0)
		return Vector3.ZERO
	return _travel(player.global_position, data.speed, delta)


func _room_behind(offset: Vector3) -> bool:
	return _clear_run(-offset.normalized() * 2.5)


func _clear_run(offset: Vector3) -> bool:
	var from := global_position + Vector3.UP * 0.7
	var ray := PhysicsRayQueryParameters3D.create(from, from + offset, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _think(delta: float) -> Vector3:
	var offset := player.global_position - global_position
	offset.y = 0
	_rest = maxf(0.0, _rest - delta)
	match state:
		State.CHARGE_WINDUP:
			figure.strike(SHOULDER, 0, minf(1.0, clock / 0.4))
			if clock < AIM_TIME - 0.18:
				_face(offset, delta * 6.0)
			if clock >= AIM_TIME:
				_charge = -figure.global_basis.z.normalized()
				_enter(State.CHARGE)
				Sound.play(&"charge", global_position)
			return Vector3.ZERO
		State.CHARGE:
			return _run_through(offset)
		State.DAZED:
			figure.guard(false)
			_stars.visible = true
			_stars.rotation.y += delta * 5.0
			figure.flinch(0.75 + 0.2 * sin(clock * 9.0))
			if clock >= DAZE_TIME:
				_stars.visible = false
				_recover()
			return Vector3.ZERO
	return super(delta)


func _run_through(offset: Vector3) -> Vector3:
	figure.strike(SHOULDER, 1, 1.0)
	if not _struck and offset.length() < 1.15:
		var result: StringName = player.take_hit({
			"damage": 24.0 * damage_scale, "push": 9.0, "from": global_position,
			"heavy": true, "unblockable": true,
		})
		_struck = result != &"dodged"
		if result == &"hit":
			_end_charge()
			return Vector3.ZERO
	# The last physics step may have ended in a wall, the barrier or a parked car.
	for i in get_slide_collision_count():
		if clock > 0.05 and get_slide_collision(i).get_normal().dot(-_charge) > 0.55:
			_crash()
			return Vector3.ZERO
	if clock > CHARGE_TIME:
		_end_charge()
		return Vector3.ZERO
	return _charge * CHARGE_SPEED


func _crash() -> void:
	_again = false
	_until_charge = 2
	_rest = CHARGE_REST
	_push = -_charge * 3.0
	_enter(State.DAZED)
	Sound.play(&"crash", global_position, 2)
	crashed.emit(global_position + _charge * 0.5)


func _end_charge() -> void:
	# In the second half of the fight a missed charge can be followed by another.
	_again = not _again and health < max_health * 0.5 and not _struck
	_until_charge = 0 if _again else 2
	_cooldown = 0.25 if _again else 0.6
	_rest = 0.0 if _again else CHARGE_REST
	if _again or _struck:
		_enter(State.APPROACH)
	else:
		_stagger(WINDED)


func threatens(target: Node3D) -> bool:
	if state == State.CHARGE_WINDUP or state == State.CHARGE:
		return false
	return super(target)


## Seconds until a charge could reach this character, or INF.
func charge_eta(target: Node3D) -> float:
	var distance := global_position.distance_to(target.global_position)
	if state == State.CHARGE_WINDUP:
		return AIM_TIME - clock + distance / CHARGE_SPEED
	return distance / CHARGE_SPEED if state == State.CHARGE else INF


func _weakness() -> float:
	if state == State.DAZED:
		return 1.7
	return 1.0 if state == State.STAGGER or state == State.RECOVER else 0.45


func _shaken(hit: Dictionary, _heavy: bool) -> void:
	if state == State.DAZED or state in [State.CHARGE, State.CHARGE_WINDUP]:
		return
	if hit.get("counter", false):
		_stagger(0.8)
