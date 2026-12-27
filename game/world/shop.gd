extends "res://world/builder.gd"
## The greengrocer's. The counter faces the street door on +Z, the back room is on -Z.

const Spot := preload("res://world/spot.gd")
const Actor := preload("res://world/actor.gd")
const GREEN := Color("4d8f6f")
const WALL := Color("e8cf9c")
const WOOD := Color("a8683a")

var spots := {}
var entries := {
	"start": [Vector3(-0.9, 0, -0.85), PI, Vector2(PI - 0.16, -0.2)],
	"cellar": [Vector3(3.4, 0, -3.9), PI, Vector2(PI - 0.4, -0.2)],
}
## Closed for the night: shutters down, lamps off.
var closed := false
var _bunches: Array[Node3D] = []
var _sacks: Array[Node3D] = []
var _night: Array[Node3D] = []
var _day: Array[Node3D] = []


func _ready() -> void:
	_rng.seed = 12
	_light_up()
	_room()
	_counter()
	_shelves()
	_street()
	_flush()
	_shutters()
	spots = {
		"counter": Spot.create(self, "Obsłuż klientkę", Vector3(-0.9, 0, -0.75), 1.5),
		"door": Spot.create(self, "Zamknij sklep", Vector3(0, 0, 3.0), 1.5),
		"cellar": Spot.create(self, "Zejdź do piwnicy", Vector3(3.4, 0, -4.0), 1.3),
		"notebook": Spot.create(self, "Zajrzyj do zeszytu", Vector3(0.9, 0, -0.6), 1.3),
	}
	close(closed)


func close(shut: bool) -> void:
	closed = shut
	for node in _night:
		node.visible = shut
	for node in _day:
		node.visible = not shut


func show_parsley(count: int) -> void:
	for i in _bunches.size():
		_bunches[i].visible = i < count


func show_potatoes(count: int) -> void:
	for i in _sacks.size():
		_sacks[i].visible = i < count


func _light_up() -> void:
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color("4f8fd0")
	sky.sky_horizon_color = Color("ffe3b8")
	sky.ground_horizon_color = Color("ffe3b8")
	sky.ground_bottom_color = Color("8f8a86")
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("ffe9cf")
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, 24, 0)
	sun.light_color = Color("ffe0ae")
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 20.0
	add_child(sun)
	_day.append(sun)
	for x in [-2.6, 2.6]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 2.7, 0.2)
		lamp.light_color = Color("ffdca6")
		lamp.light_energy = 1.7
		lamp.omni_range = 7.0
		add_child(lamp)
		_day.append(lamp)
	var bulb := OmniLight3D.new()
	bulb.position = Vector3(3.2, 2.5, -3.4)
	bulb.light_color = Color("ff9d4f")
	bulb.light_energy = 2.0
	bulb.omni_range = 6.5
	add_child(bulb)
	_night.append(bulb)


func _room() -> void:
	_collision(Vector3(0, -0.25, 0), Vector3(12, 0.5, 12))
	for x in 11:
		for z in 10:
			var tile := Color("efe0be") if (x + z) % 2 else Color("9ab8a0")
			_box(Vector3(x - 5, -0.02, z - 5), Vector3(0.985, 0.04, 0.985), tile.darkened(_rng.randf_range(0, 0.07)))
	_box(Vector3(0, -0.05, -0.5), Vector3(11, 0.05, 10), NAVY)
	_solid(Vector3(0, 1.6, -5.15), Vector3(10.6, 3.4, 0.3), WALL)
	for side in [-1, 1]:
		_solid(Vector3(side * 5.15, 1.6, -0.5), Vector3(0.3, 3.4, 9.6), WALL)
		_box(Vector3(side * 4.98, 0.55, -0.5), Vector3(0.05, 1.1, 9), GREEN)
		_collision(Vector3(side * 2.8, 1.6, 4.15), Vector3(4.2, 3.4, 0.3))
		_box(Vector3(side * 2.8, 0.45, 4.15), Vector3(4.2, 0.9, 0.3), GREEN)
		_box(Vector3(side * 2.8, 2.85, 4.15), Vector3(4.2, 0.9, 0.3), WALL)
		for x in [0.9, 4.7]:
			_box(Vector3(side * x, 1.65, 4.15), Vector3(0.4, 1.6, 0.3), WALL)
		_box(Vector3(side * 2.8, 1.65, 4.15), Vector3(0.09, 1.6, 0.12), CREAM)
	_box(Vector3(0, 0.55, -4.98), Vector3(10, 1.1, 0.05), GREEN)
	_solid(Vector3(0, 3.4, -0.5), Vector3(10.6, 0.2, 9.6), Color("f3e6c8"))
	for x in [-2.6, 2.6]:
		_lit(Vector3(x, 3.24, 0.2), Vector3(1.5, 0.08, 0.28), Color("fff3cf"))
	# Street door.
	_solid(Vector3(0, 1.1, 4.2), Vector3(1.4, 2.2, 0.12), BLUE)
	_box(Vector3(0, 2.75, 4.15), Vector3(1.4, 1.1, 0.3), WALL)
	_box(Vector3(0, 1.4, 4.12), Vector3(1.0, 1.2, 0.08), Color("bfe0ea"))
	_box(Vector3(0.52, 1.0, 4.06), Vector3(0.06, 0.26, 0.1), ORANGE)
	# Door to the back room and the cellar.
	_box(Vector3(3.4, 1.05, -4.98), Vector3(1.15, 2.1, 0.08), WOOD)
	_box(Vector3(3.4, 1.1, -4.93), Vector3(0.9, 1.8, 0.05), WOOD.darkened(0.2))
	_box(Vector3(3.78, 1.05, -4.88), Vector3(0.07, 0.07, 0.1), ORANGE)
	_sign("ZAPLECZE", Vector3(3.4, 2.32, -4.95), 0.0034, 0, NAVY)


func _counter() -> void:
	_solid(Vector3(-0.6, 0.5, 0.4), Vector3(3.4, 1.0, 0.7), WOOD)
	_box(Vector3(-0.6, 1.02, 0.4), Vector3(3.56, 0.06, 0.84), Color("d9995a"))
	for i in 8:
		_box(Vector3(-2.08 + i * 0.42, 0.5, 0.76), Vector3(0.36, 0.8, 0.03), WOOD.lightened(0.1))
	# Till, scales and the parsley box.
	_box(Vector3(-1.85, 1.2, 0.36), Vector3(0.5, 0.3, 0.42), RED)
	_box(Vector3(-1.85, 1.42, 0.24), Vector3(0.44, 0.2, 0.14), RED.darkened(0.3), Vector3(0.3, 0, 0))
	_lit(Vector3(-1.85, 1.44, 0.32), Vector3(0.3, 0.09, 0.02), Color("8dff9a"), Vector3(0.3, 0, 0))
	_box(Vector3(0.62, 1.12, 0.4), Vector3(0.36, 0.14, 0.3), STEEL)
	_ball(Vector3(0.62, 1.24, 0.4), Vector3(0.44, 0.07, 0.36), CREAM)
	_box(Vector3(-0.72, 1.09, 0.4), Vector3(1.1, 0.08, 0.5), Color("e89248"))
	for i in 12:
		_bunches.append(_bunch(Vector3(-1.16 + (i % 6) * 0.176, 1.12, 0.3 + (i / 6) * 0.2)))


	# The notebook with a pencil.
	_box(Vector3(0.98, 1.075, 0.36), Vector3(0.3, 0.05, 0.4), Color("2f5f9a"), Vector3(0, 0.25, 0))
	_box(Vector3(0.98, 1.104, 0.36), Vector3(0.28, 0.012, 0.38), CREAM, Vector3(0, 0.25, 0))
	for i in 5:
		_box(Vector3(0.98, 1.112, 0.36) + Vector3(0, 0, -0.12 + i * 0.06).rotated(Vector3.UP, 0.25), Vector3(0.2, 0.004, 0.01), BLUE, Vector3(0, 0.25, 0))
	_box(Vector3(1.0, 1.122, 0.4), Vector3(0.015, 0.015, 0.2), ORANGE, Vector3(0, 0.9, 0))
	for i in 4:
		_sacks.append(_sack(Vector3(1.35 + 0.62 * i, 0, 3.55), i))
	_collision(Vector3(2.28, 0.4, 3.6), Vector3(2.4, 0.8, 0.5))


## One batch of potatoes in jute.
func _sack(at: Vector3, index: int) -> Node3D:
	var sack := Node3D.new()
	sack.position = at
	var jute := StandardMaterial3D.new()
	jute.albedo_color = Color("c69a5c").darkened(0.05 * index)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("d9b36a")
	for part in [[Vector3(0, 0.32, 0), Vector3(0.54, 0.7, 0.5), jute], [Vector3(0, 0.62, 0), Vector3(0.44, 0.16, 0.42), jute]] \
			+ range(6).map(func(k): return [Vector3(0.12 * cos(k * 1.05), 0.7, 0.12 * sin(k * 1.05)), Vector3(0.15, 0.11, 0.12), skin]):
		var ball := MeshInstance3D.new()
		ball.mesh = SphereMesh.new()
		ball.mesh.radial_segments = 12
		ball.mesh.rings = 6
		ball.mesh.radius = 0.5
		ball.mesh.height = 1.0
		ball.scale = part[1]
		ball.position = part[0]
		ball.material_override = part[2]
		sack.add_child(ball)
	add_child(sack)
	return sack


func _bunch(at: Vector3) -> Node3D:
	var bunch := Node3D.new()
	bunch.position = at
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color("3f9b3f").darkened(_rng.randf_range(0, 0.2))
	var root := StandardMaterial3D.new()
	root.albedo_color = Color("f2e3bd")
	for i in 5:
		var part := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radial_segments = 6
		ball.rings = 3
		ball.radius = 0.055
		ball.height = 0.15
		part.mesh = ball
		part.material_override = leaf if i else root
		part.position = Vector3(_rng.randf_range(-0.05, 0.05), 0.08 + 0.03 * i, _rng.randf_range(-0.04, 0.04)) if i else Vector3(0, 0.03, 0)
		bunch.add_child(part)
	add_child(bunch)
	return bunch


func _shelves() -> void:
	for z in [-2.3, -0.7, 0.9, 2.5]:
		_stack(Vector3(-4.35, 0, z), 1, _rng.randi_range(0, 2))
		if z > -1:
			_stack(Vector3(4.35, 0, z), 1, _rng.randi_range(0, 2))
	# Jars and tins behind the counter. Solid, so the camera stays in front of them.
	_collision(Vector3(-1.6, 1.5, -4.82), Vector3(4.4, 3.0, 0.4))
	for row in 3:
		_box(Vector3(-1.6, 1.25 + row * 0.55, -4.82), Vector3(4.4, 0.05, 0.36), WOOD)
		for i in 14:
			var tint: Color = [Color("d8452e"), Color("e9a63a"), Color("7fae3a"), Color("8a2f55")][_rng.randi_range(0, 3)]
			_box(Vector3(-3.6 + i * 0.31, 1.4 + row * 0.55, -4.82), Vector3(0.2, 0.25, 0.2), tint)
			_box(Vector3(-3.6 + i * 0.31, 1.545 + row * 0.55, -4.82), Vector3(0.21, 0.05, 0.21), CREAM)
	_box(Vector3(1.75, 1.95, -4.96), Vector3(1.3, 1.0, 0.04), RED.darkened(0.1))
	_sign("KOŁO GOSPODYŃ", Vector3(1.75, 2.16, -4.92), 0.0017, 0)
	_sign("1971", Vector3(1.75, 1.86, -4.92), 0.004, 0, Color("ffba4a"))
	_sign("ziemniaki 4 zł   •   pietruszka 3 zł", Vector3(-1.6, 3.02, -4.6), 0.0032, 0, NAVY)


## What customers see through the windows.
func _street() -> void:
	_box(Vector3(0, -0.12, 11), Vector3(40, 0.1, 13), Color("7d8494"))
	_box(Vector3(0, -0.05, 5.4), Vector3(40, 0.14, 2.2), Color("a9adb5"))
	for i in 4:
		var paint: Color = [Color("c9b79a"), Color("b8c0c9"), Color("d2a98a"), Color("aebfae")][i]
		_box(Vector3(-16.5 + i * 11, 5, 19), Vector3(10.4, 10, 4), paint)
		for x in 4:
			for y in 3:
				_box(Vector3(-20.2 + i * 11 + x * 2.5, 2.2 + y * 2.9, 16.95), Vector3(1.4, 1.5, 0.1), Color("5f7f99"))
	for x in [-9, 8]:
		_box(Vector3(x, 1.5, 9), Vector3(0.4, 3, 0.4), WOOD)
		for i in 7:
			_ball(Vector3(x, 3.8, 9) + Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(-0.6, 1.4), _rng.randf_range(-1, 1)),
					Vector3.ONE * _rng.randf_range(1.6, 2.4), Color("5c9a4c").darkened(_rng.randf_range(0, 0.25)))


func _shutters() -> void:
	var shutters := Node3D.new()
	add_child(shutters)
	var steel := StandardMaterial3D.new()
	steel.albedo_color = STEEL
	for side in [-1, 1]:
		for i in 9:
			var slat := MeshInstance3D.new()
			slat.mesh = BoxMesh.new()
			slat.mesh.size = Vector3(3.5, 0.16, 0.06)
			slat.material_override = steel
			slat.position = Vector3(side * 2.8, 0.98 + i * 0.175, 3.95)
			slat.rotation.x = 0.25
			shutters.add_child(slat)
	_night.append(shutters)
	for shut in [false, true]:
		_sign("ZAMKNIĘTE" if shut else "OTWARTE", Vector3(0, 1.7, 4.05), 0.0026, PI, RED if shut else GREEN)
		(_night if shut else _day).append(get_child(-1))
