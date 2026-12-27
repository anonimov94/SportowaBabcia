extends Node
## Gienia's side of a fight. Buffers input, runs the attack timeline and keeps her
## health and stamina. player.gd applies `drive` and `mobility` to her movement.

signal struck(target: Node3D, hit: Dictionary, result: StringName)
signal hurt(amount: float, result: StringName)
signal weapon_changed
signal defeated
## She has let go of an enemy she lifted.
signal heaved(foe: Node3D)

enum State { FREE, ATTACK, BLOCK, DODGE, STAGGER, DOWN, GRAB }
enum Phase { WINDUP, ACTIVE, RECOVER }

const Weapons := preload("res://combat/weapons.gd")
const Sound := preload("res://core/sound.gd")
const MAX := 100.0
const BUFFER := 0.24
const DODGE_TIME := 0.44
const DODGE_SAFE := 0.32
const DODGE_COST := 20.0
const DODGE_SPEED := 7.4
const REGEN := 32.0
const REGEN_DELAY := 0.65
const COUNTER_WINDOW := 1.3
## Time between two raised guards before the second one can parry. Stops blind tapping.
const GUARD_REST := 0.5
## How much too soon a guard may come up to be called early instead of a plain block.
const ALMOST := 0.35
const ASSIST_RANGE := 2.7
const CATCH_RANGE := 2.1
## Seconds with an enemy overhead. Anyone who hits her in this time breaks the hold.
const LIFT := 0.6
const HEAVE := 0.3
## A throw bends towards a target this close to its line.
const THROW_RANGE := 5.5
const THROW_ANGLE := 0.6

var state := State.FREE
var phase := Phase.WINDUP
var clock := 0.0
var combo := 0
var weapon := Weapons.BAG
## In her left hand.
var spare := Weapons.CANE
## "Pośpiech na autobus" is learnt in the album.
var can_rush := false
## Without weapons she can only dodge and guard.
var unarmed := false
## How hard a blow lands at this moment. The dance floor has a say in it.
var tempo := Callable()
var health := MAX
var stamina := MAX
var counter := 0.0
var parry_window := 0.28
var enabled := true
## Horizontal velocity that replaces walking while attacking, dodging or reeling.
var drive := Vector3.ZERO
var focus: Node3D
var held: Node3D

var _spec := {}
var _hit: Array[Node] = []
var _action := &""
var _action_age := 0.0
var _rested := 0.0
## Time since the guard before this one came up.
var _raised := INF
var _since_raise := INF
## The guard button went down during the current swing.
var _wants_guard := false
var _mercy := 0.0
var _segment := PackedVector3Array()
var _query := PhysicsShapeQueryParameters3D.new()
var _stagger_time := 0.0
## Whose blow she has just turned away.
var _open: Node3D

@onready var body: CharacterBody3D = get_parent()
@onready var gienia := $"../Gienia"


func _ready() -> void:
	_query.shape = SphereShape3D.new()
	_query.collision_mask = 4
	_query.collide_with_areas = true
	_query.collide_with_bodies = false
	gienia.hold(weapon, spare)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not body.control:
		return
	for action in [&"attack_light", &"attack_heavy", &"dodge", &"switch_weapon", &"interact"]:
		if event.is_action_pressed(action) and (action == &"dodge" or not unarmed):
			_action = action
			_action_age = 0.0
	if event.is_action_pressed("block"):
		_wants_guard = true
	if event.is_action_pressed("lock_on"):
		focus = null if is_instance_valid(focus) else nearest(14.0, 0.0)


func busy() -> bool:
	return state != State.FREE and state != State.BLOCK


func reset(full := true) -> void:
	_drop()
	state = State.FREE
	drive = Vector3.ZERO
	focus = null
	counter = 0.0
	_mercy = 0.0
	_action = &""
	if full:
		health = MAX
	stamina = MAX
	gienia.relax()


func step(delta: float, direction: Vector3) -> void:
	clock += delta
	_rested += delta
	counter = maxf(0.0, counter - delta)
	_mercy = maxf(0.0, _mercy - delta)
	_action_age += delta
	if _action_age > BUFFER:
		_action = &""
	_since_raise += delta
	if _rested > REGEN_DELAY:
		stamina = minf(MAX, stamina + REGEN * delta * (0.3 if state == State.BLOCK else 1.0))
	if focus and (not is_instance_valid(focus) or not focus.is_in_group("foes")):
		focus = nearest(9.0, 0.0)

	match state:
		State.FREE:
			_choose(direction)
		State.BLOCK:
			if not _choose(direction) and not _guarding():
				_enter(State.FREE)
		State.ATTACK:
			_attack(delta, direction)
		State.DODGE:
			var left := 1.0 - clock / DODGE_TIME
			drive = drive.normalized() * DODGE_SPEED * (0.35 + 0.65 * left)
			gienia.somersault(clock / DODGE_TIME)
			if clock >= DODGE_TIME:
				_enter(State.FREE)
		State.STAGGER:
			drive = drive.move_toward(Vector3.ZERO, delta * 14.0)
			if clock >= _stagger_time:
				_enter(State.FREE)
		State.DOWN:
			drive = drive.move_toward(Vector3.ZERO, delta * 9.0)
			gienia.fall(clock / 0.5)
		State.GRAB:
			_lift(delta, direction)
	gienia.guard(state == State.BLOCK)


func _guarding() -> bool:
	return enabled and body.control and Input.is_action_pressed("block")


func _enter(next: State) -> void:
	_drop()
	if next == State.BLOCK:
		_raised = _since_raise
		_since_raise = 0.0
	state = next
	clock = 0.0
	if next == State.FREE:
		drive = Vector3.ZERO
		combo = 0
		gienia.relax()


func _choose(direction: Vector3) -> bool:
	match _action:
		&"attack_light":
			if can_rush and Vector2(body.velocity.x, body.velocity.z).length() > 5.0 and stamina >= Weapons.RUSH.stamina:
				_spend(Weapons.RUSH.stamina)
				_begin(Weapons.RUSH, 0)
				return true
			return _light(0)
		&"attack_heavy":
			var heavy: Dictionary = Weapons.DATA[weapon].heavy
			_action = &""
			if _spend(heavy.stamina):
				_begin(heavy, 0)
				return true
		&"dodge":
			return _dodge(direction)
		&"switch_weapon":
			_action = &""
			var other := spare
			spare = weapon
			weapon = other
			gienia.hold(weapon, spare)
			Sound.play(&"swap", null, -6)
			weapon_changed.emit()
		&"interact":
			_action = &""
			var foe := catch()
			if foe:
				_grab(foe)
				return true
	if state == State.FREE and _guarding():
		_enter(State.BLOCK)
		return true
	return false


## A light blow. Some weapons are heavy enough to tire her even then.
func _light(index: int) -> bool:
	var spec: Dictionary = Weapons.DATA[weapon].light[index]
	_action = &""
	if spec.has("cost") and not _spend(spec.cost):
		return false
	_begin(spec, index)
	return true


## The enemy she could lift right now: his blow was just turned away and he still reels.
func catch() -> Node3D:
	if counter <= 0.0 or (state != State.FREE and state != State.BLOCK) or not is_instance_valid(_open):
		return null
	if not _open.catchable() or _open.global_position.distance_to(body.global_position) > CATCH_RANGE:
		return null
	return _open


func _grab(foe: Node3D) -> void:
	_enter(State.GRAB)
	drive = Vector3.ZERO
	counter = 0.0
	held = foe
	foe.caught(self)
	Sound.play(&"dodge", null, -4)


## Whatever ends the hold before the throw, the enemy gets back on his feet unhurt.
func _drop() -> void:
	if is_instance_valid(held):
		held.let_go()
	held = null


func _lift(delta: float, direction: Vector3) -> void:
	if clock < LIFT:
		if not is_instance_valid(held):
			_enter(State.FREE)
			return
		if not direction.is_zero_approx():
			gienia.rotation.y = rotate_toward(gienia.rotation.y, atan2(-direction.x, -direction.z), delta * 9.0)
		gienia.lift(smoothstep(0.0, 0.3, clock), 0.0)
		return
	if is_instance_valid(held):
		var foe := held
		held = null
		var way := _throw_line()
		gienia.rotation.y = atan2(-way.x, -way.z)
		foe.hurled(way)
		Sound.play(&"whoosh_cane")
		heaved.emit(foe)
	var t := (clock - LIFT) / HEAVE
	gienia.lift(1.0 - smoothstep(0.55, 1.0, t), smoothstep(0.0, 0.4, t))
	if t >= 1.0:
		_enter(State.FREE)


## Straight ahead, or towards another enemy or a pile of cartons close to that line.
func _throw_line() -> Vector3:
	var ahead: Vector3 = -gienia.global_basis.z
	var best := ahead
	var closest := THROW_ANGLE
	for target: Node3D in get_tree().get_nodes_in_group(&"foes") + get_tree().get_nodes_in_group(&"cartons"):
		var offset := target.global_position - body.global_position
		offset.y = 0
		if target.get("burst") or offset.length() > THROW_RANGE or offset.length() < 0.6:
			continue
		if ahead.angle_to(offset) < closest:
			closest = ahead.angle_to(offset)
			best = offset.normalized()
	return best


func _spend(cost: float) -> bool:
	if stamina < cost:
		Sound.play(&"tired", null, -5)
		return false
	stamina -= cost
	_rested = 0.0
	return true


func _dodge(direction: Vector3) -> bool:
	_action = &""
	if not _spend(DODGE_COST):
		return false
	_enter(State.DODGE)
	var back: Vector3 = gienia.global_basis.z
	drive = back if direction.is_zero_approx() else direction.normalized()
	# Backwards she flips. In any other direction she turns and rolls.
	gienia.flip_back = drive.dot(back) > 0.7
	if not gienia.flip_back:
		gienia.rotation.y = atan2(-drive.x, -drive.z)
	Sound.play(&"dodge", null, -4)
	return true


func _begin(spec: Dictionary, step_index: int) -> void:
	_action = &""
	_wants_guard = false
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	_enter(State.ATTACK)
	combo = step_index
	phase = Phase.WINDUP
	_spec = spec
	_hit.clear()
	var target := focus if is_instance_valid(focus) else nearest(ASSIST_RANGE, 0.25)
	var ahead: Vector3 = -gienia.global_basis.z
	# Out of a run she carries her speed into the blow.
	var reach: float = spec.lunge + maxf(0.0, speed - 2.0) * 0.3
	if spec.has("ram"):
		ahead = Vector3(body.velocity.x, 0, body.velocity.z).normalized()
		reach = spec.lunge
	elif target:
		var offset := target.global_position - body.global_position
		offset.y = 0
		ahead = offset.normalized()
		reach = clampf(offset.length() - 0.95, 0.0, reach)
	drive = ahead * reach / (spec.windup + spec.active)
	_segment.clear()


func _attack(delta: float, direction: Vector3) -> void:
	if _wants_guard and phase != Phase.ACTIVE and _guarding():
		drive = Vector3.ZERO
		gienia.relax()
		_enter(State.BLOCK)
		return
	var length: float = [_spec.windup, _spec.active, _spec.recover][phase]
	if phase != Phase.RECOVER and not drive.is_zero_approx():
		var heading := atan2(-drive.x, -drive.z)
		gienia.rotation.y = rotate_toward(gienia.rotation.y, heading, delta * 26.0)
	gienia.strike(_spec, phase, minf(1.0, clock / length))
	if phase == Phase.ACTIVE:
		_sweep()
	if phase == Phase.RECOVER:
		drive = Vector3.ZERO
		if _action == &"dodge" and _dodge(direction):
			return
		var lights: Array = Weapons.DATA[weapon].light
		if _action == &"attack_light" and not _spec.has("heavy") and combo + 1 < lights.size() and clock > length * 0.35:
			if _light(combo + 1):
				return
	if clock >= length:
		clock = 0.0
		if phase == Phase.RECOVER:
			_enter(State.FREE)
		else:
			phase = (phase + 1) as Phase
			if phase == Phase.ACTIVE:
				Sound.play(Weapons.DATA[weapon].sound, null, -5)


# Follow the weapon between physics frames, so a fast swing can't skip a target.
func _sweep() -> void:
	var now: PackedVector3Array = gienia.weapon_segment()
	if _segment.is_empty():
		_segment = now
	var space := body.get_world_3d().direct_space_state
	if _spec.has("ram"):
		# Shoulder first: whoever touches her goes down.
		_query.shape.radius = _spec.ram
		_query.transform.origin = body.global_position + Vector3.UP * 0.9
		for found in space.intersect_shape(_query, 8):
			_land(found.collider.get_parent())
		return
	_query.shape.radius = Weapons.DATA[weapon].radius
	for i in 3:
		var t := (i + 1) / 3.0
		var grip := _segment[0].lerp(now[0], t)
		var head := _segment[1].lerp(now[1], t)
		for along in [0.4, 0.7, 1.0]:
			_query.transform.origin = grip.lerp(head, along)
			for found in space.intersect_shape(_query, 8):
				_land(found.collider.get_parent())
	_segment = now


func _land(target: Node) -> void:
	if target == body or target in _hit or not target.has_method("take_hit"):
		return
	_hit.append(target)
	var hit := {
		"damage": _spec.damage * (2.0 if counter > 0.0 else 1.0),
		"push": _spec.push,
		"from": body.global_position,
		"heavy": _spec.has("heavy"),
		"finisher": combo + 1 == Weapons.DATA[weapon].light.size(),
		"weapon": weapon,
		"sound": Weapons.DATA[weapon].hit,
		"counter": counter > 0.0,
	}
	for effect in ["stun", "fells", "breaks"]:
		if _spec.has(effect):
			hit[effect] = _spec[effect]
	if tempo.is_valid():
		hit.damage *= tempo.call()
	var result: StringName = target.take_hit(hit)
	if result == &"none":
		return
	counter = 0.0
	stamina = minf(MAX, stamina + _spec.get("refund", 0.0))
	struck.emit(target, hit, result)


## Prefer the closest target, weighted by how far she'd have to turn.
func nearest(reach: float, turn_cost: float) -> Node3D:
	var best: Node3D
	var score := reach
	var facing: Vector3 = -gienia.global_basis.z
	for foe: Node3D in get_tree().get_nodes_in_group("foes"):
		var offset := foe.global_position - body.global_position
		offset.y = 0
		var cost := offset.length() + facing.angle_to(offset) * turn_cost
		if offset.length() < reach and cost < score + turn_cost * PI:
			if not best or cost < score:
				best = foe
				score = cost
	return best


## Whoever is going to hit her first.
func attacker(reach := 4.0) -> Node3D:
	var first: Node3D
	var soonest := INF
	for foe: Node3D in get_tree().get_nodes_in_group("foes"):
		if foe.get("threat") and foe.global_position.distance_to(body.global_position) < reach:
			var eta: float = foe.time_to_impact()
			if eta < soonest:
				soonest = eta
				first = foe
	return first


## Returns what the blow did: hit, blocked, broken, parried, dodged or none. The
## `hurt` signal also tells an early guard from a plain block.
## She can neither run nor hit back just now.
func reeling() -> bool:
	return state == State.STAGGER or state == State.DOWN


func take_hit(hit: Dictionary) -> StringName:
	if state == State.DOWN or not enabled:
		return &"none"
	if state == State.DODGE and clock < DODGE_SAFE:
		return &"dodged"
	if _mercy > 0.0:
		return &"none"
	var away := body.global_position - (hit.from as Vector3)
	away.y = 0
	away = away.normalized()
	var facing: Vector3 = -gienia.global_basis.z
	# An open umbrella keeps out water and sound, which nothing else can stop.
	var holds: bool = not hit.get("unblockable", false) or (hit.get("splash", false) and Weapons.DATA[weapon].has("shelter"))
	if state == State.BLOCK and facing.dot(-away) > 0.1 and holds:
		var rested := _raised > GUARD_REST
		if clock < parry_window and rested:
			counter = COUNTER_WINDOW
			_open = hit.get("by")
			# The next blow, from somebody else, may come right away.
			_since_raise = INF
			stamina = minf(MAX, stamina + 15.0)
			hurt.emit(0.0, &"parried")
			return &"parried"
		stamina = maxf(0.0, stamina - hit.damage * 0.9 * Weapons.DATA[weapon].get("guard", 1.0))
		_rested = 0.0
		if stamina > 0.0:
			body.velocity += away * hit.push * 0.6
			hurt.emit(0.0, &"early" if clock < parry_window + ALMOST and rested else &"blocked")
			return &"blocked"
		_wound(hit.damage * 0.5, away, 0.95, hit.push)
		hurt.emit(hit.damage * 0.5, &"broken")
		return &"broken"
	_wound(hit.damage, away, 0.62 if hit.get("heavy", false) else 0.3, hit.push)
	hurt.emit(hit.damage, &"hit")
	return &"hit"


## She trips over something. Nobody gets hurt, only the clock suffers.
func stumble(time: float, forward: Vector3) -> void:
	_action = &""
	_enter(State.STAGGER)
	_stagger_time = time
	drive = forward * 3.0
	gienia.flinch(1.0)


func _wound(damage: float, away: Vector3, reel: float, push: float) -> void:
	health = maxf(0.0, health - damage)
	_action = &""
	_enter(State.DOWN if health <= 0.0 else State.STAGGER)
	gienia.relax()
	_stagger_time = reel
	_mercy = reel + 0.4
	drive = away * push
	gienia.flinch(1.0)
	if state == State.DOWN:
		defeated.emit()
