extends Node3D
## The night train behind the market. A bell and red lamps warn of it. It drowns every step
## on the square, and whoever stands on the tracks is swept aside.

signal swept(who: Node3D)

const Sound := preload("res://core/sound.gd")
const Neon := preload("res://world/neon.gd")
const EVERY := 15.0
const WARNING := 2.6
const SPEED := 17.0
const CARS := 3
const LONG := 6.6
const WIDE := 2.5
## Where the front starts and where the tail disappears, both inside a tunnel.
const FROM := 24.0
const TO := -21.0
const DAMAGE := 28.0
const PAINT := [Color("c8323c"), Color("f1e4c4"), Color("2a3350")]

## Seconds since the last train was gone.
var clock := 5.0
var player: CharacterBody3D
var squad: Node
## The lamps blink and the bell rings.
var warning: bool:
	get:
		return clock > EVERY - WARNING
## Nobody hears anything else.
var loud: bool:
	get:
		return clock > EVERY - 0.6

var _cars: Array[Node3D] = []
var _lamps: Array[StandardMaterial3D] = []
var _swept: Array[Node3D] = []
var _dings := 0


static func create(parent: Node3D, at: Vector3) -> Node3D:
	var train: Node3D = new()
	train.position = at
	parent.add_child(train)
	return train


func _ready() -> void:
	for i in CARS:
		var car := Node3D.new()
		_build(car, i)
		car.visible = false
		add_child(car)
		_cars.append(car)
	# Warning lamps on the fence, one at each end of the way.
	for z in [8.2, -3.0]:
		_block(self, Vector3(-3.05, 1.35, z), Vector3(0.12, 2.7, 0.12), PAINT[2])
		_block(self, Vector3(-3.0, 2.6, z), Vector3(0.14, 0.36, 0.72), Color("15182a"))
		for side in [-1, 1]:
			var lamp := _block(self, Vector3(-2.91, 2.6, z + side * 0.18), Vector3(0.06, 0.2, 0.2), Color("4a1a20"), true)
			_lamps.append(lamp.material_override)


func _build(car: Node3D, index: int) -> void:
	var long := LONG - 0.3
	_block(car, Vector3(0, 0.55, 0), Vector3(WIDE - 0.3, 0.5, long - 0.6), PAINT[2])
	_block(car, Vector3(0, 1.35, 0), Vector3(WIDE, 1.2, long), PAINT[0])
	_block(car, Vector3(0, 2.35, 0), Vector3(WIDE - 0.04, 0.9, long - 0.04), PAINT[1])
	_block(car, Vector3(0, 2.95, 0), Vector3(WIDE - 0.1, 0.34, long - 0.1), PAINT[2])
	for side in [-1, 1]:
		for i in 5:
			_block(car, Vector3(side * (WIDE / 2 + 0.005), 2.32, (i - 2) * 1.18), Vector3(0.04, 0.62, 0.86), Color("ffe0a0"), true)
		_block(car, Vector3(side * (WIDE / 2 + 0.01), 1.55, 0), Vector3(0.03, 0.12, long), PAINT[1])
	if index:
		return
	var front := -long / 2
	_block(car, Vector3(0, 2.32, front - 0.01), Vector3(WIDE - 0.5, 0.7, 0.05), Color("ffe9b8"), true)
	for side in [-1, 1]:
		_block(car, Vector3(side * 0.8, 1.15, front - 0.03), Vector3(0.36, 0.26, 0.08), Color("fff8e0"), true)
		var halo: MeshInstance3D = Neon.glow(Vector2(3.0, 3.0), Color("ffe9b8", 0.7))
		halo.position = Vector3(side * 0.8, 1.15, front - 0.12)
		halo.material_override.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		car.add_child(halo)
	var number := Label3D.new()
	number.text = "73"
	number.font_size = 96
	number.pixel_size = 0.007
	number.position = Vector3(0, 1.5, front - 0.06)
	number.rotation.y = PI
	number.modulate = PAINT[1]
	number.outline_size = 0
	car.add_child(number)


func _block(parent: Node3D, at: Vector3, size: Vector3, tint: Color, unlit := false) -> MeshInstance3D:
	var block := MeshInstance3D.new()
	block.mesh = BoxMesh.new()
	block.mesh.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	if unlit:
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		block.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	block.material_override = paint
	block.position = at
	parent.add_child(block)
	return block


func _physics_process(delta: float) -> void:
	var before := clock
	clock += delta
	if warning:
		var dings := int((clock - EVERY + WARNING) * 2.0)
		if dings != _dings and clock < EVERY + 1.0:
			_dings = dings
			Sound.play(&"bell", to_global(Vector3(-3.0, 2.0, 8.0 if dings % 2 else -3.0)), -17, 0.0)
		for i in _lamps.size():
			_lamps[i].albedo_color = Color("ff3b30") if (i + int(clock * 2.0)) % 2 else Color("4a1a20")
	if before < EVERY - 0.6 and clock >= EVERY - 0.6:
		_swept.clear()
		Sound.play(&"horn", to_global(Vector3(0, 2, 13)), -12, 0.02)
		Sound.play(&"train", to_global(Vector3(0, 1, 0)), -7, 0.02)
	var front := _front()
	for i in _cars.size():
		_cars[i].position.z = front + (i + 0.5) * LONG
		_cars[i].visible = clock > EVERY and absf(_cars[i].position.z) < FROM
	if clock > EVERY:
		_sweep(player)
		for foe in squad.members if squad else []:
			_sweep(foe)
	if front + CARS * LONG < TO:
		clock = 0.0
		_dings = 0
		for lamp in _lamps:
			lamp.albedo_color = Color("4a1a20")


func _front() -> float:
	return FROM - maxf(0.0, clock - EVERY) * SPEED


## Seconds until the next train starts.
func until() -> float:
	return maxf(0.0, EVERY - clock)


## Is it going past this point of the way right now?
func passing(z: float) -> bool:
	var along := z - global_position.z - _front()
	return clock > EVERY and along > -0.4 and along < CARS * LONG + 0.4


func _sweep(who: CharacterBody3D) -> void:
	if not who or not passing(who.global_position.z) or absf(who.global_position.x - global_position.x) > WIDE / 2 + 0.2:
		return
	# Aside, towards the fence. Nobody ends up under the wheels.
	who.move_and_collide(Vector3.LEFT * 0.22)
	if who in _swept:
		return
	_swept.append(who)
	Sound.play(&"crash", who.global_position, -5)
	swept.emit(who)
	who.take_hit({"damage": DAMAGE * (squad.damage_scale if who == player and squad else 1.0), "push": 4.0, "heavy": true, "unblockable": true, "counter": true,
			"from": who.global_position + Vector3.RIGHT})
