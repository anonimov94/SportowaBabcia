extends RefCounted
## Tools for rigid figure parts made of coloured pieces. Sizes are in millimetres and
## local -Z is the front. All pieces of a part end up in one surface with one shared
## material, and figures in the same clothes share their finished meshes.

const INK := Color("0d1226")

static var _library := {}

var _points := PackedVector3Array()
var _normals := PackedVector3Array()
var _tints := PackedColorArray()
var _indices := PackedInt32Array()
var _material := StandardMaterial3D.new()
var _shelf: Array = []
var _taken := 0
var _made := false
## Below one, cross-sections of _skin get squarer.
var _bulge := 1.0
var _big := SphereMesh.new()
var _small := SphereMesh.new()
var _block := BoxMesh.new()


func _init() -> void:
	_material.vertex_color_use_as_albedo = true
	_material.vertex_color_is_srgb = true
	_material.roughness = 0.55
	_material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	_material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	# Comic outline: the same mesh, grown and turned inside out.
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.albedo_color = INK
	ink.cull_mode = BaseMaterial3D.CULL_FRONT
	ink.grow = true
	ink.grow_amount = 0.008
	_material.next_pass = ink
	_big.radial_segments = 18
	_big.rings = 9
	_small.radial_segments = 10
	_small.rings = 5


## Name the look before building. Parts of a look that exists already are not built again.
func _begin(look: String) -> void:
	_shelf = _library.get_or_add(look, [])
	_made = not _shelf.is_empty()


func _joint(parent: Node3D, part: String, pivot := Vector3.ZERO) -> MeshInstance3D:
	if not _made:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _points
		arrays[Mesh.ARRAY_NORMAL] = _normals
		arrays[Mesh.ARRAY_COLOR] = _tints
		arrays[Mesh.ARRAY_INDEX] = _indices
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_shelf.append(mesh)
		_points = PackedVector3Array()
		_normals = PackedVector3Array()
		_tints = PackedColorArray()
		_indices = PackedInt32Array()
	var joint := MeshInstance3D.new()
	joint.name = part
	joint.position = pivot * 0.001
	joint.mesh = _shelf[_taken]
	joint.material_override = _material
	# Layer two keeps characters out of the reflections, which are taken only once.
	joint.layers = 2
	_taken += 1
	parent.add_child(joint, true)
	return joint


func _stamp(mesh: PrimitiveMesh, tint: Color, at: Vector3, axes: Basis) -> void:
	if _made:
		return
	var arrays := mesh.get_mesh_arrays()
	var base := _points.size()
	_points.append_array(Transform3D(axes, at).scaled(Vector3.ONE * 0.001) * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array))
	var upright := axes.inverse().transposed()
	for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		_normals.append((upright * normal).normalized())
		_tints.append(tint)
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		_indices.append(base + index)


func _ball(tint: Color, at: Vector3, size: Vector3, tilt := 0.0) -> void:
	_blob(tint, at, size, Basis(Vector3.BACK, tilt))


func _blob(tint: Color, at: Vector3, size: Vector3, axes: Basis) -> void:
	_stamp(_big if size[size.max_axis_index()] > 95.0 else _small, tint, at, axes.scaled_local(size))


func _box(tint: Color, at: Vector3, size: Vector3, tilt := 0.0) -> void:
	_stamp(_block, tint, at, Basis(Vector3.BACK, tilt).scaled_local(size))


## Adds a grid of points, `wide` in a row, and turns its triangles towards the normals.
func _sheet(tint: Color, points: PackedVector3Array, normals: PackedVector3Array, wide: int) -> void:
	var base := _points.size()
	var tall := points.size() / wide
	var vote := 0.0
	for row in tall - 1:
		var i := row * wide + (row * 5) % (wide - 1)
		vote += (points[i + 1] - points[i]).cross(points[i + wide] - points[i]).normalized().dot(normals[i] + normals[i + wide + 1])
	for point in points:
		_points.append(point * 0.001)
		_tints.append(tint)
	_normals.append_array(normals)
	for row in tall - 1:
		for i in range(base + row * wide, base + row * wide + wide - 1):
			# Godot draws clockwise triangles.
			if vote < 0.0:
				_indices.append_array([i, i + 1, i + wide, i + 1, i + wide + 1, i + wide])
			else:
				_indices.append_array([i, i + wide, i + 1, i + 1, i + wide, i + wide + 1])


## Rows are [y, half width, half depth, x, z] of oval cross-sections. The last two may be left out.
static func _mix(rows: Array, along: float) -> PackedFloat32Array:
	var i := clampi(int(along), 0, rows.size() - 2)
	var t := along - i
	var out := PackedFloat32Array([0, 0, 0, 0, 0])
	var last := rows.size() - 1
	for k in 5:
		out[k] = cubic_interpolate(_cell(rows[i], k), _cell(rows[i + 1], k), _cell(rows[maxi(i - 1, 0)], k), _cell(rows[mini(i + 2, last)], k), t)
	return out


static func _cell(row: Array, k: int) -> float:
	return row[k] if k < row.size() else 0.0


## A point on a skin. Angle zero is the front and a quarter turn is +X.
func _on(row: PackedFloat32Array, angle: float) -> Vector3:
	var s := sin(angle)
	var c := cos(angle)
	if _bulge != 1.0:
		s = signf(s) * pow(absf(s), _bulge)
		c = signf(c) * pow(absf(c), _bulge)
	return Vector3(row[3] + s * row[1], row[0], row[4] - c * row[2])


## Stretch a surface over cross-sections, or over a part of them. `from` and `to` are the
## angles at the first and at the last row. `lift` moves the surface out along its normals.
func _skin(tint: Color, rows: Array, from := Vector2.ZERO, to := Vector2(TAU, TAU), lift := 0.0,
		axes := Transform3D.IDENTITY, inside := false) -> void:
	if _made:
		return
	var tall := (rows.size() - 1) * 3 + 1
	var span := maxf(to.x - from.x, to.y - from.y)
	var wide := maxi(3, ceili(span / TAU * 22.0)) + 1
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var upright := axes.basis.inverse().transposed()
	for j in tall:
		var along := (rows.size() - 1) * float(j) / (tall - 1)
		var row := _mix(rows, along)
		var below := _mix(rows, maxf(0.0, along - 0.08))
		var above := _mix(rows, minf(rows.size() - 1, along + 0.08))
		var share := float(j) / (tall - 1)
		var left := lerpf(from.x, from.y, share)
		var right := lerpf(to.x, to.y, share)
		var middle := Vector3(row[3], row[0], row[4])
		for i in wide:
			var angle := lerpf(left, right, float(i) / (wide - 1))
			var point := _on(row, angle)
			var normal := (_on(row, angle + 0.02) - _on(row, angle - 0.02)).cross(_on(above, angle) - _on(below, angle))
			if normal.length_squared() < 1e-6:
				normal = point - middle + Vector3(0, 1e-3, 0)
			normal = normal.normalized()
			# Near the tip of a dome "outside" is along the axis, not across it.
			var out := point - middle
			if normal.dot(out) < 0.0 or (out.length() < 1.0 and normal.y * (above[0] - below[0]) * (share - 0.5) < 0.0):
				normal = -normal
			points.append(axes * (point + normal * lift))
			normals.append((upright * normal).normalized() * (-1.0 if inside else 1.0))
	_sheet(tint, points, normals, wide)


## The point on a skin at this angle and height, for things that lie on it.
func _spot(rows: Array, angle: float, y: float, lift := 0.0) -> Vector3:
	var low := 0.0
	var high := 1.0
	for i in rows.size() - 1:
		if (rows[i][0] - y) * (rows[i + 1][0] - y) <= 0.0:
			low = i
			high = i + 1.0
			break
	var rising: bool = _mix(rows, high)[0] > _mix(rows, low)[0]
	for i in 8:
		var middle := (low + high) / 2.0
		if (_mix(rows, middle)[0] < y) == rising:
			low = middle
		else:
			high = middle
	var row := _mix(rows, (low + high) / 2.0)
	var point := _on(row, angle)
	return point + (point - Vector3(row[3], row[0], row[4])).normalized() * lift


## A line drawn on a skin through (angle, y) points.
func _stroke(tint: Color, rows: Array, marks: Array, thick: Variant, lift := 0.0, flat := 0.5) -> void:
	if _made:
		return
	var path := marks.map(func(mark): return _spot(rows, mark.x, mark.y, lift))
	var middle := Vector3.ZERO
	for mark in marks:
		middle.y += mark.y / marks.size()
	_tube(tint, path, thick, middle, flat, 6)


## A smooth bent rod with round ends. `thick` is one radius or one for each point.
## With `flat` below one it is a ribbon that faces away from `about`.
func _tube(tint: Color, path: Array, thick: Variant, about := Vector3(0, 0, 9000), flat := 1.0, sides := 8, fine := 4) -> void:
	if _made:
		return
	var radii: Array = thick if thick is Array else path.map(func(_p): return thick)
	var line: Array[Vector3] = []
	var sizes: Array[float] = []
	for i in path.size() - 1:
		for step in fine:
			var t := float(step) / fine
			var a: Vector3 = path[maxi(i - 1, 0)]
			var d: Vector3 = path[mini(i + 2, path.size() - 1)]
			line.append((path[i] as Vector3).cubic_interpolate(path[i + 1], a, d, t))
			sizes.append(lerpf(radii[i], radii[i + 1], smoothstep(0.0, 1.0, t)))
	line.append(path[-1])
	sizes.append(radii[-1])
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var last := line.size() - 1
	for i in range(-2, last + 3):
		var k := clampi(i, 0, last)
		var way := (line[mini(k + 1, last)] - line[maxi(k - 1, 0)]).normalized()
		# Two more rings close each end like a dome.
		var beyond := i - k
		var push: float = [0.0, 0.6, 0.85][absi(beyond)] * signf(beyond) * sizes[k] * minf(1.0, flat * 1.6)
		var shrink: float = [1.0, 0.7, 0.02][absi(beyond)]
		var out := line[k] - about
		out = (out - way * out.dot(way)).normalized()
		var side := way.cross(out)
		for s in sides + 1:
			var angle := TAU * s / sides
			var across := side * cos(angle) + out * sin(angle) * flat
			points.append(line[k] + way * push + across * sizes[k] * shrink)
			var normal := side * cos(angle) * flat + out * sin(angle)
			normals.append((normal.normalized() * shrink + way * signf(beyond) * absf(beyond) * 0.6).normalized())
	_sheet(tint, points, normals, sides + 1)


## A thin flat shape bent around the face. `bend` gives the depth at (x, y).
func _plate(tint: Color, outline: PackedVector2Array, bend: Callable, thick: float) -> void:
	if _made:
		return
	var faces := Geometry2D.triangulate_polygon(outline)
	var clockwise := Geometry2D.is_polygon_clockwise(outline)
	for layer in 2:
		var base := _points.size()
		for point in outline:
			_points.append(Vector3(point.x, point.y, bend.call(point) + thick * layer) * 0.001)
			_normals.append(Vector3.FORWARD if layer == 0 else Vector3.BACK)
			_tints.append(tint)
		for i in range(0, faces.size(), 3):
			var a := outline[faces[i]]
			var turn := (outline[faces[i + 1]] - a).cross(outline[faces[i + 2]] - a)
			var flip := (turn > 0.0) == (layer == 0)
			_indices.append_array([base + faces[i], base + faces[i + (1 if flip else 2)], base + faces[i + (2 if flip else 1)]])
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		var way := (b - a).normalized()
		var out := Vector3(-way.y, way.x, 0) * (1.0 if clockwise else -1.0)
		var points := PackedVector3Array()
		for corner in [a, b]:
			var z: float = bend.call(corner)
			points.append_array([Vector3(corner.x, corner.y, z), Vector3(corner.x, corner.y, z + thick)])
		_sheet(tint, points, PackedVector3Array([out, out, out, out]), 2)
