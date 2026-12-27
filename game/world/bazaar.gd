extends "res://world/builder.gd"
## The square before the cashier's booth at the market under the viaduct, in plain blocks.
## Gienia comes in through the gate on +Z, the booth is on -Z. On her left stands a stall
## with an awning, on her right a rack of baskets. The rest of the market comes later.

const Spot := preload("res://world/spot.gd")
const Awning := preload("res://world/awning.gd")
const Baskets := preload("res://world/baskets.gd")
const CONCRETE := Color("5a6274")
const DARK := Color("3b4254")
const CLOTH := [Color("7e879b"), Color("666f84"), Color("8b8494")]
const FUCHSIA := Color("e8509a")
const HALF := 12.0
const DEEP := 12.0
const DANKA_AT := Vector3(-1.3, 0, -9.0)
const BASKA_AT := Vector3(1.4, 0, -8.6)
const RACK_AT := Vector3(7.4, 0, -6.6)
const CHARGES := 2

var spots := {}
var entries := {"start": [Vector3(2.0, 0, -1.3), 0.0, Vector2(0.0, -0.16)]}
var awning: Node3D
var charges := CHARGES
var _shelves: Array[Node3D] = []
var _fighting := false
var _spilled: Node3D


func _ready() -> void:
	_rng.seed = 17
	_light_up()
	_ground()
	_walls()
	_booth()
	_flush()
	_stalls()
	_viaduct()
	_rack()
	awning = Awning.create(self, Vector3(-8.0, 0, -6.4))
	spots = {
		"rack": Spot.create(self, "Pchnij stojak z koszykami", RACK_AT + Vector3(0, 0, 0.9), 1.6),
		"crank": awning.spot,
	}
	spots.rack.in_fight = true


## Things to use in the fight work only as long as it lasts.
func fight_on(on: bool) -> void:
	_fighting = on
	awning.in_use = on


func _physics_process(_delta: float) -> void:
	spots.rack.enabled = _fighting and charges > 0 and not is_instance_valid(_spilled)


func tip_rack(duet: Node, player: Node3D) -> void:
	if charges == 0 or is_instance_valid(_spilled):
		return
	charges -= 1
	_shelves[charges].visible = false
	var chaser: Node3D = duet.danka if duet.danka.health > 0.0 else duet.baska
	_spilled = Baskets.spill(self, duet, RACK_AT, player.global_position, chaser.global_position)


func _light_up() -> void:
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("0a0e22")
	sky.sky_horizon_color = Color("4a3a66")
	sky.ground_horizon_color = Color("4a3a66")
	sky.ground_bottom_color = Color("0a0d1d")
	sky.sun_angle_max = 0.0
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8792cf")
	environment.ambient_light_energy = 0.6
	environment.fog_enabled = true
	environment.fog_light_color = Color("2a2750")
	environment.fog_density = 0.01
	environment.glow_enabled = true
	environment.glow_intensity = 0.5
	environment.glow_bloom = 0.03
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-56, 30, 0)
	moon.light_color = Color("a9bcff")
	moon.light_energy = 0.55
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 24.0
	add_child(moon)
	for lamp in [[Vector3(-7.6, 3.4, -9.6), 2.6], [Vector3(7.6, 3.4, -9.6), 2.6], [Vector3(0, 3.0, -8.9), 2.8],
			[Vector3(-7.6, 3.4, -2.4), 2.8], [Vector3(7.6, 3.4, -2.4), 2.8], [Vector3(0.6, 3.6, -4.2), 2.2]]:
		_light(lamp[0], Color("ffbf7d"), lamp[1], 7.5)


func _ground() -> void:
	_collision(Vector3(0, -0.25, -DEEP / 2), Vector3(HALF * 2 + 6, 0.5, DEEP + 6))
	for x in 5:
		for z in 3:
			var center := Vector3(-12 + x * 6.0, -0.05, -DEEP / 2 + (z - 1) * 6.0)
			for i in 2:
				for j in 2:
					var tint := Color("454c60").darkened(_rng.randf_range(0.0, 0.1) + 0.07 * ((i + j) % 2))
					_box(center + Vector3(i * 3.0 - 1.5, 0, j * 3.0 - 1.5), Vector3(2.97, 0.1, 2.97), tint)
			_box(center + Vector3.DOWN * 0.02, Vector3(6, 0.1, 6), DARK)
			_flush(0.7)


func _walls() -> void:
	for side in [-1, 1]:
		_solid(Vector3(side * 7.1, 1.4, -DEEP - 0.2), Vector3(10.2, 2.8, 0.4), CONCRETE)
		_box(Vector3(side * 7.1, 2.86, -DEEP - 0.2), Vector3(10.3, 0.14, 0.5), DARK)
	_flush()
	_solid(Vector3(-HALF - 0.2, 1.4, -DEEP / 2), Vector3(0.4, 2.8, DEEP + 0.4), CONCRETE)
	_box(Vector3(-HALF - 0.2, 2.86, -DEEP / 2), Vector3(0.5, 0.14, DEEP + 0.4), DARK)
	_flush()
	# A fence along the tracks. The grate in it belongs to a later evening.
	_collision(Vector3(HALF + 0.1, 1.4, -DEEP / 2), Vector3(0.2, 2.8, DEEP + 0.4))
	for i in 25:
		_box(Vector3(HALF + 0.1, 1.15, -DEEP + i * 0.5), Vector3(0.05, 2.3, 0.05), Color("7d879c"))
	for y in [0.25, 2.2]:
		_box(Vector3(HALF + 0.1, y, -DEEP / 2), Vector3(0.09, 0.09, DEEP), DARK)
	for x in [14.0, 15.4]:
		_box(Vector3(x, 0.08, -DEEP / 2), Vector3(0.1, 0.16, 30), Color("8d96a8"))
	for i in 18:
		_box(Vector3(14.7, 0.02, -20 + i * 1.6), Vector3(2.4, 0.1, 0.4), Color("4a4550"))
	_flush()


## Two locks, two keys.
func _booth() -> void:
	_solid(Vector3(0, 1.45, -DEEP + 0.4), Vector3(4.0, 2.9, 1.6), Color("6d7488"))
	_box(Vector3(0, 3.0, -DEEP + 0.5), Vector3(4.5, 0.2, 2.2), DARK)
	_lit(Vector3(-0.55, 1.75, -DEEP + 1.21), Vector3(1.9, 0.95, 0.04), Color("ffdf9a"))
	for x in [-1.2, -0.55, 0.1]:
		_box(Vector3(x, 1.75, -DEEP + 1.24), Vector3(0.05, 0.95, 0.04), DARK)
	_box(Vector3(-0.55, 1.2, -DEEP + 1.34), Vector3(2.2, 0.08, 0.32), CLOTH[0])
	_box(Vector3(1.35, 1.1, -DEEP + 1.21), Vector3(0.9, 2.1, 0.04), CONCRETE.darkened(0.15))
	for y in [0.95, 1.35]:
		_box(Vector3(1.05, y, -DEEP + 1.25), Vector3(0.16, 0.2, 0.06), Color("d8a13a"))
	_sign("KASA", Vector3(0, 3.45, -DEEP + 1.3), 0.0075, 0.0, Color("ffd98a"))
	_box(Vector3(0, 2.58, -DEEP + 1.22), Vector3(3.7, 0.42, 0.05), FUCHSIA.darkened(0.25))
	_sign("DWIE W CENIE JEDNEJ", Vector3(0, 2.58, -DEEP + 1.26), 0.0038, 0.0)


func _stalls() -> void:
	# A row behind the gate, with their backs to the rest of the market.
	for stall in [[-9.6, 4.2], [-4.6, 4.8], [8.0, 7.2]]:
		_stall(Vector3(stall[0], 0, 0.7), stall[1])
		_flush()
	for x in [-7.25, -1.95, 0.25, 3.95, 11.85]:
		_solid(Vector3(x, 1.2, 0.4), Vector3(0.5 if x != 0.25 else 3.4, 2.4, 0.3) if x != -1.95 else Vector3(0.6, 2.4, 0.3), CONCRETE)
	# The gate is shut behind her.
	_collision(Vector3(2.85, 1.3, 0.4), Vector3(2.0, 2.6, 0.2))
	for i in 8:
		_box(Vector3(2.05 + i * 0.24, 1.2, 0.4), Vector3(0.05, 2.4, 0.05), Color("8d96a8"))
	for y in [0.2, 2.3]:
		_box(Vector3(2.85, y, 0.4), Vector3(1.9, 0.08, 0.08), DARK)
	_flush()
	# The stall under the awning: a counter, posts and a beam for the cloth.
	var at := Vector3(-8.0, 0, -6.4)
	_solid(at + Vector3(-2.7, 0.5, 0), Vector3(1.0, 1.0, 3.4), CLOTH[1])
	_box(at + Vector3(-2.7, 1.04, 0), Vector3(1.15, 0.08, 3.6), CLOTH[0])
	for side in [-1, 1]:
		_solid(at + Vector3(1.72, 1.25, side * 1.95), Vector3(0.12, 2.5, 0.12), DARK)
		_solid(at + Vector3(-1.95, 1.25, side * 1.95), Vector3(0.12, 2.5, 0.12), DARK)
		_box(at + Vector3(-0.4, 2.55, side * 1.95), Vector3(4.6, 0.1, 0.1), DARK)
	for i in 9:
		_box(at + Vector3(-0.9, 2.62, -1.78 + i * 0.445), Vector3(3.6, 0.04, 0.44), CLOTH[i % 2], Vector3(0, 0, -0.03))
	_flush()


func _stall(at: Vector3, wide: float) -> void:
	_solid(at + Vector3(0, 0.5, 0), Vector3(wide, 1.0, 1.1), CLOTH[1])
	_collision(at + Vector3(0, 1.6, 0.4), Vector3(wide, 3.2, 0.3))
	_box(at + Vector3(0, 1.5, 0.45), Vector3(wide, 3.0, 0.1), DARK)
	var count := roundi(wide / 0.6)
	for i in count:
		_box(at + Vector3((i + 0.5) * wide / count - wide / 2, 2.55, -0.2), Vector3(wide / count, 0.05, 1.7), CLOTH[i % 2], Vector3(0.22, 0, 0))
	for i in int(wide / 0.8):
		var spot := at + Vector3(i * 0.8 - wide / 2 + 0.5, 1.12, -0.1)
		_box(spot, Vector3(0.62, 0.22, 0.6), CLOTH[2].darkened(_rng.randf_range(0.0, 0.25)))


## The road overhead: a dark lid and pillars behind the walls.
func _viaduct() -> void:
	_box(Vector3(0, 10.4, -14.5), Vector3(60, 1.2, 11), DARK.darkened(0.25))
	_box(Vector3(0, 11.3, -9.2), Vector3(60, 0.7, 0.25), CONCRETE)
	for i in 7:
		_box(Vector3(-24 + i * 8.0, 12.6, -9.4), Vector3(0.12, 2.4, 0.12), DARK)
		_lit(Vector3(-24 + i * 8.0, 13.8, -9.1), Vector3(0.5, 0.12, 0.3), Color("ffcf8f"))
	_flush()
	for x in [-16.0, -5.5, 5.5, 16.0]:
		_box(Vector3(x, 5.0, -15.0), Vector3(1.6, 10.2, 2.4), CONCRETE.darkened(0.25))
		_box(Vector3(x, 9.5, -14.5), Vector3(2.6, 0.7, 9.0), CONCRETE.darkened(0.3))
		_flush()
	for i in 14:
		var x := -26.0 + i * 4.0
		var high := _rng.randf_range(5.0, 11.0)
		_box(Vector3(x, high / 2, -34), Vector3(3.6, high, 4), Color("20263c"))
		for j in 5:
			_lit(Vector3(x + _rng.randf_range(-1.4, 1.4), _rng.randf_range(1.5, high - 0.8), -31.98), Vector3(0.4, 0.5, 0.02), Color("e8b56a"))
	_flush()


func _rack() -> void:
	_solid(RACK_AT + Vector3(0, 0.1, 0), Vector3(1.5, 0.2, 0.62), DARK)
	for side in [-1, 1]:
		_box(RACK_AT + Vector3(side * 0.72, 0.85, 0), Vector3(0.07, 1.7, 0.6), DARK)
	_box(RACK_AT + Vector3(0, 0.9, 0), Vector3(1.4, 0.05, 0.6), DARK)
	_box(RACK_AT + Vector3(0, 1.75, 0), Vector3(1.6, 0.3, 0.08), FUCHSIA)
	_flush()
	_sign("KOSZYKI", RACK_AT + Vector3(0, 1.75, 0.05), 0.0026, 0.0)
	for shelf in CHARGES:
		var stack := Node3D.new()
		stack.position = RACK_AT + Vector3(0, 0.22 + shelf * 0.72, 0)
		add_child(stack)
		_shelves.append(stack)
		for i in 6:
			var basket := MeshInstance3D.new()
			basket.mesh = Baskets.basket_mesh()
			basket.position = Vector3(0.34 * (1 if i % 2 else -1), int(i / 2.0) * 0.1, 0)
			stack.add_child(basket)
