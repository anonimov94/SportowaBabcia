extends "res://world/bazaar.gd"
## The rest of the market under the viaduct at night. Gienia comes in through the south wall
## on the left. Three ways lead to the square on -Z: the guarded gate, a gap between the
## stalls that the patrol walks past, and a grate to the railway tracks on +X.

const Neon := preload("res://world/neon.gd")
const Cartons := preload("res://world/cartons.gd")
const Train := preload("res://world/train.gd")
const PHOTO_AT := Vector3(7.5, 0, 11.28)
const SOUTH := 14.4
const TRACK := 14.7
const GATE_AT := Vector3(2.825, 0, 0.4)
const GAP_AT := Vector3(-7.35, 0, 0.4)
const GRATE_AT := Vector3(HALF + 0.1, 0, 9.0)
## Where the way along the tracks comes out, right by the rack of baskets.
const DOOR_AT := Vector3(HALF + 0.1, 0, -5.0)
## One walks around the north-western stalls, two stand at the gate.
const GUARDS := [
	[&"ochroniarz", Vector3(-10.4, 0, 2.4), -PI / 2],
	[&"napastnik", Vector3(1.5, 0, 1.9), PI],
	[&"biegacz", Vector3(4.1, 0, 1.9), PI],
]
const ROUND: Array[Vector3] = [Vector3(-10.4, 0, 2.4), Vector3(0.6, 0, 2.4), Vector3(0.6, 0, 6.8), Vector3(-10.4, 0, 6.8)]
const GLOW := Color("ffcf8f")

## Camera moves for the story: [from, to, target].
var views: Array = [
	[Vector3(-11.0, 5.6, 13.6), Vector3(-8.6, 4.9, 13.0), Vector3(0.5, 0.4, 3.4)],
	[Vector3(3.9, 1.9, 8.4), Vector3(3.2, 1.7, 6.6), Vector3(2.7, 1.4, 0.4)],
	[Vector3(-11.4, 2.2, 7.4), Vector3(-10.9, 1.9, 6.2), Vector3(-7.9, 1.1, 1.0)],
	[Vector3(9.9, 2.1, 12.2), Vector3(10.4, 1.9, 11.4), Vector3(12.9, 1.3, 8.6)],
]
var photo: Sprite3D
var train: Node3D
var gate_open := false
var grate_open := false
## After an alarm the gap and the door by the tracks are shut.
var locked := false
var _gate: StaticBody3D
var _grate: StaticBody3D
var _soup: Node3D


func _ready() -> void:
	entries = {"start": [Vector3(-10.5, 0, 12.3), 0.0, Vector2(0.0, -0.16)]}
	_shine = 6.0
	_row = [[-9.9, 3.6], [-4.4, 4.4], [8.0, 7.2]]
	_posts.pop_front()
	_square()
	_market_ground()
	_market_walls()
	_island(Vector3(-4.8, 0, 4.5), 6.8, 0, "CZOSNEK · RAJSTOPY")
	_island(Vector3(-4.8, 0, 9.5), 6.8, 1, "KASETY · ZEGARKI")
	_island(Vector3(7.1, 0, 4.5), 5.0, 2, "KAPCIE · FIRANKI")
	_island(Vector3(7.1, 0, 9.5), 5.0, 3, "STAROCIE")
	_antiques()
	_caravan()
	_tracks()
	_ways()
	_bulbs()
	_stack(Vector3(11.3, 0, 2.0), 1, 1)
	_flush()
	_soup = _flask(Vector3(11.3, 0.78, 2.2))
	for pile in [[Vector3(3.9, 0, 7.0), 0.3], [Vector3(-0.75, 0, 4.7), -0.2], [Vector3(11.2, 0, 13.4), 0.5]]:
		Cartons.create(self, pile[0], pile[1])
	train = Train.create(self, Vector3(TRACK, 0, 0))
	spots = {
		"photo": Spot.create(self, "Obejrzyj stare zdjęcie", PHOTO_AT, 1.25),
		"grate": Spot.create(self, "Otwórz kratę przy torach", GRATE_AT + Vector3(-0.7, 0, 0), 1.3),
		"soup": Spot.create(self, "Wypij rosół z termosu", Vector3(11.1, 0, 3.0), 1.4),
	}
	spots.grate.enabled = true


## The square is only a view from here.
func _physics_process(_delta: float) -> void:
	pass


## Which way has just led Gienia to the square, if any.
func way_at(at: Vector3) -> StringName:
	if at.x > 12.0:
		return &"tracks" if at.x < 12.35 and absf(at.z - DOOR_AT.z) < 0.75 else &""
	if at.z < 0.9 and absf(at.x - GAP_AT.x) < 0.75 and not locked:
		return &"back"
	return &"gate" if at.z < 0.6 and at.x > 0.0 else &""


## The alarm: somebody drops the shutters.
func lock() -> void:
	locked = true
	_bars(GAP_AT, 0.0)
	_bars(DOOR_AT, PI / 2)


func open_gate() -> void:
	gate_open = true
	_swing(_gate, Vector3(0.86, 0, -0.86), -PI / 2)


func open_grate() -> void:
	grate_open = true
	_swing(_grate, Vector3(0.75, 0, 0.75), 0.0)


func show_soup(there: bool) -> void:
	_soup.visible = there
	spots.soup.enabled = there


func _swing(door: StaticBody3D, aside: Vector3, turn: float) -> void:
	(door.get_child(0) as CollisionShape3D).disabled = true
	var swing := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	swing.tween_property(door, "position", door.position + aside, 0.5)
	swing.tween_property(door, "rotation:y", turn, 0.5)


# --- Building --------------------------------------------------------------------

func _light_up() -> void:
	super()
	for lamp in [[Vector3(-10.6, 3.5, 5.6), 2.6], [Vector3(-4.6, 3.3, 7.0), 2.4], [Vector3(1.4, 3.6, 4.6), 2.8], [Vector3(-7.6, 3.3, 12.4), 2.4],
			[Vector3(3.4, 3.3, 11.8), 2.4], [Vector3(7.4, 3.3, 7.0), 2.2], [Vector3(10.8, 3.2, 11.4), 2.4], [Vector3(9.6, 3.2, 2.4), 2.2]]:
		_light(lamp[0], Color("ffbf7d"), lamp[1], 5.8)
	_light(GAP_AT + Vector3(0, 2.5, 1.2), Color("ffb060"), 1.6, 3.2)
	_light(Vector3(12.9, 2.9, 7.4), Color("9fc4ff"), 2.0, 5.5)
	_light(Vector3(12.9, 2.9, -1.4), Color("9fc4ff"), 2.0, 5.5)


func _shut_gate() -> void:
	_gate = _bars(GATE_AT, 0.0, 1.74)
	_box(Vector3(2.825, 2.72, 0.4), Vector3(2.9, 0.34, 0.4), DARK)
	_flush()
	Neon.create(self, Vector3(2.825, 3.25, 0.62), 0.0, Vector2(3.4, 0.74), Color("ff9a2e"), [["BRAMA GŁÓWNA", 0.0, 0.0046, Color("ffd58a")]], 1.2)


## The same fence as on the square, but with an open door at the end of the tracks.
func _fence() -> void:
	for part in [[-DEEP - 0.2, DOOR_AT.z - 0.75], [DOOR_AT.z + 0.75, GRATE_AT.z - 0.75], [GRATE_AT.z + 0.75, SOUTH]]:
		_collision(Vector3(HALF + 0.1, 1.4, (part[0] + part[1]) / 2), Vector3(0.2, 2.8, part[1] - part[0]))
		for y in [0.25, 2.2]:
			_box(Vector3(HALF + 0.1, y, (part[0] + part[1]) / 2), Vector3(0.09, 0.09, part[1] - part[0]), DARK)
		for i in int((part[1] - part[0]) / 0.5) + 1:
			_box(Vector3(HALF + 0.1, 1.15, minf(part[0] + i * 0.5, part[1])), Vector3(0.05, 2.3, 0.05), Color("7d879c"))
		_flush()
	for at: Vector3 in [DOOR_AT, GRATE_AT]:
		for side in [-1, 1]:
			_box(at + Vector3(0, 1.3, side * 0.8), Vector3(0.16, 2.6, 0.12), Color("c99a3a"))
		_box(at + Vector3.UP * 2.62, Vector3(0.2, 0.14, 1.74), Color("c99a3a"))
	_flush()


func _market_ground() -> void:
	_collision(Vector3(2.0, -0.25, 9.0), Vector3(34, 0.5, 14))
	_collision(Vector3(17.0, -0.25, -6.0), Vector3(6, 0.5, 20))
	for x in 4:
		for z in 2:
			var center := Vector3(-9 + x * 6.0, -0.05, 6 + z * 6.0)
			for i in 2:
				for j in 2:
					var tint := Color("4c5166").darkened(_rng.randf_range(0.0, 0.1) + 0.07 * ((i + j) % 2))
					_box(center + Vector3(i * 3.0 - 1.5, 0, j * 3.0 - 1.5), Vector3(2.97, 0.1, 2.97), tint)
			_box(center + Vector3.DOWN * 0.02, Vector3(6, 0.1, 6), DARK)
			# Leaves, wrappers and a trampled cardboard box: what every market leaves behind.
			for i in 6:
				var at := Vector3(center.x + _rng.randf_range(-2.7, 2.7), 0.008, maxf(1.6, center.z + _rng.randf_range(-2.7, 2.7)))
				_box(at, Vector3(_rng.randf_range(0.1, 0.4), 0.012, _rng.randf_range(0.08, 0.26)),
						[Color("6f8a4c"), Color("c9bfa4"), Color("9a7148"), Color("a2504c")][i % 4].darkened(0.2), Vector3(0, i * 1.3, 0))
			_flush(0.6)


func _market_walls() -> void:
	for part in [[Vector3(-HALF - 0.2, 1.4, 3.6), Vector3(0.4, 2.8, 7.0)], [Vector3(-HALF - 0.2, 1.4, 10.9), Vector3(0.4, 2.8, 7.6)],
			[Vector3(-4.6, 1.4, SOUTH + 0.2), Vector3(10.0, 2.8, 0.4)], [Vector3(6.3, 1.4, SOUTH + 0.2), Vector3(11.8, 2.8, 0.4)]]:
		_solid(part[0], part[1], CONCRETE)
		_box(part[0] + Vector3.UP * 1.46, part[1] * Vector3(1, 0, 1) + Vector3(0.1, 0.14, 0.1), DARK)
		_box(part[0] + Vector3.DOWN * 1.0, part[1] * Vector3(1, 0, 1) + Vector3(0.03, 0.8, 0.03), Color("3f6f73"))
		_flush()
	# The way in, with the town behind it. Nobody goes home before the job is done.
	_solid(Vector3(-11.8, 1.6, SOUTH + 0.2), Vector3(0.6, 3.2, 0.5), Color("a64f43"))
	_solid(Vector3(-9.4, 1.6, SOUTH + 0.2), Vector3(0.6, 3.2, 0.5), Color("a64f43"))
	_box(Vector3(-10.6, 3.3, SOUTH + 0.2), Vector3(3.2, 0.5, 0.5), DARK)
	_collision(Vector3(-10.6, 1.4, SOUTH + 0.3), Vector3(2.0, 2.8, 0.2))
	for i in 7:
		_box(Vector3(-11.4 + i * 0.27, 1.3, SOUTH + 0.3), Vector3(0.05, 2.6, 0.05), Color("8d96a8"))
	_flush()
	_sign("BAZAR POD WIADUKTEM", Vector3(-10.6, 3.3, SOUTH - 0.07), 0.0026, PI, Color("ffd98a"))
	_sign("NIE KUPUJESZ, NIE DOTYKAJ", Vector3(-11.97, 1.9, 8.4), 0.0034, PI / 2)
	_sign("Reklamacje: nie", Vector3(-11.97, 1.45, 8.4), 0.0028, PI / 2, Color("ffba4a"))


## Two stalls back to back under one roof, with cloth sides nobody sees through.
## A radio, a brass clock and the print, on the quiet side facing the entrance.
func _antiques() -> void:
	var radio := Vector3(5.58, 1.37, 10.1)
	_box(radio, Vector3(1.33, 0.67, 0.58), WOOD.darkened(0.35))
	_box(radio + Vector3(0, 0, 0.295), Vector3(1.2, 0.53, 0.025), CREAM)
	for i in 12:
		_box(radio + Vector3(-0.54 + 0.055 * i, 0, 0.32), Vector3(0.02, 0.46, 0.03), WOOD)
	_lit(radio + Vector3(0.33, 0.11, 0.32), Vector3(0.41, 0.165, 0.03), GLOW)
	for x in [0.2, 0.45]:
		_ball(radio + Vector3(x, -0.1, 0.34), Vector3.ONE * 0.15, DARK)
	var clock := Vector3(6.87, 1.4, 10.17)
	_ball(clock, Vector3(0.69, 0.7, 0.36), ORANGE)
	_ball(clock + Vector3(0, 0, 0.08), Vector3(0.61, 0.61, 0.28), CREAM)
	_box(clock + Vector3(0, 0.1, 0.23), Vector3(0.025, 0.2, 0.02), NAVY)
	_box(clock + Vector3(0.06, 0, 0.23), Vector3(0.15, 0.035, 0.02), NAVY)
	for side in [-1, 1]:
		_ball(clock + Vector3(side * 0.22, 0.32, 0), Vector3(0.24, 0.14, 0.22), ORANGE)
	_box(Vector3(8.64, 1.07, 10.2), Vector3(1.28, 0.07, 0.6), RED.darkened(0.38))
	_flush()
	photo = Sprite3D.new()
	photo.texture = preload("res://ui/kolo.webp")
	photo.pixel_size = 1.03 / photo.texture.get_width()
	photo.rotation_degrees = Vector3(-22, -13, -4)
	photo.position = Vector3(8.64, 1.46, 10.23)
	photo.shaded = false
	add_child(photo)
	var rim := Sprite3D.new()
	rim.texture = GradientTexture2D.new()
	rim.texture.gradient = Gradient.new()
	rim.texture.gradient.colors = PackedColorArray([CREAM, CREAM])
	rim.pixel_size = 1.11 / rim.texture.get_width()
	rim.scale.y = 0.7
	rim.position.z = -0.005
	photo.add_child(rim)


func _island(at: Vector3, wide: float, look: int, goods: String) -> void:
	var cloth: Array = CLOTHS[look]
	_collision(at + Vector3.UP * 1.3, Vector3(wide, 2.6, 2.2))
	_box(at + Vector3.UP * 1.3, Vector3(wide - 0.1, 2.6, 0.12), DARK)
	for side in [-1, 1]:
		_box(at + Vector3(0, 0.48, side * 0.62), Vector3(wide - 0.12, 0.96, 0.84), cloth[0].darkened(0.3))
		_box(at + Vector3(0, 1.0, side * 0.64), Vector3(wide, 0.07, 0.94), WOOD)
		var count := roundi(wide / 0.55)
		for i in count:
			var x := (i + 0.5) * wide / count - wide / 2
			_box(at + Vector3(x, 2.62, side * 0.66), Vector3(wide / count, 0.05, 1.42), cloth[i % 2], Vector3(side * 0.24, 0, 0))
			_box(at + Vector3(x, 2.36, side * 1.36), Vector3(wide / count, 0.22, 0.03), cloth[i % 2].darkened(0.12))
		for i in int(wide / 0.8):
			if goods == "STAROCIE" and side > 0:
				continue
			_goods(at + Vector3(i * 0.8 - wide / 2 + 0.5, 1.03, side * 0.66), i + look + (side + 1))
		# Things on hangers: tights, tea towels, a tracksuit top nobody bought.
		for i in int(wide / 0.55):
			var tint: Color = [Color("c98f6a"), Color("2c2a38"), Color("b2475a"), Color("6f93b5")][(i * 3 + look) % 4]
			_box(at + Vector3(i * 0.55 - wide / 2 + 0.4, 1.86, side * 0.14), Vector3(0.34 if i % 2 else 0.16, 0.7, 0.04), tint)
		for end in [-1, 1]:
			_box(at + Vector3(end * (wide / 2 - 0.04), 1.25, side * 1.06), Vector3(0.09, 2.5, 0.09), WOOD.darkened(0.3))
	for end in [-1, 1]:
		for i in 4:
			_box(at + Vector3(end * (wide / 2 - 0.02), 1.3, i * 0.52 - 0.78), Vector3(0.05, 2.5, 0.52), cloth[i % 2].darkened(0.08))
	_flush()
	for side in [-1, 1]:
		var sign_at := at + Vector3(0, 2.92, side * 1.0)
		if goods == "STAROCIE" and side > 0:
			sign_at = at + Vector3(0, 2.12, 1.38)
		_box(sign_at, Vector3(wide * 0.62, 0.4, 0.06), DARK)
		_sign(goods, sign_at + Vector3(0, 0, side * 0.04), 0.0032, 0.0 if side > 0 else PI, Color("ffd98a"))
	_flush()


## It stands so that the gate can't see who walks along the southern stalls.
func _caravan() -> void:
	var at := Vector3(0.6, 0, 9.1)
	_collision(at + Vector3.UP * 1.3, Vector3(3.0, 2.6, 1.7))
	_box(at + Vector3.UP * 1.45, Vector3(3.0, 1.9, 1.6), PALE)
	_box(at + Vector3.UP * 0.86, Vector3(3.03, 0.34, 1.63), Color("c8573a"))
	_box(at + Vector3.UP * 2.45, Vector3(2.8, 0.16, 1.5), Color("d9c79a"))
	for x in [-0.8, 0.8]:
		for side in [-1, 1]:
			_ball(at + Vector3(x, 0.3, side * 0.72), Vector3(0.6, 0.6, 0.24), Color("1c1e2c"))
	for side in [-1, 1]:
		_lit(at + Vector3(0.3, 1.62, side * 0.81), Vector3(1.5, 0.62, 0.03), Color("ffdf9a") if side > 0 else Color("8a7a5c"))
		_box(at + Vector3(0.3, 1.24, side * 0.94), Vector3(1.7, 0.06, 0.3), WOOD)
		_box(at + Vector3(0.3, 2.12, side * 1.02), Vector3(1.8, 0.05, 0.5), Color("c8573a"), Vector3(side * 0.35, 0, 0))
		_sign("ZAPIEKANKI", at + Vector3(0, 2.62, side * 0.7), 0.0044, 0.0 if side > 0 else PI, Color("ffd98a"))
	_sign("dziś bez pieczarek", at + Vector3(-0.95, 1.55, 0.83), 0.0013, 0.0, Color("5a2f28"))
	# The rest of the gap is full of empty crates.
	_collision(Vector3(-1.15, 1.0, 9.2), Vector3(0.52, 2.0, 1.2))
	for i in 4:
		_box(Vector3(-1.15, 0.25 + i * 0.5, 9.2), Vector3(0.5 - 0.03 * i, 0.44, 1.1), WOOD.darkened(0.1 * (i % 2)), Vector3(0, 0.05 * (i - 1), 0))
	_flush()


## A narrow way along the fence. Twice something stands on it, and there is only the track.
func _tracks() -> void:
	_box(Vector3(14.6, -0.02, 3.6), Vector3(5.2, 0.1, 24.0), Color("3a3a48"))
	for x in [TRACK - 0.7, TRACK + 0.7]:
		_box(Vector3(x, 0.08, 11.8), Vector3(0.1, 0.16, 6.0), Color("8d96a8"))
	for i in 5:
		_box(Vector3(TRACK, 0.04, 8.8 + i * 1.6), Vector3(2.4, 0.1, 0.4), Color("4a4550"))
	# Yellow dashes: up to here the train doesn't reach.
	for i in 13:
		_box(Vector3(13.26, 0.04, 13.0 - i * 1.5), Vector3(0.09, 0.02, 0.8), Color("e8c04a"))
	_flush()
	for z in [9.6, 4.0, -1.6]:
		_solid(Vector3(16.8, 1.7, z - 0.4), Vector3(0.3, 3.4, 5.6), Color("4d566c"))
		for i in 3:
			_box(Vector3(16.6, 1.6, z - 2.2 + i * 1.8), Vector3(0.1, 2.6, 0.9), CLOTHS[(i + int(z)) % 4 if z > 0 else i][0].darkened(0.35))
		_flush()
	for heap in [4.2, -1.6]:
		_collision(Vector3(12.6, 0.55, heap), Vector3(0.8, 1.1, 1.2))
		for i in 8:
			_box(Vector3(12.6, 0.07 + 0.14 * i, heap), Vector3(0.78, 0.09, 1.2), Color("a8683a").darkened(0.06 * (i % 3)), Vector3(0, 0.04 * (i % 3 - 1), 0))
	_flush()
	# Both ends disappear in a tunnel.
	for end in [[SOUTH, 1], [-7.0, -1]]:
		var z: float = end[0]
		var way: int = end[1]
		_box(Vector3(TRACK, 2.1, z + way * 7.0), Vector3(4.4, 4.2, 13.8), Color("4d566c"))
		_box(Vector3(TRACK, 3.9, z + way * 0.05), Vector3(4.6, 0.5, 0.4), CONCRETE)
		for side in [-1, 1]:
			_box(Vector3(TRACK + side * 1.75, 1.8, z + way * 0.05), Vector3(0.6, 3.6, 0.4), CONCRETE)
		_lit(Vector3(TRACK, 1.75, z), Vector3(2.9, 3.5, 0.06), Color("05060d"))
		_collision(Vector3(14.6, 1.6, z + way * 0.1), Vector3(5.0, 3.2, 0.3))
		_flush()
	_box(Vector3(12.65, 1.2, -6.9), Vector3(0.9, 2.4, 0.12), Color("4d566c"))
	_box(Vector3(12.65, 1.2, SOUTH - 0.1), Vector3(0.9, 2.4, 0.12), Color("4d566c"))
	_flush()


func _ways() -> void:
	_grate = _bars(GRATE_AT, PI / 2)
	_box(GRATE_AT + Vector3(-0.12, 1.25, 0.92), Vector3(0.1, 0.34, 0.22), Color("c99a3a"))
	_lit(GRATE_AT + Vector3(-0.18, 1.32, 0.92), Vector3(0.02, 0.06, 0.1), Color("ff5a40"))
	_flush()
	_sign("TYLKO DLA KOLEI", GRATE_AT + Vector3(-0.12, 2.32, 0), 0.0026, -PI / 2, Color("ffba4a"))
	_sign("PRZEJŚCIA NIE MA", GAP_AT + Vector3(1.35, 2.35, 0.95), 0.0026, 0.0, Color("ffba4a"))
	_sign("BASEN KRYTY 300 m", Vector3(HALF + 0.22, 1.7, 1.4), 0.0026, PI / 2)


## Strings of bulbs over the lanes, for the picture only.
func _bulbs() -> void:
	for line in [[Vector3(-11.8, 3.5, 2.4), Vector3(1.4, 3.7, 2.4)], [Vector3(-11.8, 3.5, 7.0), Vector3(3.4, 3.7, 7.0)], [Vector3(-8.0, 3.5, 12.4), Vector3(11.4, 3.6, 12.4)],
			[Vector3(3.6, 3.6, 7.0), Vector3(11.6, 3.4, 7.0)]]:
		var from: Vector3 = line[0]
		var to: Vector3 = line[1]
		var count := int(from.distance_to(to) / 0.9)
		for i in count + 1:
			var t := i / float(count)
			var at := from.lerp(to, t) + Vector3.DOWN * 0.42 * sin(PI * fmod(t * 3.0, 1.0))
			_lit(at, Vector3.ONE * 0.1, [GLOW, GLOW, Color("ff8a6a"), Color("9fe0c8")][i % 4])
			if i:
				var before := from.lerp(to, (i - 1) / float(count)) + Vector3.DOWN * 0.42 * sin(PI * fmod((i - 1) / float(count) * 3.0, 1.0))
				var way := at - before
				_lit((at + before) / 2 + Vector3.UP * 0.07, Vector3(way.length(), 0.015, 0.015), Color("171b2b"), Vector3(0, 0, atan2(way.y, way.x)))
	_flush()
