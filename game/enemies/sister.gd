extends "res://enemies/enemy.gd"
## Danka Rabat and Baśka Gratis. Danka is heavy and stands in the way. Baśka is quick, goes
## around Gienia and rings the bell for both. duet.gd decides whose turn it is.

## Danka · Torba XXL: the bag goes up over her right shoulder.
const XXL := {"windup": 0.85, "active": 0.14, "recover": 0.9, "damage": 18.0, "push": 5.0, "reach": 1.7, "lunge": 0.5,
	"heavy": true, "from": Vector2(-0.75, 1.55), "to": Vector2(0.35, -0.35), "twist": 0.5, "bend": 0.35}
## Danka · Rabat hurtowy: two heavy steps with her arms spread wide.
const BULK := {"windup": 0.7, "active": 0.16, "recover": 0.85, "damage": 15.0, "push": 6.0, "reach": 1.7, "lunge": 1.3,
	"heavy": true, "from": Vector2(-1.45, 0.15), "to": Vector2(0.45, -0.05), "twist": 0.0, "bend": 0.25, "both": true, "folded": 0.25}
## Baśka · Gratis z boku: she points past Gienia and leans in.
const SIDE := {"windup": 0.65, "active": 0.13, "recover": 0.5, "damage": 9.0, "push": 2.6, "reach": 1.4, "lunge": 1.1,
	"from": Vector2(-0.35, 0.35), "to": Vector2(0.9, -0.15), "twist": -0.35, "bend": 0.2, "folded": 0.05, "stoop": 0.4}
## Baśka · Promocja błyskawiczna: a crouch to one side, then a dash.
const FLASH := {"windup": 0.55, "active": 0.14, "recover": 0.6, "damage": 11.0, "push": 3.2, "reach": 1.4, "lunge": 2.1,
	"from": Vector2(-1.4, -0.7), "to": Vector2(0.5, 0.15), "twist": 0.6, "bend": 0.25, "crouch": 0.16, "tilt": 0.42}
const BLOWS := {&"danka": [XXL, BULK], &"baska": [SIDE, FLASH]}
## Dwa za jeden: both cross their arms overhead. Danka lands first, Baśka just after her.
const TOGETHER := {
	&"danka": {"windup": 1.1, "active": 0.14, "recover": 1.0, "damage": 18.0, "push": 5.0, "reach": 1.7, "lunge": 1.3,
		"heavy": true, "from": Vector2(1.45, 1.02), "to": Vector2(0.2, -0.3), "twist": 0.0, "bend": 0.4, "both": true, "folded": 0.35},
	&"baska": {"windup": 1.6, "active": 0.14, "recover": 0.8, "damage": 12.0, "push": 3.4, "reach": 1.4, "lunge": 1.6,
		"from": Vector2(1.45, 1.02), "to": Vector2(0.2, -0.2), "twist": 0.0, "bend": 0.3, "both": true, "folded": 0.35},
}
## Only the pose: the bell swings from side to side high over her head.
const BELL := {"from": Vector2(-0.3, 1.4), "to": Vector2(0.35, 1.4), "folded": 0.06}
## Danka throws baskets out of her way.
const CLEAR := {"from": Vector2(-0.7, -0.75), "to": Vector2(0.8, -0.5), "folded": 0.5, "bend": 0.4, "both": true}
const RINGING := 0.9
const HOP := 0.36
const HOP_HEIGHT := 0.5
## After a fall she stays on her feet for a while, or a fight turns into a wrestling match.
const POISE := 5.0
## Baśka jumps back to make room for the bell.
const SLIP_SPEED := 6.2
const CIRCLE := Color("ffd23f")
## Colours of their tracksuits, for the bars.
const TINTS := {&"danka": Color("ee4d97"), &"baska": Color("ffd23f")}

## The other one is beaten.
var alone := false
## Off balance after a miss.
var stumbled := false
## The last blow has fallen, whatever came of it.
var struck := false
## She signals something that is not a blow. The HUD points at it like at one.
var calling: bool:
	get:
		return state == State.RING

var _poise := 0.0
var _hopping := INF
var _slipping := false
var _circles: Array[MeshInstance3D] = []


func _ready() -> void:
	super()
	data = data.duplicate()
	figure.hold(data.prop)
	if kind == &"baska":
		_add_circles()


func _add_circles() -> void:
	for i in 3:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.94
		ring.outer_radius = 1.0
		ring.rings = 28
		ring.ring_segments = 4
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.albedo_color = CIRCLE
		paint.no_depth_test = true
		ring.material = paint
		var circle := MeshInstance3D.new()
		circle.mesh = ring
		circle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		circle.position.y = 0.95 * data.size
		circle.visible = false
		add_child(circle)
		_circles.append(circle)


func signs_visible() -> bool:
	return _circles.all(func(circle): return circle.visible)


func _physics_process(delta: float) -> void:
	_poise = maxf(0.0, _poise - delta)
	super(delta)
	if _hopping < HOP:
		_hopping += delta
		figure.position.y = HOP_HEIGHT * maxf(0.0, sin(PI * _hopping / HOP)) if state < State.HELD or state > State.THROWN else figure.position.y
	for i in _circles.size():
		# They spread one after another and stay until the ringing stops.
		var t := clampf(clock / RINGING * 1.5 - i * 0.25, 0.0, 1.0)
		_circles[i].visible = calling
		_circles[i].scale = Vector3(1, 0.6, 1) * lerpf(0.25, 1.9, t)
		(_circles[i].mesh.surface_get_material(0) as StandardMaterial3D).albedo_color.a = lerpf(1.0, 0.35, t)


func _think(delta: float) -> Vector3:
	var offset := player.global_position - global_position
	offset.y = 0
	var wish := Vector3.ZERO
	match state:
		State.RING:
			_face(offset, delta * 9.0)
			figure.strike(BELL, 1, 0.5 + 0.5 * sin(clock * 24.0))
			if clock >= RINGING:
				squad.bell_heard()
		State.GATHER:
			_face(offset, delta * 10.0)
			wish = _travel(squad.place_of(self), data.speed * 1.35, delta)
		State.RETREAT when _slipping:
			_face(offset, delta * 9.0)
			wish = _travel(global_position - offset.normalized() * 2.0, SLIP_SPEED, delta)
			if clock >= _reel or offset.length() > 2.8:
				_enter(State.APPROACH)
		_:
			wish = super(delta)
	return squad.held_back(self, wish)


func _approach(offset: Vector3, delta: float) -> Vector3:
	if squad.blind(self):
		squad.release(self)
		return _travel(squad.lookout(self), data.speed * 0.7, delta)
	if _cooldown > 0.0 or not squad.grants(self):
		return super(offset, delta)
	var blow := _choose(offset.length())
	if blow:
		begin(blow)
		return Vector3.ZERO
	return _travel(player.global_position, data.speed, delta)


## The first blow is for close range, the second one covers the distance.
func _choose(distance: float) -> Dictionary:
	var able := []
	for blow: Dictionary in BLOWS[kind]:
		if distance < blow.reach + blow.lunge * 0.8 and distance > blow.lunge * 0.8:
			able.append(blow)
	return able.pick_random() if able else {}


func begin(blow: Dictionary) -> void:
	if alone and kind == &"danka":
		# On her own she shoves harder, into the stalls if they are close.
		blow = blow.duplicate()
		blow.push *= 1.4
	data.combo = [blow]
	stumbled = false
	struck = false
	_wind_up(0)


func slip_away() -> void:
	_reel = 0.65
	_enter(State.RETREAT)
	_slipping = true


func ring() -> void:
	squad.release(self)
	_enter(State.RING)
	for i in 3:
		get_tree().create_timer(0.28 * i, false, true).timeout.connect(func():
			if is_inside_tree() and calling:
				Sound.play(&"bell", global_position, -4, 0.02))


func gather() -> void:
	_enter(State.GATHER)


## The joint attack is off.
func give_up() -> void:
	if state == State.WINDUP:
		_stagger(0.7)
	elif state == State.RING or state == State.GATHER:
		_enter(State.APPROACH)


## Under the falling cloth.
func tangle(time: float) -> void:
	_stagger(time)


func hop() -> void:
	if _hopping >= HOP:
		_hopping = 0.0


## Bent over the baskets.
func clear_away() -> void:
	if state == State.APPROACH:
		figure.strike(CLEAR, 1, 0.5 + 0.5 * sin(clock * 9.0))


func _enter(next: State) -> void:
	_slipping = false
	struck = struck or next == State.STRIKE
	if next == State.RECOVER and alone and kind == &"baska" and _outcome in [&"", &"none", &"dodged"]:
		stumbled = true
		_stagger(1.15)
		figure.flinch(1.0)
		return
	super(next)


func _finish_attack() -> void:
	super()
	if alone:
		_cooldown *= 0.55 if kind == &"baska" else 0.8


## Danka covers up when she sees a swing coming, more often on her own.
func _react(offset: Vector3) -> void:
	var swinging: bool = player.combat.state == player.combat.State.ATTACK and player.combat.phase == 0
	if swinging and not _seen_attack and kind == &"danka" and offset.length() < 2.3 and randf() < (0.6 if alone else 0.25):
		_guard_time = 0.8
	_seen_attack = swinging


func _shaken(hit: Dictionary, heavy: bool) -> void:
	var strong: bool = heavy or hit.get("counter", false)
	if kind == &"danka" and state == State.GATHER and not strong:
		return
	if _poise > 0.0:
		hit = hit.duplicate()
		hit.erase("finisher")
		heavy = false
		if data.has("sturdy") and strong:
			_stagger(0.95)
			return
	super(hit, heavy)
	if state == State.DOWN:
		_poise = POISE
