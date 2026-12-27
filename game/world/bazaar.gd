extends "res://world/builder.gd"
## The square before the cashier's booth at the market under the viaduct. Gienia comes in
## through the gate on +Z, through a gap between the stalls or from the tracks on +X. The
## booth is on -Z. By the left wall stands a stall with an awning, by the tracks a rack of
## baskets. The rest of the market is in market.gd.

const Spot := preload("res://world/spot.gd")
const Awning := preload("res://world/awning.gd")
const Baskets := preload("res://world/baskets.gd")
const CONCRETE := Color("5a6274")
const DARK := Color("3b4254")
const WOOD := Color("9a6a42")
const TEAL := Color("3f9c95")
const PALE := Color("f1dfb8")
## Cloths of the stalls. A little faded, so the sisters stand out against them.
const CLOTHS := [[Color("b63a45"), PALE], [Color("3c6f9c"), PALE], [Color("4a8a55"), Color("e8c05a")], [Color("7d5596"), PALE]]
const FUCHSIA := Color("e8509a")
const HALF := 12.0
const DEEP := 12.0
const DANKA_AT := Vector3(-1.3, 0, -9.0)
const BASKA_AT := Vector3(1.4, 0, -8.6)
const RACK_AT := Vector3(7.4, 0, -6.6)
const CHARGES := 2

var spots := {}
var shutter: Node3D
var entries := {
	"keys": [Vector3(-0.45, 0, -4.7), 0.0, Vector2(0, -0.10)],
	"start": [Vector3(2.0, 0, -1.3), 0.0, Vector2(0.0, -0.16)],
	"gate": [Vector3(2.0, 0, -1.3), 0.0, Vector2(0.0, -0.16)],
	"back": [Vector3(-7.1, 0, -2.4), -0.72, Vector2(-0.72, -0.16)],
	"tracks": [Vector3(9.7, 0, -5.0), PI / 2 - 0.2, Vector2(PI / 2 - 0.2, -0.16)],
}
var awning: Node3D
var charges := CHARGES
## Stalls behind the gate as [middle, width], and what closes the row between them.
var _row := [[-9.6, 4.2], [-4.6, 4.8], [8.0, 7.2]]
var _posts := [[-7.25, 0.5], [-1.95, 0.6], [0.25, 3.4], [3.95, 0.5], [11.85, 0.5]]
## How far the lamps of the square shine.
var _shine := 7.5
var _shelves: Array[Node3D] = []
var _fighting := false
var _spilled: Node3D


func _ready() -> void:
	_square()
	awning = Awning.create(self, Vector3(-8.0, 0, -6.4))
	spots = {
		"rack": Spot.create(self, "Pchnij stojak z koszykami", RACK_AT + Vector3(0, 0, 0.9), 1.6),
		"crank": awning.spot,
		"cashier": Spot.create(self, "Otwórz oba zamki", Vector3(-0.45, 0, -9.95), 1.55),
	}
	spots.rack.in_fight = true


func _square() -> void:
	_rng.seed = 17
	_light_up()
	_ground()
	_walls()
	_fence()
	_booth()
	_flush()
	_stalls()
	_shut_gate()
	_viaduct()
	_rack()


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
		_light(lamp[0], Color("ffbf7d"), lamp[1], _shine)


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


## Along the tracks. The door in it is shut on this side.
func _fence() -> void:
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


## The footprint stays the same in both views of the market.
func _booth() -> void:
	_collision(Vector3(0, 1.45, -11.6), Vector3(4.0, 2.9, 1.6))
	_box(Vector3(0, 1.45, -12.28), Vector3(4, 2.9, 0.24), WOOD.darkened(0.35))
	_box(Vector3(0, 3.0, -11.5), Vector3(4.5, 0.2, 2.2), DARK)
	for x in [-1.83, 1.36]:
		_box(Vector3(x, 1.45, -11.6), Vector3(0.34 if x < 0 else 1.28, 2.9, 1.6), TEAL.darkened(0.4))
	_box(Vector3(0, 0.51, -11.42), Vector3(4.0, 1.02, 1.24), TEAL.darkened(0.28))
	for i in 12:
		_box(Vector3(-1.6 + i * 0.20, 0.5, -10.78), Vector3(0.024, 1.0, 0.03), TEAL)
	_box(Vector3(-0.47, 2.58, -11.5), Vector3(2.4, 0.68, 1.4), TEAL.darkened(0.4))
	_box(Vector3(1.35, 1.08, -10.77), Vector3(0.91, 2.16, 0.06), NAVY)
	_box(Vector3(1.35, 1.53, -10.72), Vector3(0.72, 0.92, 0.04), BLUE)
	_box(Vector3(1.12, 0.97, -10.67), Vector3(0.18, 0.04, 0.09), CREAM)
	_box(Vector3(-0.47, 1.03, -10.9), Vector3(2.58, 0.09, 0.86), WOOD)
	_lit(Vector3(-0.47, 2.21, -11.22), Vector3(1.98, 0.035, 0.24), Color("fff3bf"))
	# Binders, till, stamp and a stack of carbon copies.
	for y in [1.32, 1.83]:
		_box(Vector3(-0.5, y, -12.02), Vector3(2.38, 0.05, 0.28), WOOD)
		for i in 14:
			var x := -1.52 + i * 0.152
			_box(Vector3(x, y + 0.23, -12.02), Vector3(0.137, 0.4, 0.24), [RED, DARK, TEAL, BLUE][i % 4])
			_box(Vector3(x, y + 0.31, -11.89), Vector3(0.085, 0.11, 0.02), CREAM)
	_box(Vector3(-1.24, 1.19, -10.97), Vector3(0.51, 0.24, 0.38), CREAM)
	_box(Vector3(-1.24, 1.38, -11.05), Vector3(0.47, 0.15, 0.16), DARK)
	_sign("%d,00" % preload("res://core/state.gd").REFUND, Vector3(-1.24, 1.38, -10.96), 0.0013, 0.0, Color("96ffba"))
	_box(Vector3(-0.43, 1.09, -10.78), Vector3(0.34, 0.035, 0.25), CREAM, Vector3(0, 0.23, 0))
	_box(Vector3(0.26, 1.11, -10.9), Vector3(0.2, 0.07, 0.13), NAVY)
	_ball(Vector3(0.26, 1.21, -10.9), Vector3(0.09, 0.18, 0.09), RED)
	_box(Vector3(0, 3.45, -10.9), Vector3(2.25, 0.77, 0.17), NAVY)
	_sign("KASA", Vector3(0, 3.45, -10.78), 0.0075, 0.0, Color("ffd98a"))
	for y in [3.1, 3.8]:
		_lit(Vector3(0, y, -10.79), Vector3(2.2, 0.028, 0.02), Color("ffbf64"))
	_box(Vector3(0, 2.58, -10.76), Vector3(3.7, 0.42, 0.05), FUCHSIA.darkened(0.25))
	_sign("DWIE W CENIE JEDNEJ", Vector3(0, 2.58, -10.72), 0.0038, 0.0)
	_flush()
	shutter = preload("res://world/shutter.gd").new()
	shutter.position = Vector3(-0.47, 2.26, -10.68)
	add_child(shutter)


func unlock() -> void:
	preload("res://world/actor.gd").create(self, &"kasjerka", Vector3(-0.43, 0, -11.46), PI + 0.16)
	shutter.lift()


func _stalls() -> void:
	# A row behind the gate, with their backs to the rest of the market.
	for i in _row.size():
		_stall(Vector3(_row[i][0], 0, 0.7), _row[i][1], i)
		_flush()
	for post in _posts:
		_solid(Vector3(post[0], 1.2, 0.4), Vector3(post[1], 2.4, 0.3), CONCRETE)
	_flush()
	# The stall under the awning: a counter, posts and a beam for the cloth.
	var at := Vector3(-8.0, 0, -6.4)
	_solid(at + Vector3(-2.7, 0.5, 0), Vector3(1.0, 1.0, 3.4), TEAL.darkened(0.35))
	_box(at + Vector3(-2.7, 1.04, 0), Vector3(1.15, 0.08, 3.6), WOOD)
	for i in 5:
		_goods(at + Vector3(-2.7, 1.08, -1.36 + i * 0.68), i)
	for side in [-1, 1]:
		_solid(at + Vector3(1.72, 1.25, side * 1.95), Vector3(0.12, 2.5, 0.12), DARK)
		_solid(at + Vector3(-1.95, 1.25, side * 1.95), Vector3(0.12, 2.5, 0.12), DARK)
		_box(at + Vector3(-0.4, 2.55, side * 1.95), Vector3(4.6, 0.1, 0.1), DARK)
	for i in 9:
		_box(at + Vector3(-0.9, 2.62, -1.78 + i * 0.445), Vector3(3.6, 0.04, 0.44), PALE if i % 2 else TEAL, Vector3(0, 0, -0.03))
	_flush()


## The gate is shut behind her.
func _shut_gate() -> void:
	_collision(Vector3(2.85, 1.3, 0.4), Vector3(2.0, 2.6, 0.2))
	for i in 8:
		_box(Vector3(2.05 + i * 0.24, 1.2, 0.4), Vector3(0.05, 2.4, 0.05), Color("8d96a8"))
	for y in [0.2, 2.3]:
		_box(Vector3(2.85, y, 0.4), Vector3(1.9, 0.08, 0.08), DARK)
	_flush()


func _stall(at: Vector3, wide: float, look: int) -> void:
	var cloth: Array = CLOTHS[look % CLOTHS.size()]
	_solid(at + Vector3(0, 0.5, 0), Vector3(wide, 1.0, 1.1), cloth[0].darkened(0.3))
	_box(at + Vector3(0, 1.03, 0), Vector3(wide + 0.06, 0.06, 1.2), WOOD)
	_collision(at + Vector3(0, 1.6, 0.4), Vector3(wide, 3.2, 0.3))
	_box(at + Vector3(0, 1.5, 0.45), Vector3(wide, 3.0, 0.1), DARK)
	# From behind it is corrugated iron and yesterday's posters.
	for i in int(wide / 0.3):
		_box(at + Vector3(i * 0.3 - wide / 2 + 0.17, 1.5, 0.52), Vector3(0.15, 3.0, 0.05), Color("56708a").darkened(0.12 * (i % 3)))
	for i in int(wide / 1.7):
		var poster := at + Vector3(i * 1.7 - wide / 2 + 0.95, 1.55 + 0.12 * (i % 2), 0.56)
		_box(poster, Vector3(0.72, 0.96, 0.02), CLOTHS[(i + look + 1) % 4][1], Vector3(0, 0, 0.05 * (1 - 2 * (i % 2))))
		_box(poster + Vector3(0, 0.16, 0.012), Vector3(0.5, 0.34, 0.02), CLOTHS[(i + look) % 4][0], Vector3(0, 0, 0.05 * (1 - 2 * (i % 2))))
	var count := roundi(wide / 0.6)
	for i in count:
		_box(at + Vector3((i + 0.5) * wide / count - wide / 2, 2.55, -0.2), Vector3(wide / count, 0.05, 1.7), cloth[i % 2], Vector3(0.22, 0, 0))
	for i in int(wide / 0.8):
		_goods(at + Vector3(i * 0.8 - wide / 2 + 0.5, 1.06, -0.1), i + look)


## A box of something: vegetables, slippers, cassettes or washing powder.
func _goods(at: Vector3, kind: int) -> void:
	_box(at + Vector3.UP * 0.08, Vector3(0.62, 0.16, 0.6), WOOD.darkened(0.15 + _rng.randf_range(0.0, 0.15)))
	match kind % 4:
		0:
			for i in 9:
				_ball(at + Vector3((i % 3 - 1) * 0.18, 0.2, (int(i / 3.0) - 1) * 0.18), Vector3.ONE * 0.19, PRODUCE[(kind / 4) % 3].darkened(_rng.randf_range(0.1, 0.3)))
		1:
			for i in 6:
				_box(at + Vector3((i % 3 - 1) * 0.19, 0.2, 0.14 - 0.28 * int(i / 3.0)), Vector3(0.12, 0.09, 0.24), [Color("b05a6e"), Color("5a7fa0"), Color("a88a4a")][i % 3])
		2:
			for i in 8:
				_box(at + Vector3(-0.25 + i * 0.07, 0.23, 0), Vector3(0.045, 0.16, 0.42), [Color("d8d2c0"), Color("40465c"), Color("c06a4a")][i % 3], Vector3(0, 0, 0.12))
		_:
			for i in 4:
				_box(at + Vector3((i % 2) * 0.28 - 0.14, 0.3, 0.13 - 0.26 * int(i / 2.0)), Vector3(0.24, 0.3, 0.16), [Color("4f8fc0"), Color("d8b84a")][i % 2])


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
