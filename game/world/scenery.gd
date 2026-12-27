extends "res://world/builder.gd"
## Things that places of the album share: skies, trees, fences and simple crowds.

const Spot := preload("res://world/spot.gd")
const LEAVES := [Color("6fa04a"), Color("5b8c3f"), Color("86ad4f")]
const BARK := Color("6b4a35")
const COATS := [Color("8a5a44"), Color("4f6a86"), Color("7a7f56"), Color("a8483c"), Color("c79a4a"), Color("5f5a72"), Color("d9cba8"), Color("44606a")]
const FACES := [Color("f7ad74"), Color("eda06a"), Color("f9bd8b")]

var spots := {}
var entries := {}
## Camera moves for a story: [from, to, target].
var views: Array = []


func _sky(top: Color, horizon: Color, ambient: Color, strength: float, fog := 0.004) -> Environment:
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = top
	sky.sky_horizon_color = horizon
	sky.ground_horizon_color = horizon
	sky.ground_bottom_color = horizon.darkened(0.4)
	sky.sun_angle_max = 0.0
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = ambient
	environment.ambient_light_energy = strength
	environment.fog_enabled = true
	environment.fog_light_color = horizon
	environment.fog_density = fog
	environment.fog_sky_affect = 0.1
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	return environment


func _sun(angles: Vector3, tint: Color, strength: float, reach := 34.0) -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = angles
	sun.light_color = tint
	sun.light_energy = strength
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = reach
	add_child(sun)


func _tree(at: Vector3, high := 3.4, leaves := LEAVES) -> void:
	_box(at + Vector3.UP * high * 0.3, Vector3(0.26, high * 0.6, 0.26), BARK)
	for i in 6:
		var turn := i * 2.4
		var out := Vector3(cos(turn), 0, sin(turn)) * high * 0.16 * (1.0 if i < 4 else 0.3)
		_ball(at + out + Vector3.UP * high * (0.62 + 0.07 * i), Vector3.ONE * high * _rng.randf_range(0.34, 0.48), (leaves[i % leaves.size()] as Color).darkened(_rng.randf_range(0.0, 0.12)))


## A spectator from far away: a coat, a head and something on it.
func _person(at: Vector3, coat: Color, hat: Color, turn := 0.0) -> void:
	_ball(at + Vector3.UP * 0.62, Vector3(0.46, 0.8, 0.34), coat)
	_ball(at + Vector3.UP * 1.12, Vector3(0.28, 0.32, 0.28), FACES[_rng.randi() % FACES.size()])
	_ball(at + Vector3(sin(turn) * 0.05, 1.23, cos(turn) * 0.05), Vector3(0.34, 0.22, 0.34), hat)


func _planks(from: Vector3, to: Vector3, high: float, tint: Color, solid := true) -> void:
	var way := to - from
	var turn := atan2(-way.z, way.x)
	var count := maxi(1, roundi(way.length() / 0.34))
	for i in count:
		_box(from.lerp(to, (i + 0.5) / count) + Vector3.UP * high / 2, Vector3(0.24, high * _rng.randf_range(0.94, 1.04), 0.05), tint.darkened(_rng.randf_range(0.0, 0.14)), Vector3(0, turn, 0))
	for y in [0.25, 0.75]:
		_box(from.lerp(to, 0.5) + Vector3.UP * high * y, Vector3(way.length(), 0.08, 0.04), tint.darkened(0.25), Vector3(0, turn, 0))
	if solid:
		_wall(from, to, maxf(high, 1.1))


## An invisible wall between two points.
func _wall(from: Vector3, to: Vector3, high := 1.2, thick := 0.2) -> void:
	var way := to - from
	var shape := BoxShape3D.new()
	shape.size = Vector3(way.length() + 0.1, high, thick)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = from.lerp(to, 0.5) + Vector3.UP * high / 2
	collider.rotation.y = atan2(-way.z, way.x)
	add_child(collider)


## Turns what has been built since the last flush into one node that can move.
func _gather(roughness := 0.9) -> Node3D:
	var group := Node3D.new()
	add_child(group)
	var before := get_child_count()
	_flush(roughness)
	for i in range(before, get_child_count()):
		get_child(before).reparent(group)
	return group
