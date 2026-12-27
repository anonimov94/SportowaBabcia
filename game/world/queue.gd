extends "res://world/scenery.gd"
## In front of the co-op, winter 1981, five in the morning. The queue stands to the right
## of the door. Everything left of it is open snow, and that is where they come from.

const SNOW := Color("dfe8f2")
const FLAKES := 130
const DOOR := Vector3(-0.6, 0, -4.3)
## Where queue-jumpers appear.
const CORNERS := [Vector3(-10.4, 0, 3.6), Vector3(-9.6, 0, 7.6), Vector3(10.2, 0, 6.6), Vector3(0.6, 0, 9.6)]
const LINE := [[&"kolejka1", Vector3(1.7, 0, -3.7)], [&"kolejka2", Vector3(2.9, 0, -3.5)], [&"kolejka3", Vector3(4.1, 0, -3.8)], [&"kolejka1", Vector3(5.3, 0, -3.6)],
	[&"kolejka3", Vector3(6.5, 0, -3.8)], [&"kolejka2", Vector3(7.7, 0, -3.5)], [&"kolejka1", Vector3(8.9, 0, -3.7)]]

var _flakes := MultiMeshInstance3D.new()
var _paths: PackedVector3Array = []
var _clock := 0.0


func _ready() -> void:
	_rng.seed = 1981
	entries = {"start": [Vector3(-0.6, 0, -1.2), PI, Vector2(PI, -0.2)]}
	views = [
		[Vector3(-7.5, 3.4, 8.5), Vector3(-5.0, 2.9, 7.0), Vector3(0.8, 1.2, -4)],
		[Vector3(9.6, 1.7, 0.4), Vector3(6.4, 1.6, 0.0), Vector3(4.0, 1.1, -3.7)],
		[Vector3(-2.4, 1.3, 1.6), Vector3(-1.6, 1.25, 1.2), Vector3(-0.6, 1.15, -1.2)],
		[Vector3(-0.2, 1.6, -0.9), Vector3(-0.5, 1.6, -1.4), Vector3(-1.5, 1.35, -4.4)],
	]
	_sky(Color("3d5478"), Color("c2b9c4"), Color("b9c6e2"), 0.62, 0.014)
	_sun(Vector3(-28, -36, 0), Color("a9bfe8"), 0.42)
	_ground()
	_store()
	_street()
	_estate()
	_snowfall()


func _ground() -> void:
	_collision(Vector3(0, -0.25, 3), Vector3(50, 0.5, 40))
	for x in 5:
		for z in 4:
			_box(Vector3(-20 + x * 10, -0.06, 18 - z * 10), Vector3(10, 0.1, 10), SNOW.darkened(0.04 * ((x + z) % 2)))
	_flush()
	# Trodden snow where the queue has been standing since four.
	_box(Vector3(4.6, 0.0, -3.6), Vector3(10.6, 0.05, 1.7), Color("b4bfcd"))
	_box(Vector3(-0.6, 0.004, -2.2), Vector3(3.0, 0.05, 4.6), Color("c3ccd8"))
	for i in 46:
		_box(Vector3(_rng.randf_range(-9, 9), 0.0, _rng.randf_range(-3, 9)), Vector3(0.13, 0.03, 0.28), Color("b9c4d4"), Vector3(0, _rng.randf() * TAU, 0))
	_flush()
	_wall(Vector3(-11, 0, -5), Vector3(-11, 0, 10.4))
	_wall(Vector3(11, 0, -5), Vector3(11, 0, 10.4))
	_wall(Vector3(-11, 0, 10.4), Vector3(11, 0, 10.4))


func _store() -> void:
	_collision(Vector3(0, 2, -6.6), Vector3(24, 4, 4))
	_box(Vector3(0, 1.8, -6.7), Vector3(24, 3.6, 4), Color("cfc4ae"))
	_box(Vector3(0, 0.3, -4.68), Vector3(24, 0.6, 0.1), Color("8c8578"))
	_box(Vector3(0, 3.75, -6.4), Vector3(24.6, 0.3, 5), Color("7f7a70"))
	_box(Vector3(0, 3.98, -6.4), Vector3(24.6, 0.2, 5), SNOW)
	_flush()
	# The door is open. Inside there is light, a counter and very little else.
	_box(Vector3(-0.6, 1.15, -4.66), Vector3(1.5, 2.3, 0.08), Color("3f5f74"))
	_lit(Vector3(-0.6, 1.1, -4.6), Vector3(1.16, 2.06, 0.05), Color("ffd99a"))
	_lit(Vector3(4.6, 1.75, -4.64), Vector3(6.6, 1.7, 0.05), Color("ffcf8c"))
	_lit(Vector3(-6.0, 1.75, -4.64), Vector3(6.2, 1.7, 0.05), Color("f2c78c"))
	for middle in [4.6, -6.0]:
		for i in 5:
			_box(Vector3(middle - 3.2 + i * 1.6, 1.75, -4.6), Vector3(0.08, 1.75, 0.06), Color("6e6a62"))
		for y in [0.88, 2.62]:
			_box(Vector3(middle, y, -4.6), Vector3(6.8, 0.1, 0.1), Color("6e6a62"))
		# Pyramids of vinegar.
		for row in 4:
			for i in 4 - row:
				_box(Vector3(middle - 0.6 + i * 0.4 + row * 0.2, 1.06 + row * 0.3, -4.58), Vector3(0.16, 0.26, 0.06), Color("dfe9d8"))
	_flush()
	_sign("SPOŁEM", Vector3(-0.6, 3.15, -4.62), 0.0105, 0.0, Color("ff8a5a"))
	_sign("OCET", Vector3(-6.0, 2.25, -4.55), 0.0052, 0.0)
	_sign("RÓWNIEŻ OCET", Vector3(4.6, 2.25, -4.55), 0.0052, 0.0)
	_box(Vector3(0.62, 1.55, -4.58), Vector3(0.62, 0.84, 0.03), Color("f6f0de"))
	_flush()
	for line in [["PAPIER", 1.78], ["1 ROLKA", 1.56], ["NA OSOBĘ", 1.36]]:
		_sign(line[0], Vector3(0.62, line[1], -4.55), 0.0016, 0.0, Color("c8402a"))
	_light(Vector3(-0.6, 2.2, -3.4), Color("ffc27a"), 2.6, 6.5)
	_light(Vector3(4.6, 2.4, -3.2), Color("ffc27a"), 1.7, 6.0)
	_light(Vector3(-6.0, 2.4, -3.2), Color("ffc27a"), 1.5, 6.0)


func _street() -> void:
	# A newsagent's kiosk, a small Fiat under the snow and a lamp.
	_solid(Vector3(-8.6, 1.15, 0.2), Vector3(2.2, 2.3, 2.0), Color("5f8a6a"))
	_lit(Vector3(-7.47, 1.45, 0.2), Vector3(0.05, 0.8, 1.4), Color("ffd99a"))
	_box(Vector3(-8.6, 2.42, 0.2), Vector3(2.6, 0.2, 2.4), SNOW)
	_flush()
	_sign("RUCH", Vector3(-7.42, 2.08, 0.2), 0.0052, PI / 2)
	var car := Vector3(7.6, 0, 3.4)
	_collision(car + Vector3.UP * 0.6, Vector3(3.0, 1.2, 1.4))
	_box(car + Vector3.UP * 0.5, Vector3(3.0, 0.56, 1.36), Color("d8a23c"))
	_box(car + Vector3(0.1, 0.98, 0), Vector3(1.7, 0.5, 1.2), Color("d8a23c").darkened(0.1))
	_box(car + Vector3(0.1, 1.0, 0), Vector3(1.74, 0.34, 1.1), Color("5d7486"))
	_box(car + Vector3(0.1, 1.28, 0), Vector3(1.8, 0.16, 1.3), SNOW)
	_box(car + Vector3(-1.1, 0.83, 0), Vector3(0.8, 0.12, 1.3), SNOW)
	for x in [-0.95, 0.95]:
		for z in [-0.66, 0.66]:
			_ball(car + Vector3(x, 0.26, z), Vector3(0.52, 0.52, 0.2), Color("23262e"))
	for z in [-0.42, 0.42]:
		_ball(car + Vector3(-1.5, 0.56, z), Vector3(0.1, 0.22, 0.22), CREAM)
	_flush()
	for x in [-4.4, 4.4]:
		_lamp(x, 9.4)
	_box(Vector3(0, 0.12, 10.2), Vector3(22, 0.3, 0.9), SNOW)
	_flush()


func _estate() -> void:
	for i in 6:
		var at := Vector3(-27 + i * 11, 0, 25 + (i % 2) * 5)
		_box(at + Vector3.UP * 6, Vector3(9, 12, 6), Color("8b93a4").darkened(0.05 * (i % 3)))
		_box(at + Vector3.UP * 12.1, Vector3(9.2, 0.3, 6.2), SNOW)
		for floor_ in 5:
			for window in 4:
				var on := _rng.randf() < 0.24
				var pane := at + Vector3(-3.2 + window * 2.1, 1.8 + floor_ * 2.2, -3.05)
				if on:
					_lit(pane, Vector3(1.0, 1.0, 0.1), Color("ffcf8c"))
				else:
					_box(pane, Vector3(1.0, 1.0, 0.1), Color("55637c"))
	_flush()
	for side in [-1, 1]:
		for i in 3:
			var at := Vector3(side * (13.5 + i * 1.6), 0, -1.0 + i * 5)
			_box(at + Vector3.UP * 1.4, Vector3(0.24, 2.8, 0.24), Color("4a3f3c"))
			for j in 5:
				_box(at + Vector3(cos(j * 1.3) * 0.5, 2.4 + j * 0.3, sin(j * 1.3) * 0.5), Vector3(0.09, 1.2, 0.09), Color("4a3f3c"), Vector3(sin(j * 1.3) * 0.7, 0, -cos(j * 1.3) * 0.7))
	_flush()


func _snowfall() -> void:
	var flake := BoxMesh.new()
	flake.size = Vector3.ONE * 0.05
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = flake
	many.instance_count = FLAKES
	_flakes.multimesh = many
	_flakes.custom_aabb = AABB(Vector3(-11, 0, -4.4), Vector3(22, 7, 15))
	var white := StandardMaterial3D.new()
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flakes.material_override = white
	_flakes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flakes)
	for i in FLAKES:
		_paths.append(Vector3(_rng.randf_range(-11, 11), _rng.randf_range(0, 7), _rng.randf_range(-4.2, 10.4)))
	_process(0.0)


func _process(delta: float) -> void:
	_clock += delta
	for i in FLAKES:
		var from := _paths[i]
		var high := fposmod(from.y - _clock * (0.7 + 0.05 * (i % 7)), 7.0)
		_flakes.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(from.x + sin(_clock * 0.8 + i) * 0.35, high, from.z)))
