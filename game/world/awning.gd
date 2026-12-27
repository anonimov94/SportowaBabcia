extends Node3D
## A market awning with a crank. After 1.2 s of turning, its cloth comes down on three sides.
## For six seconds nobody outside can see who stands in its shadow, and a sister caught under
## it loses a moment. It does nothing beyond the shadow. A blow or a step away stops the crank.

enum State { ROLLED, CRANKING, DOWN, ROLLING, RESTING }

const Sound := preload("res://core/sound.gd")
const Spot := preload("res://world/spot.gd")
const TURNING := 1.2
const COVER := 6.0
const ROLL_UP := 0.8
const REST := 9.0
const TANGLED := 1.5
## Half of the shadow, in metres.
const SHADOW := Vector2(1.7, 1.9)
const HEIGHT := 2.5
const CRANK_AT := Vector3(-0.9, 0, 1.45)
const TURN := {"from": Vector2(-0.35, 0.35), "to": Vector2(0.25, -0.5), "folded": 0.9, "bend": 0.1}
const STRIPES := [Color("f1dfb8"), Color("3f9c95")]

var state := State.ROLLED
var clock := 0.0
var spot: Marker3D
## The awning is ready to work only while the fight goes on.
var in_use := false
var _player: CharacterBody3D
var _duet: Node
var _cloth: MeshInstance3D
var _roll: MeshInstance3D
var _wheel: Node3D


static func create(parent: Node3D, at: Vector3) -> Node3D:
	var awning: Node3D = new()
	awning.position = at
	parent.add_child(awning)
	return awning


func _ready() -> void:
	_cloth = MeshInstance3D.new()
	_cloth.mesh = _curtain()
	_cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cloth.position.y = HEIGHT
	_cloth.visible = false
	add_child(_cloth)
	_roll = _block(Vector3(SHADOW.x, HEIGHT - 0.12, 0), Vector3(0.24, 0.24, SHADOW.y * 2), STRIPES[0])
	_wheel = Node3D.new()
	_wheel.position = CRANK_AT + Vector3(-0.32, 1.05, 0.5)
	add_child(_wheel)
	for part in [[Vector3.ZERO, Vector3(0.46, 0.08, 0.06)], [Vector3.ZERO, Vector3(0.08, 0.46, 0.06)], [Vector3(0.21, 0, -0.1), Vector3(0.07, 0.07, 0.22)]]:
		var bar := _block(part[0], part[1], Color("d8a13a"))
		remove_child(bar)
		_wheel.add_child(bar)
	spot = Spot.create(self, "Kręć korbą markizy", CRANK_AT, 1.1)
	spot.in_fight = true


func _block(at: Vector3, size: Vector3, tint: Color) -> MeshInstance3D:
	var block := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.roughness = 0.85
	box.material = paint
	block.mesh = box
	block.position = at
	add_child(block)
	return block


## Three sides of striped cloth hanging from their upper edge, so it can fall by scaling.
func _curtain() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners := [Vector3(-SHADOW.x, 0, -SHADOW.y), Vector3(SHADOW.x, 0, -SHADOW.y), Vector3(SHADOW.x, 0, SHADOW.y), Vector3(-SHADOW.x, 0, SHADOW.y)]
	for i in 3:
		var from: Vector3 = corners[i]
		var to: Vector3 = corners[i + 1]
		tool.set_normal((to - from).cross(Vector3.UP).normalized())
		for stripe in 8:
			var a := from.lerp(to, stripe / 8.0)
			var b := from.lerp(to, (stripe + 1) / 8.0)
			tool.set_color(Color(STRIPES[stripe % 2], 0.62))
			var drop := Vector3.DOWN * (HEIGHT - 0.1)
			for corner in [a, b, b + drop, a, b + drop, a + drop]:
				tool.add_vertex(corner)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	paint.roughness = 0.95
	tool.set_material(paint)
	return tool.commit()


func crank(player: CharacterBody3D, duet: Node) -> void:
	if state != State.ROLLED:
		return
	_player = player
	_duet = duet
	if not player.combat.hurt.is_connected(_on_hurt):
		player.combat.hurt.connect(_on_hurt)
	_enter(State.CRANKING)
	Sound.play(&"gate", global_position, -6)


## How much of the turning is done, for the HUD.
func progress() -> float:
	return clock / TURNING if state == State.CRANKING else 0.0


## Is this place behind the cloth?
func hides(at: Vector3) -> bool:
	return state == State.DOWN and shades(at)


func shades(at: Vector3) -> bool:
	var local := to_local(at)
	return absf(local.x) < SHADOW.x and absf(local.z) < SHADOW.y


func _on_hurt(_amount: float, result: StringName) -> void:
	if state == State.CRANKING and result != &"dodged":
		_let_go()


func _let_go() -> void:
	_enter(State.ROLLED)
	if _player.combat.state == _player.combat.State.FREE:
		_player.gienia.relax()


func _enter(next: State) -> void:
	state = next
	clock = 0.0


func _physics_process(delta: float) -> void:
	clock += delta
	spot.enabled = in_use and state == State.ROLLED
	match state:
		State.CRANKING:
			var away: Vector3 = (_player.global_position - spot.global_position) * Vector3(1, 0, 1)
			if away.length() > spot.radius + 0.15 or _player.combat.state != _player.combat.State.FREE:
				_let_go()
				return
			_player.gienia.strike(TURN, 1, 0.5 + 0.5 * sin(clock * 11.0))
			_wheel.rotation.z -= delta * 9.0
			if clock >= TURNING:
				_player.gienia.relax()
				_drop()
		State.DOWN:
			_cloth.scale.y = clampf(clock / 0.16, 0.05, 1.0)
			if clock >= COVER:
				_enter(State.ROLLING)
				Sound.play(&"gate", global_position, -9)
		State.ROLLING:
			_cloth.scale.y = clampf(1.0 - clock / ROLL_UP, 0.05, 1.0)
			_wheel.rotation.z += delta * 9.0
			if clock >= ROLL_UP:
				_cloth.visible = false
				_roll.visible = true
				_enter(State.RESTING)
		State.RESTING:
			if clock >= REST:
				_enter(State.ROLLED)


func _drop() -> void:
	_enter(State.DOWN)
	_cloth.visible = true
	_roll.visible = false
	Sound.play(&"shutter", global_position, -6)
	for foe in _duet.members:
		if foe.health > 0.0 and shades(foe.global_position):
			foe.tangle(TANGLED)
