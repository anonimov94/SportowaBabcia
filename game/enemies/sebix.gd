extends "res://enemies/enemy.gd"
## DJ Sebix. Every blow of his lands on the beat. When he raises the slider, only one strip
## of the floor stays safe, unless somebody knocks his hand off it.

const JAB_ON_ONE := {"windup": 0.48, "active": 0.13, "recover": 0.25, "damage": 9.0, "push": 2.4, "reach": 1.6, "lunge": 0.7,
	"from": Vector2(-0.6, 0.2), "to": Vector2(0.15, 0.05), "twist": 0.5, "bend": 0.1, "thrust": true}
const SCRATCH := {"windup": 0.48, "active": 0.14, "recover": 0.6, "damage": 11.0, "push": 3.4, "reach": 1.65, "lunge": 0.6,
	"from": Vector2(1.3, 0.1), "to": Vector2(-0.9, 0.0), "twist": -0.6, "bend": 0.12}
const DROP := {"windup": 0.95, "active": 0.16, "recover": 1.0, "damage": 21.0, "push": 5.5, "reach": 1.8, "lunge": 1.2,
	"heavy": true, "from": Vector2(-0.3, 2.3), "to": Vector2(0.1, -0.4), "twist": 0.2, "bend": 0.45, "both": true}
const SLIDER := {"from": Vector2(-0.1, 1.9), "to": Vector2(0.25, 2.6), "folded": 0.05}
const SLIDER_TIME := 1.2
const DAZE_TIME := 2.6
const FIRST_DROP := 5.0
const DROP_REST := 9.0

signal dropped
signal cut_off

var calling: bool:
	get:
		return state == State.RING
var clock_of_beat: Node

var _until_drop := FIRST_DROP


func _ready() -> void:
	super()
	data = data.duplicate()
	figure.hold(data.prop)


func _think(delta: float) -> Vector3:
	var offset := player.global_position - global_position
	offset.y = 0
	if awake and state != State.RING:
		_until_drop -= delta
	match state:
		State.RING:
			_face(offset, delta * 8.0)
			figure.strike(SLIDER, 1, minf(1.0, clock / SLIDER_TIME))
			if clock >= SLIDER_TIME:
				_until_drop = DROP_REST if health > max_health * 0.4 else DROP_REST * 0.65
				squad.release(self)
				_cooldown = 1.2
				_enter(State.APPROACH)
				dropped.emit()
			return Vector3.ZERO
		State.DAZED:
			_stars.visible = true
			_stars.rotation.y += delta * 5.0
			figure.flinch(0.75 + 0.2 * sin(clock * 9.0))
			if clock >= DAZE_TIME:
				_stars.visible = false
				_recover()
			return Vector3.ZERO
	return super(delta)


func _approach(offset: Vector3, delta: float) -> Vector3:
	if _cooldown > 0.0 or not squad.grants(self):
		return super(offset, delta)
	var distance := offset.length()
	if _until_drop <= 0.0:
		_enter(State.RING)
		Sound.play(&"boss_warn", global_position)
		return Vector3.ZERO
	if distance < 2.0:
		data.combo = [DROP] if randf() < 0.35 else [JAB_ON_ONE, SCRATCH]
		_wind_up(0)
		return Vector3.ZERO
	return _travel(player.global_position, data.speed, delta)


## Stretches the wind-up so the blow falls on a beat. It never gets shorter.
func _wind_up(index: int) -> void:
	super(index)
	if clock_of_beat:
		_spec = _spec.duplicate()
		_spec.windup = clock_of_beat.next(_spec.windup)


func _weakness() -> float:
	return 1.6 if state == State.DAZED else 1.0 if state in [State.STAGGER, State.RECOVER] else 0.75


func _shaken(hit: Dictionary, heavy: bool) -> void:
	if state == State.DAZED:
		return
	if state == State.RING and (heavy or hit.get("counter", false) or hit.get("finisher", false)):
		_until_drop = DROP_REST
		_enter(State.DAZED)
		tell.rest()
		Sound.play(&"scratch", global_position)
		cut_off.emit()
	elif hit.get("counter", false):
		_stagger(0.8)
