extends CharacterBody3D
## One member of a squad. The squad decides who may attack. This script moves the
## body, plays the attack timeline and answers Gienia's blows.

signal beaten(foe: Node3D)
signal wounded(foe: Node3D, amount: float, result: StringName)
## The end of a throw: against the floor, a wall or cartons.
signal landed(foe: Node3D, on: StringName)

enum State { IDLE, APPROACH, WINDUP, STRIKE, RECOVER, RETREAT, STAGGER, DOWN, RISE, OUT, CHARGE_WINDUP, CHARGE, DAZED, HELD, THROWN, RING, GATHER }

const Kinds := preload("res://enemies/kinds.gd")
const Thug := preload("res://enemies/thug.gd")
const Sound := preload("res://core/sound.gd")
const Tell := preload("res://combat/tell.gd")
const REPATH := 0.2
const OVERHEAD := 1.48
const FLY_SPEED := 8.6
const FLY_TIME := 0.6
const LANDING := {&"floor": 16.0, &"wall": 24.0, &"cartons": 32.0}
## What a flying body does to everyone it knocks over.
const BOWL := {"damage": 12.0, "push": 4.0, "heavy": true, "counter": true}

var kind := &"napastnik"
var data := {}
var state := State.IDLE
var clock := 0.0
var health := 1.0
var max_health := 1.0
var damage_scale := 1.0
var player: CharacterBody3D
var squad: Node
var figure: Node3D
## True from the start of a visible wind-up until the blow is over.
var threat := false
## True from the flash that calls for a guard until the blow is over.
var cue: bool:
	get:
		return tell.cue
var tell: Node3D
var awake := false
## What he does until he notices Gienia. Returns the wished velocity.
var beat := Callable()

var _cooldown := 0.0
var _step_index := 0
var _spec := {}
var _done := false
## What the last blow did to Gienia, empty if it met nobody.
var _outcome := &""
var _reel := 0.0
var _guard_time := 0.0
var _seen_attack := false
var _streak := 0
var _scared := false
var _path := PackedVector3Array()
var _path_age := INF
var _drift := 0.0
var _push := Vector3.ZERO
var _stars := Node3D.new()
var _holder: Node
var _flight := Vector3.ZERO
var _bowled: Array[Node3D] = []
## He lands on his back, so he does not fall over first.
var _flat := false
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready() -> void:
	data = Kinds.DATA[kind]
	max_health = data.health * max_health
	health = max_health
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(67.0)
	floor_snap_length = 0.21
	_capsule(self, 0.33)
	var hurtbox := Area3D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 4
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	add_child(hurtbox)
	_capsule(hurtbox, 0.3)
	figure = Thug.new()
	figure.kind = kind
	figure.scale = Vector3.ONE * data.size
	add_child(figure)
	_decorate()
	add_to_group("foes")
	_drift = randf() * TAU


func _capsule(parent: Node3D, radius: float) -> void:
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = radius * data.size
	shape.height = 1.65 * data.size
	collider.shape = shape
	collider.position.y = shape.height / 2.0
	parent.add_child(collider)


func _decorate() -> void:
	tell = Tell.new(2.02 * data.size + 0.22)
	add_child(tell)
	var gold := StandardMaterial3D.new()
	gold.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gold.albedo_color = Color("ffd23f")
	for i in 4:
		var star := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(0.11, 0.11, 0.04)
		prism.material = gold
		star.mesh = prism
		star.position = Vector3(0.3, 0, 0).rotated(Vector3.UP, i * TAU / 4)
		_stars.add_child(star)
	_stars.visible = false
	add_child(_stars)


## Noticing Gienia takes a moment, so nobody swings in the same instant.
func rouse() -> void:
	if not awake:
		awake = true
		_cooldown = randf_range(0.5, 1.1)


func _physics_process(delta: float) -> void:
	clock += delta
	_cooldown = maxf(0.0, _cooldown - delta)
	_guard_time = maxf(0.0, _guard_time - delta)
	_push = _push.move_toward(Vector3.ZERO, delta * 16.0)
	if state == State.HELD:
		_dangle(delta)
		return
	var wish := Vector3.ZERO
	if player and state != State.OUT:
		wish = _think(delta)
	elif state == State.OUT:
		figure.fall(1.0 if _flat else minf(1.0, clock / 0.45))
		_stars.visible = clock > 0.5 and clock < 6.0
		_stars.rotation.y += delta * 4.0
	velocity.x = wish.x + _push.x
	velocity.z = wish.z + _push.z
	if not is_on_floor():
		velocity.y -= _gravity * delta
	move_and_slide()
	var speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	figure.guard(shielded())
	figure.update_motion(0.0 if state >= State.DOWN and state <= State.OUT or state == State.THROWN else speed / data.size, delta)
	if threat:
		tell.track(time_to_impact(), figure.fist(), delta)
	else:
		tell.rest()


func _think(delta: float) -> Vector3:
	var offset := player.global_position - global_position
	offset.y = 0
	match state:
		State.IDLE:
			if awake:
				_enter(State.APPROACH)
			elif beat.is_valid():
				return beat.call(delta)
		State.APPROACH:
			_face(offset, delta * 9.0)
			_react(offset)
			return _approach(offset, delta)
		State.WINDUP, State.STRIKE, State.RECOVER:
			return _attack(offset, delta)
		State.RETREAT:
			_face(offset, delta * 9.0)
			if clock >= _reel:
				_enter(State.APPROACH)
			return _travel(global_position - offset.normalized() * 2.0, data.speed * 0.8, delta)
		State.STAGGER:
			if clock >= _reel:
				_recover()
		State.DOWN:
			figure.fall(1.0 if _flat else minf(1.0, clock / 0.4))
			if clock > 1.25:
				_enter(State.RISE)
		State.RISE:
			figure.fall(1.0 - clock / 0.55)
			if clock >= 0.55:
				figure.relax()
				_recover()
		State.THROWN:
			return _fly(delta)
	return Vector3.ZERO


func _recover() -> void:
	_cooldown = maxf(_cooldown, 0.35)
	_enter(State.APPROACH)


func _enter(next: State) -> void:
	state = next
	clock = 0.0
	threat = next in [State.WINDUP, State.STRIKE, State.CHARGE_WINDUP, State.CHARGE]
	if next in [State.APPROACH, State.STAGGER, State.DOWN, State.RETREAT, State.OUT, State.DAZED, State.HELD, State.THROWN]:
		if squad and next != State.APPROACH:
			squad.release(self)
		figure.relax()
	if next in [State.DOWN, State.OUT, State.THROWN]:
		figure.fall(1.0 if _flat else 0.0)
	else:
		_flat = false


func _face(direction: Vector3, amount: float) -> void:
	if direction.length() > 0.05:
		figure.rotation.y = rotate_toward(figure.rotation.y, atan2(-direction.x, -direction.z), amount)


func _approach(offset: Vector3, delta: float) -> Vector3:
	var distance := offset.length()
	if _cooldown <= 0.0 and squad.grants(self):
		var spec: Dictionary = data.combo[0]
		if distance < spec.reach + spec.lunge * 0.6:
			_wind_up(0)
			return Vector3.ZERO
		return _travel(player.global_position, data.speed, delta)
	# Waiting for a turn: keep moving around her and look for an open side.
	_drift += delta * (0.9 if data.has("flanker") else 0.45)
	var bearing: Vector3 = squad.bearing(self)
	var spot := player.global_position + bearing.rotated(Vector3.UP, 0.42 * sin(_drift)) * float(data.ring)
	return _travel(spot, data.speed * 0.72, delta)


## The attacker reads the start of Gienia's swing and sometimes covers up or hops back.
func _react(offset: Vector3) -> void:
	var swinging: bool = player.combat.state == player.combat.State.ATTACK and player.combat.phase == 0
	if swinging and not _seen_attack and offset.length() < 2.0 and kind == &"napastnik":
		var roll := randf()
		if roll < 0.24:
			_guard_time = 0.7
		elif roll < 0.4:
			_reel = 0.4
			_enter(State.RETREAT)
	_seen_attack = swinging


func _wind_up(index: int) -> void:
	_step_index = index
	_spec = data.combo[index]
	_done = false
	_outcome = &""
	_enter(State.WINDUP)
	tell.rest()
	Sound.play(&"warn", global_position, -9)


func _attack(offset: Vector3, delta: float) -> Vector3:
	var phase := state - State.WINDUP
	var length: float = [_spec.windup, _spec.active, _spec.recover][phase]
	figure.strike(_spec, phase, minf(1.0, clock / length))
	var forward: Vector3 = -figure.global_basis.z.normalized()
	var move := Vector3.ZERO
	if state == State.WINDUP:
		# Commit to a direction shortly before the blow, so a side-step works.
		if clock < length - 0.16:
			_face(offset, delta * 7.0)
		if clock > length * 0.6 and offset.length() > 1.0:
			move = forward * _spec.lunge / (length * 0.4)
	elif state == State.STRIKE and not _done:
		_done = _try_hit(offset, forward)
	if clock >= length and state != State.STAGGER:
		match state:
			State.WINDUP:
				Sound.play(&"whoosh_bag", global_position, -7)
				_enter(State.STRIKE)
			State.STRIKE:
				if _step_index + 1 < data.combo.size() and offset.length() < 2.0:
					_wind_up(_step_index + 1)
				else:
					_enter(State.RECOVER)
			State.RECOVER:
				_finish_attack()
	return move


func _finish_attack() -> void:
	_cooldown = data.cooldown * randf_range(0.8, 1.35)
	squad.release(self)
	if data.retreat > 0.0:
		_reel = data.retreat
		_enter(State.RETREAT)
	else:
		_enter(State.APPROACH)


func _try_hit(offset: Vector3, forward: Vector3) -> bool:
	if offset.length() > _spec.reach or forward.angle_to(offset) > deg_to_rad(52.0):
		return false
	var result: StringName = player.take_hit({
		"damage": _spec.damage * damage_scale,
		"push": _spec.push,
		"from": global_position,
		"by": self,
		"heavy": _spec.has("heavy"),
		"unblockable": _spec.has("unblockable"),
	})
	_outcome = result
	if result == &"parried":
		_push = -forward * 2.5
		_stagger(1.35)
	return true


func time_to_impact() -> float:
	if state == State.WINDUP:
		return _spec.windup - clock
	return 0.0 if state == State.STRIKE else INF


## Would this attack reach a character who does nothing?
func threatens(target: Node3D) -> bool:
	if state != State.WINDUP and state != State.STRIKE:
		return false
	return time_to_impact() < 0.4 and global_position.distance_to(target.global_position) < _spec.reach + _spec.lunge


## A shield covers the front unless he is busy hitting or reeling.
func shielded() -> bool:
	if _guard_time > 0.0 and state == State.APPROACH:
		return true
	return data.has("shield") and (state == State.IDLE or state == State.APPROACH) and awake


func take_hit(hit: Dictionary) -> StringName:
	if state in [State.DOWN, State.RISE, State.OUT, State.HELD, State.THROWN]:
		return &"none"
	var surprised := not awake
	if squad:
		squad.alert()
	rouse()
	var away: Vector3 = global_position - hit.from
	away.y = 0
	away = away.normalized()
	var forward: Vector3 = -figure.global_basis.z.normalized()
	var heavy: bool = hit.get("heavy", false)
	if shielded() and forward.dot(-away) > 0.35 and not heavy and not hit.get("counter", false) and not hit.get("breaks", false):
		_push = away * hit.push * 0.5
		Sound.play(&"block", global_position)
		wounded.emit(self, 0.0, &"blocked")
		return &"blocked"
	var amount: float = hit.damage * _weakness() * (1.5 if surprised else 1.0)
	health = maxf(0.0, health - amount)
	_push = away * hit.push / data.size
	figure.flinch(1.0)
	Sound.play(hit.get("sound", &"hit_bag"), global_position)
	wounded.emit(self, amount, &"hit")
	if health <= 0.0:
		_push = away * (hit.push + 2.0)
		_knock_out()
		return &"hit"
	_shaken(hit, heavy)
	return &"hit"


func _knock_out() -> void:
	_enter(State.OUT)
	remove_from_group("foes")
	$Hurtbox.collision_layer = 0
	Sound.play(&"fall", global_position)
	beaten.emit(self)


# --- Lifted and thrown ---------------------------------------------------------

func catchable() -> bool:
	return state == State.STAGGER and not data.has("anchored") and health > 0.0


func caught(holder: Node) -> void:
	_holder = holder
	_push = Vector3.ZERO
	velocity = Vector3.ZERO
	_enter(State.HELD)
	tell.rest()


## Over her head he lies across her hands and kicks.
func _dangle(delta: float) -> void:
	if not is_instance_valid(_holder) or _holder.held != self:
		let_go()
		return
	var up := smoothstep(0.0, 0.32, clock)
	var to: Vector3 = _holder.body.global_position
	global_position = global_position.lerp(to, 1.0 - exp(-delta * 16.0))
	figure.rotation.y = rotate_toward(figure.rotation.y, _holder.gienia.rotation.y + PI / 2.0, delta * 14.0)
	figure.fall(up)
	figure.update_motion(0.0, delta)
	_hang(OVERHEAD * up, up)
	figure.rotation.z = 0.12 * sin(clock * 17.0) * up


## A lying figure stretches from its soles. Shift it, so its middle is above the body.
func _hang(height: float, flat: float) -> void:
	figure.position = Vector3.UP * height - figure.basis.z.normalized() * 0.82 * data.size * flat


func let_go() -> void:
	if state != State.HELD:
		return
	_stand_apart()
	_stagger(0.6)


func _stand_apart() -> void:
	figure.position = Vector3.ZERO
	figure.rotation.z = 0.0
	if player:
		_push = -player.gienia.global_basis.z * 3.5


func hurled(way: Vector3) -> void:
	_flight = way
	_bowled.clear()
	_flat = true
	global_position = _holder.body.global_position
	_enter(State.THROWN)


func _fly(delta: float) -> Vector3:
	var t := minf(1.0, clock / FLY_TIME)
	figure.rotation.y = rotate_toward(figure.rotation.y, atan2(_flight.x, _flight.z), delta * 16.0)
	figure.rotation.z = lerpf(figure.rotation.z, 0.0, 0.2)
	_hang(OVERHEAD * (1.0 - t * t), 1.0)
	for other: Node3D in squad.members if squad else []:
		if other == self or other in _bowled or other.health <= 0.0 or global_position.distance_to(other.global_position) > 1.05:
			continue
		_bowled.append(other)
		var hit := BOWL.duplicate()
		hit["from"] = global_position - _flight
		other.take_hit(hit)
	for i in get_slide_collision_count():
		if clock > 0.02 and get_slide_collision(i).get_normal().dot(-_flight) > 0.5:
			_land(&"wall")
			return Vector3.ZERO
	if t >= 1.0:
		_land(&"floor")
		return Vector3.ZERO
	return _flight * FLY_SPEED


func into_cartons() -> void:
	if state == State.THROWN:
		_land(&"cartons")


func _land(on: StringName) -> void:
	# He lies where the picture shows him: his soles are the new middle of the body.
	var slip := figure.position * Vector3(1, 0, 1)
	figure.position = Vector3.ZERO
	figure.rotation.z = 0.0
	move_and_collide(slip)
	var amount: float = LANDING[on]
	health = maxf(0.0, health - amount)
	wounded.emit(self, amount, &"hit")
	landed.emit(self, on)
	if health <= 0.0:
		_knock_out()
	else:
		_enter(State.DOWN)
		Sound.play(&"fall", global_position)


func _weakness() -> float:
	return 1.0


func _shaken(hit: Dictionary, heavy: bool) -> void:
	var sturdy: bool = data.has("sturdy")
	var tripped: bool = data.has("flanker") and hit.get("weapon") == &"cane"
	if tripped or (not sturdy and (heavy or hit.get("finisher", false) or hit.get("fells", false))) or (sturdy and heavy and hit.get("counter", false)):
		_enter(State.DOWN)
		Sound.play(&"fall", global_position, -4)
		return
	# Only heavy blows and counters interrupt a sturdy enemy in the middle of a swing.
	if sturdy and state in [State.WINDUP, State.STRIKE] and not heavy and not hit.get("counter", false):
		return
	_streak = _streak + 1 if state == State.STAGGER else 1
	if not _scared and health < max_health * 0.4 and data.retreat > 0.0:
		_scared = true
		_reel = 1.4
		_enter(State.RETREAT)
	elif _streak > 4:
		_streak = 0
		_reel = 0.6
		_enter(State.RETREAT)
	else:
		_stagger(maxf(0.95 if heavy else 0.42, 0.0 if sturdy else hit.get("stun", 0.0)))


func _stagger(time: float) -> void:
	_reel = time
	_enter(State.STAGGER)


func _travel(to: Vector3, speed: float, delta: float) -> Vector3:
	_path_age += delta
	if _path_age > REPATH:
		_path_age = 0.0
		var map := get_world_3d().navigation_map
		_path = PackedVector3Array()
		if NavigationServer3D.map_get_iteration_id(map) > 0:
			_path = NavigationServer3D.map_get_path(map, global_position, to, true)
	var next := to
	for point in _path:
		var gap := point - global_position
		gap.y = 0
		if gap.length() > 0.35:
			next = point
			break
	var way := next - global_position
	way.y = 0
	var wish := Vector3.ZERO if way.length() < 0.12 else way.normalized() * minf(speed, way.length() * 6.0)
	return (wish + _spacing()).limit_length(speed)


## Bodies don't collide with each other. Push them apart instead, so nobody climbs or gets stuck.
func _spacing() -> Vector3:
	var push := Vector3.ZERO
	for other: Node3D in squad.members + [player]:
		if other == self or (other != player and other.state == State.OUT):
			continue
		var gap := global_position - other.global_position
		gap.y = 0
		var room := 0.85 if other == player else 1.1
		if gap.length() < room:
			push += gap.normalized() * (room - gap.length()) * 6.0
	return push
