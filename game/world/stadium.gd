extends "res://world/scenery.gd"
## The railwaymen's stadium, 1971. A cinder track shaped like a U: down one straight,
## around the bend, up the other. Distances run along the middle of the track.

const Hurdle := preload("res://world/hurdle.gd")
const CINDER := Color("b9643f")
const GRASS := Color("6f9148")
const LIME := Color("f4ead2")
const STRAIGHT := 40.0
const RADIUS := 9.0
const BEND := PI * RADIUS
const LENGTH := STRAIGHT * 2 + BEND
const HALF := 2.6
const LANES := [-1.95, -0.65, 0.65, 1.95]
## Gienia runs in the second lane from the inside.
const LANE := 1
const HURDLES := [11.0, 20.0, 29.0, 38.0, 80.0, 89.0, 98.0]
const DITCH := Vector2(52.6, 54.2)
const START := 1.0
const FINISH := LENGTH - 3.0

var hurdles: Array[Node3D] = []
var _tiers: Array[Node3D] = []
var _cheer := 0.0
var _clock := 0.0


func _ready() -> void:
	_rng.seed = 1971
	var from := at(START, LANES[LANE])
	entries = {"start": [from, 0.0, Vector2(0.0, -0.2)]}
	views = [
		[Vector3(6.2, 1.5, -5.2), Vector3(7.6, 1.4, -4.4), Vector3(8.35, 1.2, -1.0)],
		[Vector3(1, 7, -8), Vector3(-1, 5, -14), Vector3(0, 0.5, -34)],
		[Vector3(12.6, 2.0, -6), Vector3(12.6, 2.0, -14), Vector3(18, 2.4, -20)],
		[Vector3(9.6, 1.1, 2.6), Vector3(9.0, 1.3, 2.3), Vector3(8.35, 1.25, -1.0)],
		[Vector3(8.3, 1.5, 2.6), Vector3(8.3, 2.2, 3.4), Vector3(8.6, 0.8, -12)],
	]
	_light_up()
	_field()
	_track()
	_ropes()
	_stands()
	_gate()
	for along: float in HURDLES:
		for lane in LANES:
			var hurdle := Hurdle.create(self, at(along, lane), heading(along))
			hurdle.along = along
			hurdle.lane = LANES.find(lane)
			hurdles.append(hurdle)


# --- The course ------------------------------------------------------------------

## A point this far along the track. `out` is the way from its middle, away from the grass.
static func at(along: float, out := 0.0) -> Vector3:
	var reach := RADIUS + out
	if along < STRAIGHT:
		return Vector3(reach, 0, -along)
	if along < STRAIGHT + BEND:
		var turn := (along - STRAIGHT) / RADIUS
		return Vector3(cos(turn) * reach, 0, -STRAIGHT - sin(turn) * reach)
	return Vector3(-reach, 0, -STRAIGHT + (along - STRAIGHT - BEND))


## Which way a runner faces there.
static func heading(along: float) -> float:
	return clampf((along - STRAIGHT) / BEND, 0.0, 1.0) * PI


## How far along the track this point lies.
static func progress(point: Vector3) -> float:
	if point.z > -STRAIGHT:
		return -point.z if point.x > 0.0 else STRAIGHT + BEND + point.z + STRAIGHT
	return STRAIGHT + atan2(-point.z - STRAIGHT, point.x) * RADIUS


func cheer(strength := 1.0) -> void:
	_cheer = strength


func _process(delta: float) -> void:
	_clock += delta
	_cheer = move_toward(_cheer, 0.12, delta * 0.35)
	for i in _tiers.size():
		_tiers[i].position.y = absf(sin(_clock * (5.0 + i * 0.7) + i * 1.9)) * 0.16 * _cheer


# --- Building ----------------------------------------------------------------------

func _light_up() -> void:
	_sky(Color("7fb4d6"), Color("ffe6bd"), Color("ffeccf"), 0.6)
	_sun(Vector3(-42, 28, 0), Color("ffdca4"), 0.95)


func _field() -> void:
	_collision(Vector3(0, -0.25, -24), Vector3(70, 0.5, 90))
	for x in 5:
		for z in 6:
			_box(Vector3(-28 + x * 14, -0.08, 14 - z * 14), Vector3(14, 0.1, 14), GRASS.darkened(0.05 * ((x + z) % 2)))
	# A long jump pit, a goal and the mascot of the plant on the grass inside.
	_box(Vector3(0, -0.02, -12), Vector3(2.6, 0.06, 7), Color("e6cf98"))
	for x in [-2.0, 2.0]:
		_box(Vector3(x, 1.1, -30), Vector3(0.1, 2.2, 0.1), LIME)
	_box(Vector3(0, 2.2, -30), Vector3(4.1, 0.1, 0.1), LIME)
	_flush()


func _track() -> void:
	var parts := 46
	for i in parts:
		var along := LENGTH * (i + 0.5) / parts
		var long := LENGTH / parts
		if along > STRAIGHT and along < STRAIGHT + BEND:
			long *= (RADIUS + HALF) / RADIUS
		_box(at(along) + Vector3.DOWN * 0.03, Vector3(HALF * 2 + 0.4, 0.1, long + 0.12), CINDER.darkened(0.06 * (i % 2)), Vector3(0, heading(along), 0))
	for lane in 5:
		var out := -HALF + lane * 1.3
		for i in 90:
			var along := LENGTH * (i + 0.5) / 90
			_box(at(along, out) + Vector3.UP * 0.026, Vector3(0.05, 0.012, LENGTH / 90 * (RADIUS + out) / RADIUS if along > STRAIGHT and along < STRAIGHT + BEND else LENGTH / 90), LIME, Vector3(0, heading(along), 0))
	for along: float in [START - 0.6, FINISH]:
		_box(at(along) + Vector3.UP * 0.028, Vector3(HALF * 2, 0.014, 0.14), LIME, Vector3(0, heading(along), 0))
	# The ditch: a beam in front, then water.
	var middle := (DITCH.x + DITCH.y) / 2
	var turn := heading(middle)
	_box(at(middle) + Vector3.UP * 0.025, Vector3(HALF * 2 + 0.3, 0.03, DITCH.y - DITCH.x), Color("4f8fb5"), Vector3(0, turn, 0))
	for i in 7:
		_box(at(middle + _rng.randf_range(-0.6, 0.6), _rng.randf_range(-2.2, 2.2)) + Vector3.UP * 0.045, Vector3(0.6, 0.01, 0.05), Color("bfe4ee"), Vector3(0, turn, 0))
	for along: float in [DITCH.x - 0.12, DITCH.y + 0.1]:
		_box(at(along) + Vector3.UP * 0.07, Vector3(HALF * 2 + 0.3, 0.14, 0.16), Color("8a5a3a"), Vector3(0, heading(along), 0))
	_flush(0.95)


## White ropes on both sides. They keep the race on the track.
func _ropes() -> void:
	for out: float in [-HALF - 0.25, HALF + 0.25]:
		var before := at(-4.0, out)
		for i in range(1, 45):
			var along := -4.0 + (LENGTH + 8.0) * i / 44.0
			var here := at(along, out)
			_wall(before, here, 1.15, 0.12)
			_box(before + Vector3.UP * 0.4, Vector3(0.07, 0.8, 0.07), LIME if i % 2 else Color("c8402a"))
			var way := here - before
			_box(before.lerp(here, 0.5) + Vector3.UP * 0.74, Vector3(way.length(), 0.03, 0.03), LIME, Vector3(0, atan2(-way.z, way.x), 0))
			before = here
	_flush()
	_wall(at(-3.2, -HALF - 0.4), at(-3.2, HALF + 0.4), 1.15)
	_wall(at(LENGTH + 3.4, -HALF - 0.4), at(LENGTH + 3.4, HALF + 0.4), 1.15)


func _stands() -> void:
	for side in [-1, 1]:
		for row in 3:
			var x: float = side * (15.2 + row * 1.3)
			_box(Vector3(x, 0.25 + row * 0.42, -20), Vector3(1.3, 0.5 + row * 0.84, 40), Color("a98a68").darkened(0.08 * row))
		_flush()
		for row in 3:
			var x: float = side * (15.2 + row * 1.3)
			for i in 30:
				if _rng.randf() < 0.86:
					_person(Vector3(x, 0.5 + row * 0.84, -1.0 - i * 1.32 + _rng.randf_range(-0.2, 0.2)), COATS[_rng.randi() % COATS.size()], COATS[_rng.randi() % COATS.size()].lightened(0.2))
			_tiers.append(_gather())
	# Behind the bend: poplars, the plant and its chimneys.
	for i in 13:
		var turn := PI * i / 12.0
		_tree(Vector3(cos(turn) * 24, 0, -42 - sin(turn) * 16), _rng.randf_range(4.5, 7.0))
	_flush()
	for block in [[-14.0, 8.0, 16.0], [4.0, 10.0, 20.0], [22.0, 7.0, 14.0]]:
		_box(Vector3(block[0], block[1] / 2, -78), Vector3(block[2], block[1], 6), Color("b9a48c"))
		for i in 6:
			_box(Vector3(block[0] + (i - 2.5) * block[2] * 0.15, block[1] * 0.6, -74.9), Vector3(1.0, 1.4, 0.1), Color("7f94a3"))
	for x in [-6.0, 12.0]:
		_box(Vector3(x, 10, -80), Vector3(1.6, 20, 1.6), Color("a5614a"))
		_box(Vector3(x, 18, -80), Vector3(1.7, 1.2, 1.7), LIME)
	_flush()
	_banner("SPORT TO ZDROWIE", Vector3(13.6, 1.0, -12), -PI / 2, 5.6, Color("c8402a"))
	_banner("KOLEJARZ GÓRĄ, RESZTA PO TORACH", Vector3(13.6, 1.0, -26), -PI / 2, 9.4, Color("2f5f86"))
	_banner("W ZDROWYM CIELE ZDROWE CIELĘ", Vector3(-13.6, 1.0, -20), PI / 2, 8.6, Color("4d7a3f"))


func _banner(text: String, where: Vector3, turn: float, wide: float, tint: Color) -> void:
	_box(where, Vector3(wide, 0.8, 0.06), tint, Vector3(0, turn, 0))
	_flush()
	_sign(text, where + Vector3(sin(turn), 0, cos(turn)) * 0.05, 0.0056, turn, LIME)


func _gate() -> void:
	# An arch over the start and the finish.
	for x in [-HALF - 0.6, HALF + 0.6]:
		for side in [-1, 1]:
			_box(Vector3(side * RADIUS + x, 1.9, 1.4), Vector3(0.22, 3.8, 0.22), LIME)
	for side in [-1, 1]:
		_box(Vector3(side * RADIUS, 3.7, 1.4), Vector3(HALF * 2 + 1.6, 0.9, 0.12), Color("c8402a"))
	_flush()
	_sign("SPARTAKIADA 1971", Vector3(-RADIUS, 3.72, 1.33), 0.0066, PI, LIME)
	_sign("START", Vector3(RADIUS, 3.72, 1.33), 0.0085, PI, LIME)
	_sign("SPARTAKIADA 1971", Vector3(RADIUS, 3.72, 1.48), 0.0066, 0.0, LIME)
	_sign("META", Vector3(-RADIUS, 3.72, 1.48), 0.0085, 0.0, LIME)
	# The podium on the grass by the finish.
	for step in [[0.0, 0.62], [-1.0, 0.42], [1.0, 0.28]]:
		_solid(Vector3(-2.6 + step[0], step[1] / 2, 0.6), Vector3(0.96, step[1], 0.9), LIME)
	_flush()
	for step in [["1", 0.0, 0.4], ["2", -1.0, 0.22], ["3", 1.0, 0.14]]:
		_sign(step[0], Vector3(-2.6 + step[1], step[2], 1.06), 0.0034, 0.0, Color("c8402a"))
