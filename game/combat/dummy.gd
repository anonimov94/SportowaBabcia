extends StaticBody3D
## The stand stays fixed. The bag and beetroot share a pivot above the spring.

const INK := Color("172037")
const STEEL := Color("8797b4")
const CREAM := Color("fff3cf")
const GOLD := Color("ffac2c")
const RED := Color("e7253b")

const Sound := preload("res://core/sound.gd")
const Tell := preload("res://combat/tell.gd")
## Sparring: wait, lean back, then snap forward at Gienia.
const PAUSE := 1.2
const WINDUP := 0.9
const SNAP := 0.16
const REACH := 1.75

signal hit_taken(damage: float)
## A counter landed on the dummy.
signal countered

var hits := 0
var damage := 0.0
var last := 0.0
## The dummy hits back at this character, or stands still without one.
var partner: CharacterBody3D
var threat := false
var cue: bool:
	get:
		return _tell.cue
var _beat := 0.0
var _struck := false
var _tell: Node3D = Tell.new(1.95)
var _tilt := Vector2.ZERO
var _tilt_speed := Vector2.ZERO
var _surface := SurfaceTool.new()
var _cylinder := CylinderMesh.new()
var _sphere := SphereMesh.new()


func _ready() -> void:
	_cylinder.height = 1.0
	_cylinder.radial_segments = 24
	_cylinder.rings = 0
	_sphere.radial_segments = 16
	_sphere.rings = 8
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_stand()
	_finish_mesh(self, "Stand")
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_padding()
	_beetroot()
	_finish_mesh($Bag, "Padding")
	add_child(_tell)
	add_to_group("foes")


func take_hit(hit: Dictionary) -> StringName:
	hits += 1
	last = hit.damage
	damage += hit.damage
	var away: Vector3 = global_position - hit.from
	away.y = 0
	away = global_basis.inverse() * away.normalized()
	_tilt_speed += Vector2(away.z, -away.x) * (2.6 + hit.push)
	Sound.play(&"hit_cane" if hit.weapon == &"cane" else &"hit_bag", global_position)
	hit_taken.emit(hit.damage)
	if hit.get("counter", false):
		countered.emit()
	return &"hit"


func spar(with: CharacterBody3D) -> void:
	partner = with
	_beat = 0.0
	threat = false
	_tell.rest()


func time_to_impact() -> float:
	return maxf(0.0, PAUSE + WINDUP - _beat) if threat else INF


## Returns how far the padding leans towards the partner.
func _box(delta: float) -> float:
	var offset := partner.global_position - global_position
	offset.y = 0
	if not threat and offset.length() > REACH:
		return 0.0
	_beat += delta
	if _beat < PAUSE:
		return 0.0
	if not threat:
		threat = true
		_struck = false
		Sound.play(&"warn", global_position, -9)
	_tell.track(time_to_impact(), $Bag.global_transform * Vector3(0, 0.87, 0), delta)
	if _beat < PAUSE + WINDUP:
		return -0.42 * smoothstep(0.0, 0.7, (_beat - PAUSE) / WINDUP)
	if not _struck:
		_struck = true
		Sound.play(&"whoosh_bag", global_position, -7)
		if offset.length() < REACH:
			# No damage: she may practise for as long as she likes.
			var result: StringName = partner.take_hit({"damage": 0.0, "push": 2.0, "from": global_position})
			if result == &"parried":
				_end_blow(-0.9)
				return -0.6
	if _beat > PAUSE + WINDUP + SNAP:
		_end_blow(0.0)
	return 0.6


func _end_blow(beat: float) -> void:
	_beat = beat
	threat = false
	_tell.rest()


# The padding sways on its spring and settles.
func _physics_process(delta: float) -> void:
	var goal := Vector2.ZERO
	if partner:
		var ahead := global_basis.inverse() * (partner.global_position - global_position)
		ahead.y = 0
		ahead = ahead.normalized() * _box(delta)
		goal = Vector2(ahead.z, -ahead.x)
	_tilt_speed += ((goal - _tilt) * 150.0 - _tilt_speed * (14.0 if threat else 5.5)) * delta
	_tilt = (_tilt + _tilt_speed * delta).limit_length(0.65)
	$Bag.rotation = Vector3(_tilt.x, 0, _tilt.y)


func _stand() -> void:
	_ring(INK, 0.055, 0.62, 0.11)
	_ring(GOLD, 0.117, 0.60, 0.022)
	_ring(Color("495675"), 0.145, 0.56, 0.04)
	_ring(INK, 0.182, 0.28, 0.05)
	_ring(INK, 0.37, 0.088, 0.36)
	var wire := CylinderMesh.new()
	wire.height = 1.0
	wire.radial_segments = 6
	wire.rings = 0
	wire.cap_top = false
	wire.cap_bottom = false
	var last := Vector3(0.094, 0.19, 0)
	# Five turns of one continuous coil.
	for i in range(1, 81):
		var angle := TAU * i / 16.0
		var point := Vector3(0.094 * cos(angle), 0.19 + i * 0.0045, 0.094 * sin(angle))
		var axis := point - last
		var rotation_basis := Basis(Quaternion(Vector3.UP, axis.normalized()))
		_piece(wire, STEEL, (last + point) / 2, Vector3(0.038, axis.length() + 0.01, 0.038), rotation_basis)
		last = point


func _padding() -> void:
	_ring(INK, 0.035, 0.28, 0.09)
	_ring(Color("2a6782"), 0.38, 0.51, 0.58)
	for edge in [0.11, 0.65]:
		_ring(INK, edge, 0.54, 0.076)
		_ring(GOLD, edge, 0.546, 0.024)
	# A padded bullseye on each side so the player can circle the dummy.
	for side in 4:
		var normal := Vector3.BACK.rotated(Vector3.UP, side * PI / 2.0)
		var facing := Basis(Quaternion(Vector3.UP, normal))
		var at := Vector3.UP * 0.38
		_piece(_cylinder, INK, at + normal * 0.226, Vector3(0.32, 0.072, 0.32), facing)
		for i in 4:
			var diameter := 0.294 - i * 0.073
			var color := CREAM if i % 2 == 0 else RED
			_piece(_cylinder, color, at + normal * (0.262 + i * 0.005),
					Vector3(diameter, 0.007, diameter), facing)


func _beetroot() -> void:
	_piece(_sphere, Color("c52158"), Vector3(0, 0.865, 0), Vector3(0.48, 0.402, 0.45))
	_piece(_sphere, Color("93cd39"), Vector3(0, 1.115, -0.02), Vector3(0.121, 0.255, 0.08))
	for side in [-1, 1]:
		var tilt := Basis(Vector3.BACK, side * 0.36)
		_piece(_sphere, Color("40b660"), Vector3(side * 0.094, 1.098, 0.01),
				Vector3(0.113, 0.257, 0.086), Basis(Vector3.BACK, -side * 0.91))
		_piece(_sphere, CREAM, Vector3(side * 0.074, 0.872, 0.206), Vector3(0.125, 0.14, 0.057))
		_piece(_sphere, INK, Vector3(side * 0.055, 0.87, 0.233), Vector3(0.052, 0.078, 0.02))
		_piece(_sphere, CREAM, Vector3(side * 0.048, 0.885, 0.242), Vector3.ONE * 0.018)
		_piece(_sphere, INK, Vector3(side * 0.076, 0.932, 0.218), Vector3(0.16, 0.046, 0.045), tilt)
		_piece(_sphere, INK, Vector3(side * 0.05, 0.793, 0.211), Vector3(0.126, 0.055, 0.05), tilt.inverse())


func _ring(color: Color, y: float, diameter: float, height: float) -> void:
	_piece(_cylinder, color, Vector3.UP * y, Vector3(diameter, height, diameter))


func _piece(mesh: PrimitiveMesh, color: Color, center: Vector3, size: Vector3, axes := Basis.IDENTITY) -> void:
	var arrays := mesh.get_mesh_arrays()
	var transform_basis := axes.scaled_local(size)
	var normals := transform_basis.inverse().transposed()
	_surface.set_color(color)
	for index in arrays[Mesh.ARRAY_INDEX]:
		_surface.set_normal((normals * arrays[Mesh.ARRAY_NORMAL][index]).normalized())
		_surface.add_vertex(center + transform_basis * arrays[Mesh.ARRAY_VERTEX][index])


func _finish_mesh(parent: Node3D, part: String) -> void:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.78
	var instance := MeshInstance3D.new()
	instance.name = part
	_surface.index()
	instance.mesh = _surface.commit()
	instance.material_override = material
	parent.add_child(instance)
