extends RefCounted
## Original S01 model. Authoring dimensions are millimetres. Batch the coloured
## primitives of each rigid part into a single surface and share the material.

const LEG_SEGMENT_MM := 343.0
const RED := Color("ea2337")
const DARK := Color("ab1432")
const CREAM := Color("fff3cf")
const GOLD := Color("ffaf24")
const BLUE := Color("19223b")
const SKIN := Color("f5ac79")
const SILVER := Color("f1e9db")
const GREY := Color("a49cb3")

var _surface := SurfaceTool.new()
var _material := StandardMaterial3D.new()
var _round := SphereMesh.new()
var _block := BoxMesh.new()


func _init() -> void:
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.roughness = 0.8
	_round.radial_segments = 12
	_round.rings = 6
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)


func _piece(mesh: PrimitiveMesh, tint: Color, at: Vector3, size: Vector3, tilt: float) -> void:
	var arrays := mesh.get_mesh_arrays()
	var basis := Basis(Vector3.BACK, tilt).scaled_local(size)
	var normals := basis.inverse().transposed()
	for index in arrays[Mesh.ARRAY_INDEX]:
		_surface.set_color(tint)
		_surface.set_normal((normals * arrays[Mesh.ARRAY_NORMAL][index]).normalized())
		_surface.add_vertex((at + basis * arrays[Mesh.ARRAY_VERTEX][index]) * 0.001)


func _ball(tint: Color, at: Vector3, size: Vector3, tilt := 0.0) -> void:
	_piece(_round, tint, at, size, tilt)


func _box(tint: Color, at: Vector3, size: Vector3, tilt := 0.0) -> void:
	_piece(_block, tint, at, size, tilt)


func _joint(parent: Node3D, part: String, pivot := Vector3.ZERO) -> MeshInstance3D:
	var joint := MeshInstance3D.new()
	joint.name = part
	joint.position = pivot * 0.001
	_surface.index()
	joint.mesh = _surface.commit()
	joint.material_override = _material
	parent.add_child(joint, true)
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return joint


func hips(parent: Node3D) -> MeshInstance3D:
	_ball(RED, Vector3.ZERO, Vector3(393, 177, 298))
	return _joint(parent, "Hips")


func jacket(parent: Node3D) -> MeshInstance3D:
	_ball(RED, Vector3(0, 215, 0), Vector3(432, 549, 346))
	_ball(DARK, Vector3(0, 26, 0), Vector3(425, 123, 332))
	_ball(RED, Vector3(0, 96, 0), Vector3(457, 212, 356))
	_ball(RED, Vector3(0, 317, 0), Vector3(489, 266, 327))
	_box(CREAM, Vector3(0, 221, -159), Vector3(12, 351, 43))
	_ball(DARK, Vector3(0, 428, 0), Vector3(306, 97, 284))
	_ball(SKIN, Vector3(0, 464, 0), Vector3(162, 112, 150))
	# Embroidered 73 on the back of her tracksuit.
	_box(CREAM, Vector3(-46, 316, 160), Vector3(75, 20, 15))
	_box(CREAM, Vector3(-40, 258, 164), Vector3(23, 119, 17), -0.36)
	for y in [316, 260, 204]:
		_box(CREAM, Vector3(48, y, 161), Vector3(74, 20, 31))
	_box(CREAM, Vector3(74, 260, 159), Vector3(22, 111, 29))
	return _joint(parent, "Jacket")


func head(parent: Node3D) -> MeshInstance3D:
	_ball(SKIN, Vector3(0, -25, -21), Vector3(306, 306, 296))
	_ball(GREY, Vector3(0, 15, 20), Vector3(338, 255, 317))
	_ball(SILVER, Vector3(0, 69, 22), Vector3(358, 264, 345))
	_ball(RED, Vector3(0, 132, 135), Vector3(156, 140, 108))
	_ball(GREY, Vector3(0, 150, 179), Vector3(205, 194, 180))
	_ball(SILVER, Vector3(0, 169, 190), Vector3(238, 210, 220))
	# Kerchief with flowers, folded under the bun.
	_ball(GOLD, Vector3(0, -64, 81), Vector3(356, 162, 265))
	for side in [-1, 1]:
		_ball(RED, Vector3(side * 67, -163, 169), Vector3(82, 178, 52), side * 0.47)
		_ball(GOLD, Vector3(side * 84, -187, 170), Vector3(76, 80, 57), side * 0.47)
		_flower(Vector3(side * 97, -68, 193))
		_ball(SKIN, Vector3(side * 144, -59, -44), Vector3(61, 91, 56))
		_ball(GOLD, Vector3(side * 152, -104, -49), Vector3(41, 46, 42))
		_ball(SILVER, Vector3(side * 101, 79, -107), Vector3(179, 110, 106), -side * 0.7)
		_ball(GOLD, Vector3(side * 78, -21, -151), Vector3(161, 125, 53), side * 0.16)
		_ball(BLUE, Vector3(side * 78, -21, -159), Vector3(152, 114, 55), side * 0.16)
		_ball(GREY, Vector3(side * 78 - 15, -3, -184), Vector3(14, 35, 7), -0.6)
		_box(BLUE, Vector3(side * 154, -18, -95), Vector3(13, 21, 129))
		_ball(DARK, Vector3(side * 20, -116, -133), Vector3(48, 10, 21), side * 0.28)
	_ball(RED, Vector3(0, -97, 204), Vector3(117, 92, 81))
	_flower(Vector3(0, -95, 244))
	_box(BLUE, Vector3(0, -11, -168), Vector3(46, 18, 19))
	_ball(SKIN, Vector3(0, -68, -162), Vector3(63, 56, 68))
	return _joint(parent, "Head", Vector3(0, 611, -25))


func _flower(center: Vector3) -> void:
	for i in 5:
		var petal := Vector3.UP.rotated(Vector3.BACK, TAU * i / 5.0)
		_ball(CREAM, center + petal * 14, Vector3(21, 22, 18))
	_ball(DARK, center + Vector3.BACK * 4, Vector3(17, 17, 18))


func _tracksuit(side: int, length: float, top: float, bottom: float) -> void:
	var cloth := CylinderMesh.new()
	cloth.radial_segments = 12
	cloth.top_radius = top
	cloth.bottom_radius = bottom
	cloth.height = length
	_piece(cloth, RED, Vector3.DOWN * length * 0.5, Vector3.ONE, 0.0)
	_ball(RED, Vector3.ZERO, Vector3.ONE * top * 2.0)
	var slope := atan2(bottom - top, length) * side
	var edge := (top + bottom) * 0.5
	_box(CREAM, Vector3(side * edge * 0.94, -length * 0.5, 0), Vector3(16, length, 41), slope)


func arm(parent: Node3D, side: int) -> MeshInstance3D:
	_tracksuit(side, 233, 86, 73)
	var shoulder := _joint(parent, "Arm", Vector3(side * 222, 363, 0))
	_tracksuit(side, 192, 74, 56)
	_ball(DARK, Vector3(0, -201, 0), Vector3(124, 84, 121))
	_ball(SKIN, Vector3(0, -270, -7), Vector3(108, 143, 119))
	_ball(SKIN, Vector3(-side * 29, -254, -56), Vector3(54, 80, 64))
	_joint(shoulder, "Elbow", Vector3(0, -233, 0))
	return shoulder


func leg(parent: Node3D, side: int) -> MeshInstance3D:
	_tracksuit(side, LEG_SEGMENT_MM, 110, 82)
	var hip := _joint(parent, "Thigh", Vector3(side * 104, 0, 0))
	_tracksuit(side, 250, 84, 69)
	_ball(DARK, Vector3(0, -250, 0), Vector3(155, 110, 158))
	_ball(CREAM, Vector3(0, -304, 0), Vector3(123, 165, 133))
	var knee := _joint(hip, "Knee", Vector3.DOWN * LEG_SEGMENT_MM)
	_ball(CREAM, Vector3(0, -25, -52), Vector3(180, 128, 306))
	_ball(RED, Vector3(0, -28, 29), Vector3(182, 91, 154))
	_box(CREAM, Vector3(0, -66, -53), Vector3(163, 42, 274))
	_box(BLUE, Vector3(0, -87, -53), Vector3(164, 18, 275))
	_joint(knee, "Ankle", Vector3.DOWN * LEG_SEGMENT_MM)
	return hip
