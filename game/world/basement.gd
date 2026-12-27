extends "res://world/builder.gd"
## The secret base under the shop: training mats, wardrobe, archive and monitors.

const Spot := preload("res://world/spot.gd")
const Dummy := preload("res://combat/dummy.tscn")
const BRICK := Color("8d4a3e")
const WOOD := Color("a8683a")

var spots := {}
var entries := {
	"start": [Vector3(-4.4, 0, 3.2), 0.0, Vector2(-0.45, -0.2)],
}
var dummy: Node3D
## The second case brings a barred door to try the cane on.
var trial := false
var trial_open := false
var _door: Node3D
var _suit: Node3D


func _ready() -> void:
	_rng.seed = 71
	_light_up()
	_room()
	_gym()
	_archive()
	_flush()
	_wardrobe()
	dummy = Dummy.instantiate()
	dummy.name = "Dummy"
	dummy.position = Vector3(-2.4, 0.06, -1.6)
	dummy.rotation.y = 0.5
	add_child(dummy)
	spots = {
		"stairs": Spot.create(self, "Wróć do sklepu", Vector3(-4.4, 0, 4.0), 1.2),
		"wardrobe": Spot.create(self, "Załóż dres, weź torebkę i laskę", Vector3(4.5, 0, 2.0), 1.5),
		"spar": Spot.create(self, "Potrenuj kontrę", Vector3(-2.1, 0, -0.9), 1.5),
		"exit": Spot.create(self, "Wyjdź na podwórko", Vector3(2.2, 0, -4.0), 1.4),
		"trial": Spot.create(self, "Wypróbuj laskę na kracie", Vector3(1.6, 0, 0.9), 1.3),
	}
	if trial:
		_trial_bars()


## The steel tip lifts the bars off the latch.
func pry() -> void:
	if trial_open:
		return
	trial_open = true
	create_tween().tween_property(_door, "rotation:y", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _trial_bars() -> void:
	for x in [0.95, 2.25]:
		_solid(Vector3(x, 1.05, 1.7), Vector3(0.1, 2.1, 0.1), NAVY)
	_box(Vector3(1.6, 2.12, 1.7), Vector3(1.4, 0.1, 0.12), NAVY)
	_sign("PRÓBNA", Vector3(1.6, 2.32, 1.7), 0.0024, PI, Color("ffba4a"))
	_flush()
	_door = Node3D.new()
	_door.position = Vector3(1.0, 0, 1.7)
	add_child(_door)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("5d6d8f")
	for i in 7:
		var bar := MeshInstance3D.new()
		bar.mesh = BoxMesh.new()
		bar.mesh.size = Vector3(0.05, 1.9, 0.05) if i < 5 else Vector3(1.18, 0.07, 0.07)
		bar.material_override = paint
		bar.position = Vector3(0.08 + i * 0.27, 1.02, 0) if i < 5 else Vector3(0.6, 0.3 + (i - 5) * 1.4, 0)
		_door.add_child(bar)


func take_suit() -> void:
	_suit.visible = false


func _light_up() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("0b0f1f")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8f9fd6")
	environment.ambient_light_energy = 0.5
	environment.glow_enabled = true
	environment.glow_intensity = 0.5
	world.environment = environment
	add_child(world)
	for lamp in [[Vector3(-2.4, 2.6, -1.4), Color("ffc983"), 2.6, 6.0], [Vector3(3.8, 2.5, 1.8), Color("ffb066"), 2.0, 5.0],
			[Vector3(3.6, 1.7, -2.6), Color("6fe0ff"), 1.3, 4.5], [Vector3(-4.4, 2.5, 3.4), Color("ffc983"), 1.5, 4.5]]:
		_light(lamp[0], lamp[1], lamp[2], lamp[3])
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-70, 30, 0)
	key.light_color = Color("ffd9a8")
	key.light_energy = 0.25
	add_child(key)


func _room() -> void:
	_solid(Vector3(0, -0.25, 0), Vector3(12.6, 0.5, 10.6), Color("4a4f60"))
	_solid(Vector3(0, 3.15, 0), Vector3(12.6, 0.3, 10.6), Color("3a3f52"))
	for wall in [[Vector3(0, 1.5, -5.15), Vector3(12.6, 3, 0.3)], [Vector3(0, 1.5, 5.15), Vector3(12.6, 3, 0.3)],
			[Vector3(-6.15, 1.5, 0), Vector3(0.3, 3, 10.6)], [Vector3(6.15, 1.5, 0), Vector3(0.3, 3, 10.6)]]:
		_solid(wall[0], wall[1], BRICK.darkened(0.35))
	# Bricks stand out a little from the mortar.
	for row in 10:
		for i in 26:
			var shade := BRICK.darkened(_rng.randf_range(0.0, 0.28))
			var along := -6.1 + i * 0.49 + (row % 2) * 0.24
			if absf(along) < 6.0:
				_box(Vector3(along, 0.16 + row * 0.3, -4.99), Vector3(0.45, 0.26, 0.05), shade)
				_box(Vector3(along, 0.16 + row * 0.3, 4.99), Vector3(0.45, 0.26, 0.05), shade)
			if absf(along) < 4.9:
				for side in [-1, 1]:
					_box(Vector3(side * 5.99, 0.16 + row * 0.3, along), Vector3(0.05, 0.26, 0.45), shade)
	for x in [-3, 0, 3]:
		_box(Vector3(x, 2.88, 0), Vector3(0.22, 0.26, 10), Color("5b4334"))
	for lamp in [Vector3(-2.4, 2.72, -1.4), Vector3(3.8, 2.65, 1.8)]:
		_lit(lamp, Vector3(0.7, 0.08, 0.7), Color("fff0c4"))
	# Stairs door and the way out to the yard.
	_box(Vector3(-4.4, 1.05, 4.95), Vector3(1.2, 2.1, 0.12), WOOD)
	_sign("DO SKLEPU", Vector3(-4.4, 2.32, 4.9), 0.0032, PI)
	_box(Vector3(2.2, 1.1, -4.95), Vector3(1.4, 2.2, 0.14), STEEL)
	for i in 3:
		_box(Vector3(2.2, 0.5 + i * 0.6, -4.87), Vector3(1.3, 0.07, 0.05), NAVY)
	_lit(Vector3(2.2, 2.42, -4.93), Vector3(1.1, 0.26, 0.05), Color("2fae5c"))
	_sign("WYJŚCIE", Vector3(2.2, 2.42, -4.89), 0.0028, 0)


func _gym() -> void:
	for x in 3:
		for z in 3:
			_box(Vector3(-3.9 + x * 1.5, 0.03, -3.1 + z * 1.5), Vector3(1.46, 0.06, 1.46), RED if (x + z) % 2 else Color("29527a"))
	_collision(Vector3(-2.4, 0.03, -1.6), Vector3(4.46, 0.06, 4.46))
	# Wall bars and dumb-bells.
	for x in [-5.0, -3.9, -2.8]:
		_box(Vector3(x, 1.3, -4.85), Vector3(0.09, 2.5, 0.16), WOOD)
	for i in 9:
		_box(Vector3(-3.9, 0.28 + i * 0.27, -4.82), Vector3(2.2, 0.05, 0.06), Color("d9995a"))
	for i in 4:
		var at := Vector3(-5.5, 0.12, -2.2 + i * 0.5)
		_box(at, Vector3(0.4, 0.06, 0.06), STEEL)
		for side in [-1, 1]:
			_box(at + Vector3(side * 0.2, 0, 0), Vector3(0.12, 0.2, 0.2), NAVY)
	_box(Vector3(-5.93, 1.85, 0.6), Vector3(0.05, 1.05, 2.9), NAVY)
	_sign("Wiek to tylko liczba.", Vector3(-5.88, 2.05, 0.6), 0.0032, PI / 2)
	_sign("Torebka to argument.", Vector3(-5.88, 1.66, 0.6), 0.0032, PI / 2, Color("ffba4a"))


func _archive() -> void:
	# A wall of old monitors watches the estate.
	_solid(Vector3(5.5, 0.42, -2.6), Vector3(0.9, 0.84, 3.0), WOOD.darkened(0.3))
	for row in 2:
		for i in 3:
			var at := Vector3(5.55, 1.16 + row * 0.62, -3.5 + i * 0.9)
			_box(at, Vector3(0.6, 0.56, 0.78), Color("c9bfa4"))
			var glow: Color = [Color("58d6c0"), Color("6fb4ff"), Color("9be86a")][(row + i) % 3]
			_lit(at + Vector3(-0.31, 0.02, 0), Vector3(0.02, 0.4, 0.58), glow.darkened(0.25))
			for line in 3:
				_lit(at + Vector3(-0.325, -0.1 + line * 0.1, _rng.randf_range(-0.12, 0.12)), Vector3(0.01, 0.04, _rng.randf_range(0.1, 0.3)), glow.lightened(0.5))
	for i in 3:
		_solid(Vector3(0.2 + i * 0.75, 0.75, 4.7), Vector3(0.7, 1.5, 0.5), Color("5d7a68"))
		for drawer in 4:
			_box(Vector3(0.2 + i * 0.75, 0.22 + drawer * 0.36, 4.43), Vector3(0.6, 0.3, 0.04), Color("7c9a86"))
			_box(Vector3(0.2 + i * 0.75, 0.24 + drawer * 0.36, 4.4), Vector3(0.2, 0.05, 0.04), CREAM)
	_sign("ARCHIWUM 1971–1989", Vector3(0.95, 1.85, 4.9), 0.0026, PI)


func _wardrobe() -> void:
	_solid(Vector3(5.6, 1.1, 2.0), Vector3(0.8, 2.2, 1.7), WOOD.darkened(0.15))
	_box(Vector3(5.18, 1.12, 2.0), Vector3(0.05, 1.96, 1.5), NAVY)
	_flush()
	# The tracksuit waits on its hanger. It disappears once Gienia puts it on.
	_suit = Node3D.new()
	add_child(_suit)
	_box(Vector3(5.1, 1.38, 2.0), Vector3(0.09, 0.74, 0.62), RED)
	_box(Vector3(5.1, 0.72, 1.86), Vector3(0.09, 0.62, 0.22), RED)
	_box(Vector3(5.1, 0.72, 2.14), Vector3(0.09, 0.62, 0.22), RED)
	for side in [-1, 1]:
		_box(Vector3(5.09, 1.36, 2.0 + side * 0.42), Vector3(0.09, 0.66, 0.17), RED, Vector3(side * -0.16, 0, 0))
		_box(Vector3(5.04, 1.36, 2.0 + side * 0.44), Vector3(0.03, 0.64, 0.04), CREAM, Vector3(side * -0.16, 0, 0))
	_box(Vector3(5.04, 1.38, 2.0), Vector3(0.02, 0.7, 0.03), CREAM)
	var before := get_child_count()
	_flush()
	for i in range(before, get_child_count()):
		var mesh := get_child(before)
		mesh.reparent(_suit)
