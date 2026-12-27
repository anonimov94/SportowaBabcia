extends "res://world/scenery.gd"
## The yard behind block B at night. The carpet-beating frame carries lights now, the
## asphalt is a dance floor and three columns of loudspeakers keep everyone awake.

const Dancefloor := preload("res://world/dancefloor.gd")
const Speaker := preload("res://world/speaker.gd")
const Beat := preload("res://world/beat.gd")
const WALL := [Color("5b5570"), Color("655a72"), Color("544f6b")]
const FIRST := [[&"napastnik", Vector3(-2.6, 0, -0.6), PI], [&"biegacz", Vector3(2.8, 0, -1.4), PI]]
const SECOND := [[&"ochroniarz", Vector3(0.4, 0, -4.8), PI], [&"napastnik", Vector3(4.6, 0, -3.4), PI]]
const SEBIX_AT := Vector3(0, 0, -5.4)

var clock: Node = Beat.new()
var dancefloor: Node3D = Dancefloor.new()
var speakers: Array[Node3D] = []

var _beams: Array[OmniLight3D] = []
var _windows := MeshInstance3D.new()


func _ready() -> void:
	_rng.seed = 1973
	entries = {"start": [Vector3(0, 0, 9.4), 0.0, Vector2(0, -0.2)], "boss": [Vector3(0, 0, 4.8), 0.0, Vector2(0, -0.2)]}
	views = [
		[Vector3(-8.4, 5.4, 10.4), Vector3(-6.6, 4.6, 9.4), Vector3(0.6, 0.8, -3)],
		[Vector3(3.4, 1.5, -4.2), Vector3(2.2, 1.6, -4.8), Vector3(0, 1.9, -8.8)],
		[Vector3(-2.8, 1.4, 2.4), Vector3(-3.4, 1.4, 1.2), Vector3(-7.4, 1.3, -3)],
	]
	_sky(Color("0f1230"), Color("41305e"), Color("7d74b8"), 0.5, 0.012)
	_sun(Vector3(-50, 30, 0), Color("7f8fd8"), 0.3)
	_ground()
	_blocks()
	_stage()
	_yard()
	add_child(clock)
	add_child(dancefloor)
	dancefloor.clock = clock
	for row in [[Vector3(-7.9, 0, -3.2), PI / 2, 0], [Vector3(7.9, 0, -3.2), -PI / 2, 2], [Vector3(-7.9, 0, 3.4), PI / 2, 4]]:
		var speaker := Speaker.create(self, row[0], row[1], Dancefloor.COLORS[row[2]])
		speaker.clock = clock
		speakers.append(speaker)
	for i in 3:
		var beam := OmniLight3D.new()
		beam.light_color = Dancefloor.COLORS[i * 2]
		beam.omni_range = 9.0
		beam.position = Vector3(-4.5 + i * 4.5, 3.6, -5.5 + (i % 2) * 5.0)
		add_child(beam)
		_beams.append(beam)


func lights_out() -> void:
	for beam in _beams:
		beam.visible = false


func _process(_delta: float) -> void:
	for i in _beams.size():
		_beams[i].light_energy = 1.1 + 0.9 * clock.pulse()


func _ground() -> void:
	_collision(Vector3(0, -0.25, 0), Vector3(50, 0.5, 40))
	for x in 5:
		for z in 4:
			_box(Vector3(-20 + x * 10, -0.06, 15 - z * 10), Vector3(10, 0.1, 10), Color("3c3b52").darkened(0.05 * ((x + z) % 2)))
	_flush()
	for x in 9:
		_box(Vector3(-8 + x * 2, 0.0, 8.6), Vector3(1.94, 0.05, 3.6), Color("54526a").darkened(0.06 * (x % 2)))
	_flush()
	_wall(Vector3(-8.9, 0, -9.6), Vector3(-8.9, 0, 11))
	_wall(Vector3(8.9, 0, -9.6), Vector3(8.9, 0, 11))
	_wall(Vector3(-8.9, 0, 11), Vector3(8.9, 0, 11))
	_wall(Vector3(-8.9, 0, -7.9), Vector3(8.9, 0, -7.9))


## Three blocks around the yard. Nobody sleeps, and it shows in the windows.
func _blocks() -> void:
	_block(Vector3(0, 0, -14.6), 0.0, 9, 0)
	_flush()
	_block(Vector3(-14.4, 0, 1), PI / 2, 8, 1)
	_flush()
	_block(Vector3(14.4, 0, 1), -PI / 2, 8, 2)
	_flush()
	_sign("KLATKA B", Vector3(0, 2.66, -11.42), 0.005, 0.0)


func _block(at: Vector3, turn: float, wide: int, tint: int) -> void:
	var frame := Basis(Vector3.UP, turn)
	var size := Vector3(wide * 2.5, 13.0, 6.0)
	_box(at + Vector3.UP * 6.5, size, WALL[tint], Vector3(0, turn, 0))
	for floor_ in 5:
		for i in wide:
			if floor_ == 0 and i == wide / 2:
				_box(at + frame * Vector3(0, 1.2, 3.04), Vector3(1.5, 2.4, 0.1), Color("8a7a66"), Vector3(0, turn, 0))
				continue
			var spot := at + frame * Vector3((i - (wide - 1) / 2.0) * 2.4, 1.7 + floor_ * 2.4, 3.03)
			_box(spot, Vector3(1.4, 1.3, 0.06), Color("cfc6d6"), Vector3(0, turn, 0))
			var lit := _rng.randf() < 0.58
			if lit:
				_lit(spot + frame * Vector3(0, 0, 0.05), Vector3(1.16, 1.06, 0.04), [Color("ffcf8c"), Color("ffe0b0"), Color("a8d8ff")][_rng.randi() % 3], Vector3(0, turn, 0))
				if _rng.randf() < 0.45:
					# Somebody in a nightcap looks down and counts the hours.
					_ball(spot + frame * Vector3(0.1, -0.24, 0.12), Vector3(0.36, 0.5, 0.1), COATS[_rng.randi() % COATS.size()].darkened(0.3))
					_ball(spot + frame * Vector3(0.1, 0.08, 0.13), Vector3(0.24, 0.28, 0.12), FACES[_rng.randi() % 3].darkened(0.1))
			else:
				_box(spot + frame * Vector3(0, 0, 0.05), Vector3(1.16, 1.06, 0.04), Color("2c2f4c"), Vector3(0, turn, 0))
		if floor_ > 0:
			for i in range(1, wide, 3):
				var rail := at + frame * Vector3((i - (wide - 1) / 2.0) * 2.4, 0.95 + floor_ * 2.4, 3.5)
				_box(rail, Vector3(2.1, 0.8, 0.9), [Color("8a5a7a"), Color("5a7a8a"), Color("8a7a5a")][floor_ % 3], Vector3(0, turn, 0))


## The carpet frame every yard used to have. It has never held so many watts.
func _stage() -> void:
	for x in [-2.6, 2.6]:
		_solid(Vector3(x, 1.5, -8.7), Vector3(0.12, 3.0, 0.12), Color("7f8aa0"))
	for y in [1.9, 2.95]:
		_box(Vector3(0, y, -8.7), Vector3(5.3, 0.1, 0.1), Color("7f8aa0"))
	for i in 5:
		_box(Vector3(-2.1 + i * 1.05, 2.72, -8.62), Vector3(0.3, 0.34, 0.3), Color("23202f"))
		_lit(Vector3(-2.1 + i * 1.05, 2.66, -8.46), Vector3(0.22, 0.22, 0.05), Dancefloor.COLORS[i])
	# A console made of an ironing board, with two turntables and a jar for tips.
	_solid(Vector3(0, 0.5, -8.6), Vector3(2.6, 1.0, 0.8), Color("332c48"))
	_box(Vector3(0, 1.03, -8.55), Vector3(2.9, 0.07, 0.9), Color("d9d2e8"))
	for x in [-0.8, 0.8]:
		for i in 6:
			_box(Vector3(x, 1.09, -8.5), Vector3(0.62, 0.03, 0.2), Color("15121f"), Vector3(0, PI * i / 6, 0))
		_ball(Vector3(x, 1.11, -8.5), Vector3(0.2, 0.05, 0.2), Color("ff3f9a"))
	for i in 5:
		_lit(Vector3(-0.24 + i * 0.12, 1.1, -8.4), Vector3(0.05, 0.05, 0.16), Dancefloor.COLORS[i])
	_flush()
	_box(Vector3(0, 0.55, -8.17), Vector3(2.4, 0.7, 0.03), Color("15121f"))
	_flush()
	_sign("DJ SEBIX", Vector3(0, 0.56, -8.14), 0.0056, 0.0, Color("45e0ff"))


func _yard() -> void:
	for side in [-1, 1]:
		_solid(Vector3(side * 6.2, 0.24, 9.8), Vector3(2.2, 0.1, 0.5), Color("a5703f"))
		for x in [-0.8, 0.8]:
			_box(Vector3(side * 6.2 + x, 0.12, 9.8), Vector3(0.12, 0.24, 0.4), STEEL)
		_tree(Vector3(side * 10.4, 0, 8.6), 4.2, [Color("3f5a4a"), Color("35503f"), Color("4a6650")])
	# A sandpit, a row of bins and the notice nobody has read.
	_box(Vector3(-10.3, 0.1, 3.0), Vector3(1.8, 0.2, 2.4), Color("9a8560"))
	for i in 3:
		_box(Vector3(10.3, 0.6, 1.6 + i * 1.1), Vector3(0.8, 1.2, 0.8), [Color("4a7a5a"), Color("4a6a9a"), Color("a08a3a")][i])
	_box(Vector3(3.0, 1.5, 11.1), Vector3(2.6, 1.2, 0.08), CREAM)
	_flush()
	_sign("CISZA NOCNA", Vector3(3.0, 1.7, 11.04), 0.0036, PI, RED)
	_sign("22:00 – 6:00", Vector3(3.0, 1.3, 11.04), 0.003, PI, NAVY)
	_light(Vector3(-5.4, 3.0, 9.0), Color("ffbb7a"), 2.0, 7.0)
	_light(Vector3(5.4, 3.0, 9.0), Color("ffbb7a"), 2.0, 7.0)
	_light(Vector3(0, 2.6, -7.2), Color("45e0ff"), 1.8, 6.0)
