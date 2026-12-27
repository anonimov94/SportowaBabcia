extends "res://world/builder.gd"
## Behind the shop at night: a yard, a row of garages and the Cartel's car park.
## Gienia comes out on +Z. The gate is on her right, the narrow passage on her left.

const Spot := preload("res://world/spot.gd")
const Neon := preload("res://world/neon.gd")
const Cartons := preload("res://world/cartons.gd")
const WALL := Color("66718c")
const NEON := Color("ff3f8e")
const CYAN := Color("45e0ff")

const GANG := [
	[&"ochroniarz", Vector3(5.6, 0, -9.2), PI],
	[&"napastnik", Vector3(3.4, 0, -10.6), PI - 0.4],
	[&"biegacz", Vector3(7.6, 0, -11.6), PI + 0.3],
]
## The second evening: one walks his round, two watch the gate.
const GUARDS := [
	[&"ochroniarz", Vector3(-1.0, 0, -7.4), 0.0],
	[&"napastnik", Vector3(5.6, 0, -6.6), PI],
	[&"biegacz", Vector3(7.4, 0, -6.8), PI],
]
const ROUND: Array[Vector3] = [Vector3(-1.0, 0, -7.4), Vector3(-1.0, 0, -19.4), Vector3(6.2, 0, -19.4), Vector3(6.2, 0, -10.0)]
const BOSS_AT := Vector3(0.5, 0, -20.0)

var spots := {}
var entries := {
	"start": [Vector3(0, 0, 7.0), 0.0, Vector2(0.0, -0.16)],
	"boss": [Vector3(3.6, 0, -8.6), 0.0, Vector2(0.2, -0.16)],
}
## The second case adds a grate by the bins, an alley behind it and the receipt on the booth.
var trial := false
var _gate: StaticBody3D
var _grate: StaticBody3D
var _soup: Node3D


func _ready() -> void:
	_rng.seed = 24
	_light_up()
	_ground()
	_yard()
	_flush()
	_garages()
	_flush()
	_fence()
	_flush()
	_cars()
	_flush(0.42)
	_booth()
	_flush()
	_blocks()
	_flush()
	_gate = _bars(Vector3(-5.9, 0, -0.1), 0.0)
	_thermos()
	# Something soft and loud to throw people into.
	for pile in [[Vector3(1.0, 0, -12.4), 0.3], [Vector3(8.2, 0, -14.6), -0.2], [Vector3(-3.4, 0, -18.4), 0.6], [Vector3(4.2, 0, -21.8), 0.1]]:
		Cartons.create(self, pile[0], pile[1])
	_mirror(Vector3(0, 2.4, 4.6), Vector3(18.6, 9, 13.6))
	_mirror(Vector3(0, 2.4, -15.0), Vector3(24.6, 9, 22.4))
	spots = {
		"passage": Spot.create(self, "Pchnij furtkę między garażami", Vector3(-5.9, 0, 0.7), 1.3),
		"soup": Spot.create(self, "Wypij rosół z termosu", Vector3(2.3, 0, -6.4), 1.5),
		"home": Spot.create(self, "Wróć do warzywniaka", Vector3(0, 0, 10.0), 1.5),
	}
	if trial:
		_second_evening()


func open_passage() -> void:
	if _gate:
		_gate.free()
		_gate = null


func open_grate() -> void:
	if _grate:
		_grate.free()
		_grate = null


func show_soup(there: bool) -> void:
	_soup.visible = there
	spots["soup"].enabled = there


func _light_up() -> void:
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("070a1c")
	sky.sky_horizon_color = Color("3a2c5e")
	sky.ground_horizon_color = Color("3a2c5e")
	sky.ground_bottom_color = Color("0a0d1d")
	sky.sun_angle_max = 0.0
	sky.sky_cover = _stars()
	sky.sky_cover_modulate = Color("c9d6ff")
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("6f7fc8")
	environment.ambient_light_energy = 0.52
	environment.fog_enabled = true
	environment.fog_light_color = Color("2a2750")
	environment.fog_density = 0.012
	environment.fog_sky_affect = 0.15
	environment.glow_enabled = true
	environment.glow_intensity = 0.65
	environment.glow_bloom = 0.04
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-52, 38, 0)
	moon.light_color = Color("9db4ff")
	moon.light_energy = 0.55
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 26.0
	add_child(moon)
	var lamps := [
		[Vector3(0, 2.9, 10.2), Color("ffb765"), 2.6, 6.5], [Vector3(-7.2, 3.6, 4.4), Color("ffbb7a"), 2.6, 8.0],
		[Vector3(6.6, 3.0, 0.3), Color("ffab55"), 3.0, 7.0], [Vector3(6.6, 3.0, -5.0), Color("ffab55"), 2.6, 7.0],
		[Vector3(-9.6, 4.0, -12), Color("ffbb7a"), 3.2, 10.0], [Vector3(9.8, 4.0, -12.5), CYAN, 2.4, 9.0],
		[Vector3(-5.9, 2.2, -2.0), Color("ff7a45"), 1.0, 3.5],
	]
	for lamp in lamps:
		_light(lamp[0], lamp[1], lamp[2], lamp[3])


func _ground() -> void:
	_collision(Vector3(0, -0.25, -7.5), Vector3(27, 0.5, 40))
	# Wet asphalt in separate slabs, so every lamp finds a mesh to shine on.
	for x in 4:
		for z in 6:
			var center := Vector3(-10.125 + x * 6.75, -0.05, -24.2 + z * 6.6)
			_box(center, Vector3(6.75, 0.1, 6.6), Color("2b3145").darkened(_rng.randf_range(0.0, 0.12)))
			_flush(0.24)
	# Puddles, one mesh for the yard and one for the car park: each has its own mirror.
	var puddles: Array[Vector3] = []
	for i in 15:
		var at := Vector3(_rng.randf_range(-9, 9), 0.004, _rng.randf_range(-23, 9))
		if at.z > -5 and at.z < 1:
			at.z -= 7
		puddles.append(at)
	puddles.sort_custom(func(a, b): return a.z > b.z)
	_water(puddles.filter(func(at): return at.z > -4.0))
	_water(puddles.filter(func(at): return at.z <= -4.0))
	for i in 6:
		_box(Vector3(-11.2 + 2.3, 0.006, -7.2 - i * 2.9), Vector3(4.6, 0.012, 0.1), Color("aab0c0"))
	_flush()
	for i in 9:
		_box(Vector3(6.6, 0.007, 1.2 - i * 0.62), Vector3(1.2 if i % 2 else 0.5, 0.012, 0.16), ORANGE.darkened(0.3))
	_flush()


## Flat puddles with uneven banks. They lie a hair above the asphalt and mirror the lights.
func _water(spots_of_water: Array[Vector3]) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for i in spots_of_water.size():
		var at := spots_of_water[i] + Vector3.UP * 0.0005 * i
		var size := Vector2(_rng.randf_range(0.8, 1.7), _rng.randf_range(0.5, 1.0))
		var wave := Vector2(_rng.randf_range(0, TAU), _rng.randf_range(0, TAU))
		var bank := range(29).map(func(k):
			var angle: float = TAU * k / 28.0
			var reach: float = 1.0 + 0.2 * sin(2.0 * angle + wave.x) + 0.13 * sin(3.0 * angle + wave.y)
			return at + Vector3(cos(angle) * size.x * reach, 0, sin(angle) * size.y * reach))
		for k in 28:
			for point in [at, bank[k], bank[k + 1]]:
				tool.add_vertex(point)
	var water := MeshInstance3D.new()
	water.mesh = tool.commit()
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("1b2448")
	paint.roughness = 0.03
	paint.metallic = 0.55
	paint.metallic_specular = 1.0
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	water.material_override = paint
	add_child(water)


func _yard() -> void:
	# The back of the shop.
	_solid(Vector3(0, 2.0, 11.6), Vector3(18.6, 4.0, 1.0), Color("9c6248"))
	_box(Vector3(0, 4.1, 11.5), Vector3(19, 0.22, 1.5), NAVY)
	_box(Vector3(0, 1.08, 11.06), Vector3(1.25, 2.16, 0.1), STEEL)
	_lit(Vector3(0, 2.52, 10.98), Vector3(0.9, 0.12, 0.16), Color("fff0c4"))
	Neon.create(self, Vector3(0, 3.1, 11.0), PI, Vector2(4.4, 0.7), Color("6dff9c"), [["WARZYWNIAK · ZAPLECZE", 0.0, 0.0038, Color("c9ffd9")]], 1.2)
	for x in [-5.6, 5.6]:
		_box(Vector3(x, 1.9, 11.08), Vector3(1.6, 1.1, 0.06), Color("1c2744"))
		for i in 5:
			_box(Vector3(x - 0.64 + i * 0.32, 1.9, 11.02), Vector3(0.05, 1.1, 0.05), STEEL)
	# Carpet-beating frame, the pride of every estate.
	for x in [-5.9, -3.3]:
		_solid(Vector3(x, 0.95, 5.2), Vector3(0.1, 1.9, 0.1), BLUE)
	for y in [1.88, 1.3]:
		_box(Vector3(-4.6, y, 5.2), Vector3(2.7, 0.09, 0.09), BLUE)
	_box(Vector3(-4.75, 1.25, 5.2), Vector3(1.5, 1.24, 0.13), RED.darkened(0.15))
	for i in 3:
		_box(Vector3(-4.75, 0.9 + i * 0.36, 5.2), Vector3(1.52, 0.08, 0.14), ORANGE)
	# Bench, bins and crates.
	for i in 3:
		_box(Vector3(-7.6 + i * 0.18, 0.46, 7.6), Vector3(0.14, 0.06, 2.0), Color("b0703c"))
	_collision(Vector3(-7.4, 0.25, 7.6), Vector3(0.6, 0.5, 2.0))
	for z in [6.9, 8.3]:
		_box(Vector3(-7.42, 0.22, z), Vector3(0.5, 0.44, 0.1), STEEL)
	for i in 3:
		var bin := Vector3(7.9, 0.6, 5.2 + i * 1.15)
		_solid(bin, Vector3(0.9, 1.2, 0.9), [Color("2f7a4b"), Color("2f5f9a"), Color("c99a2c")][i])
		_box(bin + Vector3(-0.03, 0.66, 0), Vector3(1.0, 0.12, 0.98), NAVY)
	_stack(Vector3(3.2, 0, 10.3), 2, 1)
	_stack(Vector3(-3.0, 0, 10.4), 1, 0)
	_lamp_post(Vector3(-8.2, 0, 4.4), 1.0)


func _lamp_post(foot: Vector3, side: float, tint := Color("ffdca6")) -> void:
	_solid(foot + Vector3.UP * 2.1, Vector3(0.14, 4.2, 0.14), NAVY)
	_box(foot + Vector3(side * 0.5, 4.2, 0), Vector3(1.1, 0.1, 0.2), NAVY)
	var bulb := foot + Vector3(side * 0.95, 4.12, 0)
	_lit(bulb, Vector3(0.6, 0.08, 0.3), tint)
	var beam: Node3D = Neon.beam(4.0, 2.1, Color(tint, 0.16))
	beam.position = bulb
	add_child(beam)
	_patch(Vector3(bulb.x, 0.02, bulb.z), Vector2(6.4, 6.4), Color(tint, 0.3), true)
	var halo := _patch(bulb, Vector2(1.9, 1.9), Color(tint, 0.6))
	halo.material_override.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED


func _patch(at: Vector3, size: Vector2, tint: Color, flat := false) -> MeshInstance3D:
	var patch: MeshInstance3D = Neon.glow(size, tint, flat)
	patch.position = at
	add_child(patch)
	return patch


## What wet ground reflects. Taken once, without the characters: they are on layer two.
func _mirror(at: Vector3, size: Vector3) -> void:
	var probe := ReflectionProbe.new()
	probe.position = at
	probe.size = size
	probe.box_projection = true
	probe.origin_offset = Vector3(0, -1.2, 0)
	probe.max_distance = 60.0
	probe.cull_mask = 1
	probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	probe.intensity = 0.9
	add_child(probe)


## A few hundred stars, drawn once. The city drowns most of them.
func _stars() -> ImageTexture:
	var image := Image.create(1024, 512, false, Image.FORMAT_RGBA8)
	for i in 420:
		var shine := _rng.randf_range(0.25, 0.9)
		image.set_pixel(_rng.randi_range(0, 1023), _rng.randi_range(0, 230), Color(shine, shine, shine, 1))
	return ImageTexture.create_from_image(image)


func _garages() -> void:
	# One garage, the passage, three garages, then the gate.
	for part in [[-9.0, -6.65, 1], [-5.15, 4.6, 3]]:
		var width: float = part[1] - part[0]
		var center: float = (part[0] + part[1]) / 2.0
		_solid(Vector3(center, 1.4, -2.0), Vector3(width, 2.8, 4.0), WALL)
		_box(Vector3(center, 2.88, -2.0), Vector3(width + 0.16, 0.18, 4.3), NAVY)
		var span: float = width / part[2]
		for i in int(part[2]):
			var x: float = part[0] + span * (i + 0.5)
			for front: int in [-1, 1]:
				var tint: Color = [Color("8a3b3b"), Color("3f6b54"), Color("8c6a34"), Color("3a5a86")][(i + (1 if front > 0 else 0) + int(part[2])) % 4]
				var z := -2.0 + front * 2.02
				_box(Vector3(x, 1.12, z), Vector3(span - 0.5, 2.2, 0.08), tint)
				_box(Vector3(x, 1.12, z + front * 0.05), Vector3(0.05, 2.2, 0.04), NAVY)
				for j in 4:
					_box(Vector3(x, 0.4 + j * 0.5, z + front * 0.05), Vector3(span - 0.6, 0.04, 0.03), tint.darkened(0.35))
				_sign(str(70 + i + int(part[2]) * 2), Vector3(x + span * 0.28, 2.42, z + front * 0.02), 0.003, 0.0 if front > 0 else PI)
	Neon.create(self, Vector3(1.0, 3.42, -0.1), 0, Vector2(4.6, 0.84), Color("ff9a2e"), [["PARKING STRZEŻONY", 0.0, 0.0046, Color("ffd58a")]], 2.0)
	for x in [4.75, 8.8]:
		_solid(Vector3(x, 1.7, -2.0), Vector3(0.34, 3.4, 0.6), Color("a64f43"))
	_solid(Vector3(8.9, 1.4, -2.0), Vector3(0.4, 2.8, 4.0), WALL)
	_solid(Vector3(6.77, 3.3, -2.0), Vector3(4.3, 0.5, 0.5), NAVY)
	_lit(Vector3(6.77, 3.0, -2.0), Vector3(3.4, 0.05, 0.1), ORANGE)
	_sign("BRAMA", Vector3(6.77, 3.3, -1.72), 0.0052, 0)
	_sign("Wjazd 2 zł · Emeryci 4 zł", Vector3(6.77, 3.3, -2.28), 0.0026, PI)


func _fence() -> void:
	var walls := [
		[Vector3(-9.15, 1.4, 5.6), Vector3(0.3, 2.8, 12)], [Vector3(-10.65, 1.4, -4.0), Vector3(3.3, 2.8, 0.3)],
		[Vector3(-12.15, 1.4, -15), Vector3(0.3, 2.8, 22.3)], [Vector3(12.15, 1.4, -15), Vector3(0.3, 2.8, 22.3)],
		[Vector3(-7.75, 1.4, -26), Vector3(8.8, 2.8, 0.3)], [Vector3(8.75, 1.4, -26), Vector3(6.8, 2.8, 0.3)],
	]
	if trial:
		# The right-hand wall has a gap for the grate. An alley runs behind it down to the booth.
		walls += [[Vector3(9.15, 1.4, 3.8), Vector3(0.3, 2.8, 8.4)], [Vector3(9.15, 1.4, 10.6), Vector3(0.3, 2.8, 2.0)],
			[Vector3(12.15, 1.4, 3.85), Vector3(0.3, 2.8, 15.4)], [Vector3(10.65, 1.4, 11.4), Vector3(3.3, 2.8, 0.3)],
			[Vector3(9.15, 1.4, -8.3), Vector3(0.3, 2.8, 8.6)], [Vector3(9.15, 1.4, -16.9), Vector3(0.3, 2.8, 8.6)]]
	else:
		walls += [[Vector3(9.15, 1.4, 5.6), Vector3(0.3, 2.8, 12)], [Vector3(10.65, 1.4, -4.0), Vector3(3.3, 2.8, 0.3)]]
	for wall in walls:
		var size: Vector3 = wall[1]
		_solid(wall[0], size, WALL.darkened(0.12))
		_box(wall[0] + Vector3.UP * 1.42, size * Vector3(1, 0, 1) + Vector3(0.12, 0.12, 0.12), NAVY)
		_box(wall[0] + Vector3.DOWN * 0.95, size * Vector3(1, 0.32, 1) + Vector3(0.03, 0, 0.03), BLUE.darkened(0.3))
		_flush()
	_sign("BURAK RZĄDZI", Vector3(-11.96, 1.6, -18.5), 0.009, PI / 2, NEON)
	_sign("ul. Sportowa 73", Vector3(-8.96, 1.8, 2.2), 0.005, PI / 2)
	# The barrier across the exit, on concrete blocks.
	for x in [-3.1, 5.1]:
		_solid(Vector3(x, 0.6, -25.0), Vector3(0.6, 1.2, 0.8), Color("8a93a8"))
	_collision(Vector3(1.0, 0.95, -25.0), Vector3(8.0, 1.9, 0.3))
	for i in 10:
		_box(Vector3(-2.6 + i * 0.8, 1.02, -25.0), Vector3(0.8, 0.17, 0.13), RED if i % 2 else CREAM)
	_lit(Vector3(5.1, 1.32, -25.0), Vector3(0.2, 0.2, 0.2), Color("ff3b30"))
	# Road blocks inside: cover for Gienia, trouble for a charging Janusz.
	for block in [[Vector3(-3.6, 0, -14.2), 0.25], [Vector3(4.4, 0, -16.4), -0.35]]:
		var at: Vector3 = block[0]
		var turn := Vector3(0, block[1], 0)
		_box(at + Vector3.UP * 0.22, Vector3(2.7, 0.44, 0.7), Color("8a93a8"), turn)
		_box(at + Vector3.UP * 0.66, Vector3(2.7, 0.5, 0.36), Color("a3abbd"), turn)
		for i in 3:
			_box(at + Vector3((i - 1) * 0.85, 0.7, 0).rotated(Vector3.UP, block[1]), Vector3(0.42, 0.26, 0.39), RED, turn)
		_collision(at + Vector3.UP * 0.6, Vector3(2.7, 1.2, 0.7))
		get_child(-1).rotation.y = block[1]
	_lamp_post(Vector3(-10.6, 0, -12), 1.0)
	_lamp_post(Vector3(11.7 if trial else 10.8, 0, -12.5), -1.0, CYAN)


func _cars() -> void:
	_car(Vector3(-9.0, 0, -8.7), PI / 2, Color("d8b13a"))
	_car(Vector3(-9.0, 0, -14.4), PI / 2, Color("b9c3cf"))
	_car(Vector3(-9.0, 0, -20.2), PI / 2, Color("4d7fae"))
	if not trial:
		_car(Vector3(10.2, 0, -8.0), 0.06, Color("6c8f4e"))


func _car(at: Vector3, yaw: float, paint: Color) -> void:
	var turn := Basis(Vector3.UP, yaw)
	var angles := Vector3(0, yaw, 0)
	_collision(at + Vector3.UP * 0.7, Vector3(1.62, 1.4, 3.3))
	get_child(-1).rotation.y = yaw
	_box(at + turn * Vector3(0, 0.52, 0), Vector3(1.55, 0.5, 3.25), paint, angles)
	_box(at + turn * Vector3(0, 0.78, -0.95), Vector3(1.42, 0.12, 1.2), paint.darkened(0.08), angles)
	_box(at + turn * Vector3(0, 1.02, 0.28), Vector3(1.34, 0.56, 1.75), Color("18213c"), angles)
	_box(at + turn * Vector3(0, 1.32, 0.28), Vector3(1.38, 0.1, 1.6), paint, angles)
	for side in [-1, 1]:
		_box(at + turn * Vector3(side * 0.68, 1.02, 0.3), Vector3(0.05, 0.56, 0.1), paint, angles)
		_lit(at + turn * Vector3(side * 0.55, 0.58, -1.64), Vector3(0.26, 0.2, 0.03), Color("fff0c4").darkened(0.45), angles)
		_box(at + turn * Vector3(side * 0.6, 0.58, 1.64), Vector3(0.2, 0.18, 0.03), RED, angles)
		for end in [-1, 1]:
			_box(at + turn * Vector3(side * 0.72, 0.28, end * 1.02), Vector3(0.2, 0.54, 0.54), Color("10131f"), angles)
			_box(at + turn * Vector3(side * 0.83, 0.28, end * 1.02), Vector3(0.02, 0.28, 0.28), Color("a8b0bd"), angles)
	for end in [-1, 1]:
		_box(at + turn * Vector3(0, 0.36, end * 1.66), Vector3(1.58, 0.13, 0.1), Color("a8b0bd"), angles)


func _booth() -> void:
	_solid(Vector3(8.8, 1.3, -22.4), Vector3(2.8, 2.6, 2.6), Color("4b5470"))
	_box(Vector3(8.8, 2.7, -22.4), Vector3(3.3, 0.2, 3.1), NAVY)
	_lit(Vector3(7.38, 1.6, -22.4), Vector3(0.04, 0.9, 1.8), Color("ffc66e").darkened(0.15))
	_lit(Vector3(8.8, 1.6, -21.08), Vector3(1.9, 0.9, 0.04), Color("ffc66e").darkened(0.15))
	for i in 3:
		_box(Vector3(8.0 + i * 0.8, 1.6, -21.05), Vector3(0.06, 0.95, 0.05), NAVY)
	Neon.create(self, Vector3(8.8, 3.56, -21.6), 0, Vector2(3.9, 1.3), NEON,
			[["PARKING 24H", 0.17, 0.0062, Color("ffb3d5")], ["ochrona: J. Beton", -0.36, 0.0036, Color("a8f1ff")]], 4.0)
	Neon.create(self, Vector3(-3.4, 3.7, -25.8), 0, Vector2(4.0, 1.1), CYAN, [["BURAK-PARK", 0.0, 0.0064, Color("c4f6ff")]], 3.4, true)
	_beet(Vector3(-6.4, 3.75, -25.75), 0.95)


## The Cartel's mark in neon tubes: a beetroot with three leaves.
func _beet(at: Vector3, size: float) -> void:
	var root: Array[Vector2] = []
	for i in 21:
		var angle := TAU * i / 20.0 - PI / 2
		root.append(Vector2(cos(angle) * 0.62, sin(angle) * (0.5 if sin(angle) > 0.0 else 0.62) - (0.34 if i % 20 == 0 else 0.0)))
	_outline(at, root, size, NEON)
	for lean in [-0.55, 0.0, 0.55]:
		var leaf: Array[Vector2] = []
		for point in [Vector2(0, 0.5), Vector2(-0.14, 0.86), Vector2(0, 1.24), Vector2(0.14, 0.86), Vector2(0, 0.5)]:
			leaf.append(Vector2(0, 0.44) + (point - Vector2(0, 0.44)).rotated(-lean))
		_outline(at, leaf, size, Color("5dff8f"))
	_box(at + Vector3(0, 0.2 * size, -0.1), Vector3(1.75, 2.15, 0.1) * size, Color("121729"))
	_patch(at + Vector3(0, 0.15, -0.03), Vector2(3.4, 3.4) * size, Color(NEON, 0.35))


func _outline(at: Vector3, points: Array[Vector2], size: float, tint: Color) -> void:
	for i in points.size() - 1:
		var from := points[i] * size
		var to := points[i + 1] * size
		var middle := (from + to) / 2.0
		_lit(at + Vector3(middle.x, middle.y, 0), Vector3(from.distance_to(to) + 0.03, 0.055, 0.055), tint.lightened(0.25), Vector3(0, 0, (to - from).angle()))


## The estate around the yard. Only decoration beyond the fence.
func _blocks() -> void:
	for block in [[Vector3(-22, 0, -18), 9.0, 26.0, 14.0], [Vector3(24, 0, -14), 9.0, 30.0, 16.5],
			[Vector3(-3, 0, -42), 40.0, 9.0, 14.0], [Vector3(-21, 0, 12), 9.0, 18.0, 11.0], [Vector3(22, 0, 14), 9.0, 16.0, 11.0]]:
		var at: Vector3 = block[0]
		var size := Vector3(block[1], block[3], block[2])
		_box(at + Vector3.UP * size.y / 2, size, Color("3a4366"))
		_box(at + Vector3.UP * size.y, size * Vector3(1, 0, 1) + Vector3(0.5, 0.4, 0.5), NAVY)
		var wide := size.x > size.z
		var facing := 1.0 if wide else -signf(at.x)
		for i in int((size.x if wide else size.z) / 2.6):
			for floor_index in int(size.y / 2.8):
				var along := (i + 0.5) * 2.6 - (size.x if wide else size.z) / 2.0
				var y := 1.7 + floor_index * 2.8
				var spot := at + (Vector3(along, y, size.z / 2 + 0.03) if wide else Vector3(facing * (size.x / 2 + 0.03), y, along))
				var pane := Vector3(1.5, 1.3, 0.06) if wide else Vector3(0.06, 1.3, 1.5)
				if _rng.randf() < 0.2:
					_lit(spot, pane, [Color("ffcc88"), Color("ffc49d"), Color("9fc4ff")][_rng.randi_range(0, 2)].darkened(0.25))
				else:
					_box(spot, pane, Color("1c2648"))
		_flush()


## A barred door across a gap of a metre and a half.
func _bars(at: Vector3, turn: float) -> StaticBody3D:
	var door := StaticBody3D.new()
	door.position = at
	door.rotation.y = turn
	var shape := CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = Vector3(1.5, 2.6, 0.2)
	shape.position.y = 1.3
	door.add_child(shape)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("4a5876")
	for i in 7:
		var bar := MeshInstance3D.new()
		bar.mesh = BoxMesh.new()
		bar.mesh.size = Vector3(0.07, 2.2, 0.07) if i < 5 else Vector3(1.5, 0.08, 0.09)
		bar.material_override = paint
		bar.position = Vector3(-0.66 + i * 0.33, 1.1, 0) if i < 5 else Vector3(0, 0.3 + (i - 5) * 1.7, 0)
		door.add_child(bar)
	add_child(door)
	return door


func _second_evening() -> void:
	_grate = _bars(Vector3(9.15, 0, 8.8), PI / 2)
	_box(Vector3(9.15, 2.7, 8.8), Vector3(0.34, 0.2, 1.7), NAVY)
	_sign("PRZEJŚCIE TECHNICZNE", Vector3(8.96, 2.35, 8.8), 0.0026, -PI / 2, Color("ffba4a"))
	_lit(Vector3(8.92, 2.72, 8.8), Vector3(0.12, 0.08, 0.6), Color("ffcf8f"))
	_light(Vector3(8.3, 2.5, 8.8), Color("ffb765"), 1.8, 3.6)
	# Weeds, pallets and one tired bulb: nobody has cleaned here since the eighties.
	for i in 7:
		_box(Vector3(11.6 - 0.1 * (i % 2), 0.08 + 0.13 * i, 1.2), Vector3(0.8, 0.09, 1.2), Color("a8683a").darkened(0.05 * (i % 3)))
	_collision(Vector3(11.6, 0.5, 1.2), Vector3(0.9, 1.0, 1.2))
	for i in 9:
		_ball(Vector3(9.5 + 2.4 * (i % 2), 0.12, 6.0 - i * 3.1), Vector3(0.5, 0.34, 0.6), Color("3f7a46").darkened(0.05 * (i % 4)))
	_lit(Vector3(11.9, 2.3, 4.2), Vector3(0.14, 0.2, 0.3), Color("ffcf8f"))
	_light(Vector3(11.5, 2.3, 4.2), Color("ffb765"), 1.7, 5.5)
	# The board with the receipt, on the back of the booth.
	_box(Vector3(8.8, 1.5, -23.74), Vector3(1.1, 0.8, 0.06), Color("8a5a34"))
	for i in 3:
		_box(Vector3(8.48 + i * 0.32, 1.52 - 0.04 * (i % 2), -23.79), Vector3(0.24, 0.36, 0.02), CREAM if i == 1 else Color("c9d2e6"), Vector3(0, 0, 0.08 * (i - 1)))
	_lit(Vector3(8.8, 2.1, -23.8), Vector3(0.7, 0.07, 0.14), Color("fff0c4"))
	_light(Vector3(8.8, 1.95, -24.3), Color("ffd58a"), 1.8, 3.4)
	_sign("KWITY", Vector3(8.8, 1.83, -23.79), 0.0022, PI, Color("ffba4a"))
	_flush()
	spots["grate"] = Spot.create(self, "Podważ kratę laską", Vector3(8.5, 0, 8.8), 1.3)
	spots["receipt"] = Spot.create(self, "Zdejmij oryginał kwitu", Vector3(8.8, 0, -24.4), 1.3)


func _thermos() -> void:
	_stack(Vector3(2.3, 0, -5.4), 1, 1)
	_flush()
	_soup = Node3D.new()
	_soup.position = Vector3(2.3, 0.78, -5.2)
	add_child(_soup)
	for part in [[0.09, 0.34, 0.17, RED], [0.075, 0.1, 0.39, CREAM], [0.092, 0.05, 0.2, ORANGE]]:
		var mesh := MeshInstance3D.new()
		mesh.mesh = CylinderMesh.new()
		mesh.mesh.top_radius = part[0]
		mesh.mesh.bottom_radius = part[0]
		mesh.mesh.height = part[1]
		mesh.position.y = part[2]
		var paint := StandardMaterial3D.new()
		paint.albedo_color = part[3]
		mesh.material_override = paint
		_soup.add_child(mesh)
	_soup.visible = false
