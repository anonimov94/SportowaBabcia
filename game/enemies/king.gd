extends "res://enemies/enemy.gd"
## Zygmunt III Wąż, king of the allotments. His belly shrugs off normal hits. He raises
## his rake to call for water, and the wet grass is as slippery for him as for Gienia.

const SWEEP := {"windup": 0.7, "active": 0.15, "recover": 0.7, "damage": 13.0, "push": 4.5, "reach": 2.2, "lunge": 0.5,
	"from": Vector2(-1.5, 0.0), "to": Vector2(0.9, -0.1), "twist": 0.7, "bend": 0.15}
const POKE := {"windup": 0.52, "active": 0.13, "recover": 0.6, "damage": 9.0, "push": 3.0, "reach": 2.4, "lunge": 0.6,
	"from": Vector2(-0.6, -0.3), "to": Vector2(0.1, 0.05), "twist": 0.5, "bend": 0.12, "thrust": true}
const CHOP := {"windup": 0.95, "active": 0.16, "recover": 1.0, "damage": 22.0, "push": 5.5, "reach": 2.2, "lunge": 0.7,
	"heavy": true, "from": Vector2(-0.3, 2.2), "to": Vector2(0.1, -0.5), "twist": 0.3, "bend": 0.5}
## Only the pose: the rake points at the sky.
const DECREE := {"from": Vector2(-0.15, 2.7), "to": Vector2(0.15, 2.7), "folded": 0.05}
const DECREE_TIME := 1.1
const DAZE_TIME := 2.6
const DRY_TIME := 3.0
const FIRST_CALL := 3.5
const CALL_REST := 9.0

## He has finished the shout: the sprinklers obey.
signal called
signal slipped

## The HUD points at this like at a blow.
var calling: bool:
	get:
		return state == State.RING

var _until_call := FIRST_CALL
var _dry := 0.0


func _ready() -> void:
	super()
	data = data.duplicate()
	figure.hold(data.prop)


## Water under his feet.
func wet(from: Vector3) -> void:
	if state in [State.OUT, State.DAZED] or _dry > 0.0 or not awake:
		return
	_push = (global_position - from).normalized() * 2.5
	_enter(State.DAZED)
	tell.rest()
	Sound.play(&"splash", global_position)
	slipped.emit()


func _think(delta: float) -> Vector3:
	var offset := player.global_position - global_position
	offset.y = 0
	_dry = maxf(0.0, _dry - delta)
	if awake and state != State.RING:
		_until_call -= delta
	match state:
		State.RING:
			_face(offset, delta * 8.0)
			figure.strike(DECREE, 1, 0.5 + 0.5 * sin(clock * 16.0))
			if clock >= DECREE_TIME:
				_until_call = CALL_REST
				squad.release(self)
				_cooldown = 0.5
				_enter(State.APPROACH)
				called.emit()
			return Vector3.ZERO
		State.DAZED:
			figure.guard(false)
			_stars.visible = true
			_stars.rotation.y += delta * 5.0
			figure.flinch(0.75 + 0.2 * sin(clock * 9.0))
			if clock >= DAZE_TIME:
				_stars.visible = false
				_dry = DRY_TIME
				_recover()
			return Vector3.ZERO
	return super(delta)


func _approach(offset: Vector3, delta: float) -> Vector3:
	if _cooldown > 0.0 or not squad.grants(self):
		return super(offset, delta)
	var distance := offset.length()
	if _until_call <= 0.0:
		_enter(State.RING)
		Sound.play(&"boss_warn", global_position)
		return Vector3.ZERO
	var able := [SWEEP, POKE, CHOP].filter(func(blow): return distance < blow.reach + blow.lunge * 0.5)
	if able:
		data.combo = [able.pick_random()]
		_wind_up(0)
		return Vector3.ZERO
	return _travel(player.global_position, data.speed, delta)


func _weakness() -> float:
	if state == State.DAZED:
		return 1.7
	return 1.0 if state in [State.STAGGER, State.RECOVER] else 0.5


func _shaken(hit: Dictionary, heavy: bool) -> void:
	if state == State.DAZED:
		return
	if state == State.RING and (heavy or hit.get("counter", false) or hit.get("finisher", false)):
		_until_call = CALL_REST * 0.6
		_stagger(1.0)
	elif hit.get("counter", false):
		_stagger(0.8)
