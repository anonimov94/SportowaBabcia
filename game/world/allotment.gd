extends "res://world/scenery.gd"
## Allotments "Jutrzenka" late in the afternoon. One path leads from the gate past the
## plots to the round lawn where the king keeps the main valve.

const Sprinkler := preload("res://world/sprinkler.gd")
const LAWN := Color("567f38")
const SOIL := Color("6a4630")
const PATH := Color("b3946a")
const WOODS := [Color("8fa9b8"), Color("c98a4e"), Color("a7b56a"), Color("d8a0a0")]
const FIRST := [[&"napastnik", Vector3(-1.6, 0, 2.6), PI], [&"biegacz", Vector3(1.8, 0, 1.4), PI]]
const SECOND := [[&"ochroniarz", Vector3(0.2, 0, -7.2), PI], [&"napastnik", Vector3(-2.4, 0, -6.0), PI], [&"biegacz", Vector3(2.6, 0, -5.8), PI]]
const KING_AT := Vector3(0, 0, -21.0)

var sprinklers: Array[Node3D] = []


func _ready() -> void:
	_rng.seed = 1973
	entries = {"start": [Vector3(0, 0, 12.6), 0.0, Vector2(0, -0.18)], "boss": [Vector3(0, 0, -11.4), 0.0, Vector2(0, -0.18)]}
	views = [
		[Vector3(0.6, 1.5, 16.0), Vector3(0.2, 3.2, 12.0), Vector3(0, 1.0, 2)],
		[Vector3(-1.2, 1.5, 10.2), Vector3(-1.0, 1.3, 7.4), Vector3(-5.0, 0.7, 6.6)],
		[Vector3(3.2, 1.2, 7.0), Vector3(1.6, 1.3, 6.0), Vector3(0, 1.1, 1.8)],
	]
	_sky(Color("6fb3dc"), Color("ffdca8"), Color("ffeccd"), 0.5)
	_sun(Vector3(-38, -42, 0), Color("ffd8a0"), 0.9)
	_ground()
	_plots()
	_meadow()
	_beyond()
	for at in [Vector3(-6.4, 0, -14.4), Vector3(6.4, 0, -16.4), Vector3(-4.6, 0, -23.2)]:
		var sprinkler := Sprinkler.create(self, at, atan2(at.x, at.z + 18.0))
		spots["sprinkler%d" % sprinklers.size()] = sprinkler.spot
		sprinklers.append(sprinkler)
	spots["valve"] = Spot.create(self, "Odkręć wodę", Vector3(0, 0, -23.7), 1.7)


func _ground() -> void:
	_collision(Vector3(0, -0.25, -6), Vector3(60, 0.5, 80))
	for x in 5:
		for z in 7:
			_box(Vector3(-20 + x * 10, -0.06, 20 - z * 10), Vector3(10, 0.1, 10), LAWN.darkened(0.06 * ((x + z) % 2)))
	_flush()
	for i in 30:
		_box(Vector3(_rng.randf_range(-0.12, 0.12), 0.0, 14.5 - i * 0.86), Vector3(2.9, 0.05, 0.92), PATH.darkened(_rng.randf_range(0, 0.08)))
	for z in [2.0, -6.4]:
		_box(Vector3(0, 0.005, z), Vector3(8.4, 0.05, 5.4), PATH.darkened(0.04))
	_flush()
	# Fences around everything, with an open gate behind Gienia.
	for side in [-1, 1]:
		_planks(Vector3(side * 9.4, 0, 15), Vector3(side * 9.4, 0, -26), 1.3, Color("b98f62"))
		_flush()
		_planks(Vector3(side * 1.7, 0, 15), Vector3(side * 9.4, 0, 15), 1.3, Color("b98f62"))
	_wall(Vector3(-1.8, 0, 15.1), Vector3(1.8, 0, 15.1))
	_planks(Vector3(-9.4, 0, -26), Vector3(9.4, 0, -26), 1.5, Color("b98f62"))
	for side in [-1, 1]:
		_solid(Vector3(side * 1.75, 1.3, 15), Vector3(0.2, 2.6, 0.2), Color("7c5a3c"))
	_box(Vector3(0, 2.7, 15), Vector3(4.4, 0.62, 0.1), Color("4d7a3f"))
	_flush()
	_sign("ROD „JUTRZENKA”", Vector3(0, 2.72, 14.93), 0.0054, PI)


## Six plots, each with a shed and its own idea of happiness.
func _plots() -> void:
	var number := 1
	for z in [9.6, -2.2, -10.2]:
		for side in [-1, 1]:
			var deep: float = 7.2 if z > 0 else 2.6 if z > -5 else 2.0
			var near: float = 2.1 if z > 0 else 4.7
			var middle := Vector3(side * (near + 9.0) / 2, 0, z)
			var wide := 9.0 - near
			_hedge(Vector3(side * near, 0, z), Vector3(0.4, 0.8, deep))
			for end in [-1, 1]:
				_hedge(middle + Vector3(0, 0, end * deep / 2), Vector3(wide, 0.8, 0.36))
			_beds(middle, wide, deep)
			_flush()
			if z > 0:
				_shed(Vector3(side * 7.2, 0, z - 1.6), number)
			else:
				_tree(middle + Vector3(side * 1.2, 0, 0), 2.6)
				_apples(middle + Vector3(side * 1.2, 0, 0))
			_gnome(middle + Vector3(-side * (wide / 2 - 0.7), 0, deep * 0.28), number)
			_flush()
			number += 1


func _hedge(at: Vector3, size: Vector3) -> void:
	_collision(at + Vector3.UP * 0.6, Vector3(size.x, 1.2, size.z))
	var count := maxi(2, roundi(maxf(size.x, size.z) / 0.5))
	for i in count:
		var along := (i + 0.5) / count - 0.5
		var spot := at + (Vector3(size.x * along, 0, 0) if size.x > size.z else Vector3(0, 0, size.z * along))
		_ball(spot + Vector3.UP * size.y * 0.45, Vector3(0.72, size.y * _rng.randf_range(0.95, 1.15), 0.72), Color("4f8a3c").darkened(_rng.randf_range(0, 0.16)))


func _beds(middle: Vector3, wide: float, deep: float) -> void:
	var rows := maxi(1, int(deep / 1.5))
	for row in rows:
		var z := middle.z + (row + 0.5) / rows * deep - deep / 2
		_box(Vector3(middle.x, 0.04, z), Vector3(wide - 1.4, 0.14, 0.72), SOIL)
		var crop := _rng.randi() % 4
		for i in int((wide - 1.8) / 0.55):
			var at := Vector3(middle.x - (wide - 1.9) / 2 + i * 0.55, 0.12, z + _rng.randf_range(-0.08, 0.08))
			match crop:
				0:
					_ball(at + Vector3.UP * 0.12, Vector3(0.38, 0.3, 0.38), Color("8fc25a"))
					_ball(at + Vector3.UP * 0.18, Vector3(0.22, 0.22, 0.22), Color("c4e08a"))
				1:
					_box(at + Vector3.UP * 0.45, Vector3(0.04, 0.9, 0.04), Color("a77b4a"))
					_ball(at + Vector3.UP * 0.5, Vector3(0.3, 0.7, 0.3), Color("4f8a3c"))
					for y in [0.35, 0.55, 0.72]:
						_ball(at + Vector3(_rng.randf_range(-0.14, 0.14), y, 0.13), Vector3.ONE * 0.13, Color("e2402e"))
				2:
					for j in 3:
						_box(at + Vector3((j - 1) * 0.06, 0.16, 0), Vector3(0.03, 0.32, 0.03), Color("5fa64a"), Vector3(0, 0, (j - 1) * 0.3))
				3:
					_box(at + Vector3.UP * 0.6, Vector3(0.05, 1.2, 0.05), Color("5b8c3f"))
					if i % 2 == 0:
						_ball(at + Vector3(0, 1.25, 0.05), Vector3(0.46, 0.46, 0.12), Color("ffc93a"))
						_ball(at + Vector3(0, 1.25, 0.1), Vector3(0.2, 0.2, 0.1), Color("5a3a24"))


func _shed(at: Vector3, number: int) -> void:
	var tint: Color = WOODS[number % WOODS.size()]
	_solid(at + Vector3.UP * 1.0, Vector3(2.4, 2.0, 2.0), tint)
	for i in 7:
		_box(at + Vector3(-1.05 + i * 0.35, 1.0, 1.01), Vector3(0.03, 2.0, 0.02), tint.darkened(0.25))
	for side in [-1, 1]:
		_box(at + Vector3(side * 0.66, 2.26, 0), Vector3(1.6, 0.1, 2.5), Color("8c4a38"), Vector3(0, 0, -side * 0.4))
	_box(at + Vector3(-0.5, 0.8, 1.03), Vector3(0.8, 1.6, 0.04), tint.darkened(0.35))
	_box(at + Vector3(0.6, 1.2, 1.03), Vector3(0.6, 0.6, 0.04), Color("cfe8f0"))
	for x in [0.45, 0.75]:
		_box(at + Vector3(x, 1.2, 1.06), Vector3(0.22, 0.56, 0.02), Color("fff1d8"))
	# A barrel for rain that never comes.
	_box(at + Vector3(1.55, 0.45, 0.7), Vector3(0.6, 0.9, 0.6), Color("3f6f92"))
	_flush()
	_sign("%d" % (70 + number), at + Vector3(-0.5, 1.72, 1.06), 0.003, 0.0)


func _apples(at: Vector3) -> void:
	for i in 9:
		var turn := i * 2.1
		_ball(at + Vector3(cos(turn) * 0.75, 1.5 + 0.14 * (i % 5), sin(turn) * 0.75), Vector3.ONE * 0.16, Color("de3a30"))


func _gnome(at: Vector3, number: int) -> void:
	_ball(at + Vector3.UP * 0.2, Vector3(0.3, 0.4, 0.26), WOODS[number % 4].darkened(0.2))
	_ball(at + Vector3.UP * 0.44, Vector3(0.2, 0.2, 0.2), Color("f7ad74"))
	_ball(at + Vector3(0, 0.38, -0.08), Vector3(0.16, 0.2, 0.1), Color("f4f0e6"))
	for i in 4:
		_ball(at + Vector3.UP * (0.54 + i * 0.06), Vector3(0.2 - i * 0.045, 0.12, 0.2 - i * 0.045), Color("ce2843"))


## The royal lawn: deckchair throne, valve and parasol.
func _meadow() -> void:
	for ring in 5:
		for i in 26:
			var turn := TAU * i / 26
			_box(Vector3(cos(turn) * (1.0 + ring * 1.55), 0.0, -18.2 + sin(turn) * (1.0 + ring * 1.4)), Vector3(1.75, 0.05, 1.6), Color("648f40").darkened(0.07 * (ring % 2)), Vector3(0, -turn, 0))
	_flush()
	for side in [-1, 1]:
		_hedge(Vector3(side * 5.3, 0, -11.9), Vector3(7.6, 0.9, 0.4))
	_flush()
	# The valve that waters everyone.
	_solid(Vector3(0, 0.45, -24.9), Vector3(1.1, 0.9, 0.8), Color("7a8794"))
	_box(Vector3(0, 1.15, -24.75), Vector3(0.12, 0.5, 0.12), STEEL)
	for i in 10:
		var turn := TAU * i / 10
		_ball(Vector3(cos(turn) * 0.42, 1.35 + sin(turn) * 0.42, -24.5), Vector3.ONE * 0.17, RED)
	for i in 3:
		_box(Vector3(0, 1.35, -24.5), Vector3(0.8, 0.06, 0.05), RED.darkened(0.2), Vector3(0, 0, PI * i / 3))
	for x in [-1, 1]:
		_box(Vector3(x * 3.2, 0.16, -24.9), Vector3(5.4, 0.2, 0.2), Color("7a8794"))
	# A deckchair with royal ambitions.
	_solid(Vector3(3.3, 0.24, -23.4), Vector3(0.9, 0.48, 1.0), Color("a3245a"))
	_box(Vector3(3.3, 0.95, -23.95), Vector3(0.9, 1.3, 0.12), Color("a3245a"), Vector3(-0.3, 0, 0))
	for i in 5:
		_ball(Vector3(2.94 + i * 0.18, 1.62 + 0.1 * (i % 2), -24.1), Vector3(0.14, 0.24, 0.14), Color("ffc93a"))
	_box(Vector3(4.6, 1.2, -23.8), Vector3(0.07, 2.4, 0.07), CREAM)
	for i in 8:
		var turn := TAU * i / 8
		_box(Vector3(4.6 + cos(turn) * 0.62, 2.36, -23.8 + sin(turn) * 0.62), Vector3(1.24, 0.05, 1.0), [Color("ffc93a"), Color("a3245a")][i % 2], Vector3(0, -turn, 0.22))
	_box(Vector3(0, 1.98, -25.95), Vector3(7.6, 0.6, 0.06), CREAM)
	_flush()
	_sign("WODA TYLKO ZA OKAZANIEM POKŁONU", Vector3(0, 1.98, -25.9), 0.0048, 0.0, Color("a3245a"))


func _beyond() -> void:
	for i in 9:
		_tree(Vector3(-13.5 - _rng.randf() * 4, 0, 14 - i * 5), _rng.randf_range(3.6, 5.6))
		_tree(Vector3(13.5 + _rng.randf() * 4, 0, 13 - i * 5), _rng.randf_range(3.6, 5.6))
	_flush()
	for i in 5:
		var at := Vector3(-24 + i * 12, 0, -46 - (i % 2) * 6)
		_box(at + Vector3.UP * 6.5, Vector3(9, 13, 6), Color("b8a48e").darkened(0.05 * i))
		for floor_ in 5:
			for window in 4:
				_box(at + Vector3(-3.2 + window * 2.1, 2.0 + floor_ * 2.3, 3.05), Vector3(1.0, 1.1, 0.1), Color("7f9db0"))
	for i in 7:
		_tree(Vector3(-15 + i * 5, 0, -30.5 - _rng.randf() * 2), _rng.randf_range(3.4, 4.8))
	_flush()
