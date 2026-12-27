extends SceneTree
## S09: the figures stand on the ground, hold their weapons and match the logo's parts list.

const Gienia := preload("res://player/visual/gienia.gd")
const Thug := preload("res://enemies/thug.gd")
const Weapons := preload("res://combat/weapons.gd")
const PARTS := ["Hips", "Hips/Jacket", "Hips/Jacket/Head", "Hips/Jacket/Arm", "Hips/Jacket/Arm/Elbow",
	"Hips/Thigh", "Hips/Thigh/Knee", "Hips/Thigh/Knee/Ankle"]

var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


func _run() -> void:
	var started := Time.get_ticks_msec()
	var gienia := _figure(Gienia.new())
	var first := Time.get_ticks_msec() - started
	_check_parts(gienia, "Gienia")
	_check_steps(gienia)
	_check_grip(gienia)
	_check_scarf(gienia)
	_check_stance(gienia)

	# The second figure with the same clothes shares the meshes instead of building them again.
	started = Time.get_ticks_msec()
	var twin := _figure(Gienia.new())
	var second := Time.get_ticks_msec() - started
	_check(_mesh(twin, "Hips/Jacket") == _mesh(gienia, "Hips/Jacket"), "Wspólna siatka")
	var before := _mesh(gienia, "Hips/Jacket")
	gienia.wear(&"apron")
	_check(_mesh(gienia, "Hips/Jacket") != before, "Fartuch to inny strój")
	_check_parts(gienia, "Gienia w fartuchu")
	gienia.wear(&"tracksuit")
	_check(_mesh(gienia, "Hips/Jacket") == before, "Powrót do dresu")
	for kind in [&"napastnik", &"ochroniarz", &"biegacz", &"janusz", &"szewc", &"czeslaw", &"danka", &"baska", &"krol", &"trener", &"skarbnik", &"cwaniak", &"spryciarz", &"kierownik", &"sebix"]:
		var thug := Thug.new()
		thug.kind = kind
		_check_parts(_figure(thug), kind)
	var halina := Gienia.new()
	halina.outfit = &"halina"
	_check_parts(_figure(halina), "Halina")
	_check(_mesh(halina, "Hips/Jacket/Head") != _mesh(gienia, "Hips/Jacket/Head"), "Halina ma własną głowę")
	if not failed:
		print("OK: części, kontakt stóp, chwyt broni i stroje. Budowa %d ms, kolejna %d ms" % [first, second])
	quit(1 if failed else 0)


func _figure(figure: Node3D) -> Node3D:
	root.add_child(figure)
	return figure


func _node(figure: Node3D, path: String) -> MeshInstance3D:
	return figure._body.get_node_or_null(path)


func _mesh(figure: Node3D, path: String) -> Mesh:
	return _node(figure, path).mesh


func _check_parts(figure: Node3D, who: String) -> void:
	var triangles := 0
	for part in figure.find_children("*", "MeshInstance3D", true, false):
		var arrays: Array = part.mesh.surface_get_arrays(0)
		# Weapons that stay on the walker cost nothing to draw.
		if part.is_visible_in_tree() or not part.get_parent() is MeshInstance3D and part.visible:
			triangles += arrays[Mesh.ARRAY_INDEX].size() / 3
		for i in range(0, arrays[Mesh.ARRAY_VERTEX].size(), 7):
			var point: Vector3 = arrays[Mesh.ARRAY_VERTEX][i]
			var normal: Vector3 = arrays[Mesh.ARRAY_NORMAL][i]
			if not point.is_finite() or point.length() > 1.2 or absf(normal.length() - 1.0) > 0.02:
				_check(false, "%s, %s: zła siatka w punkcie %s, normalna %s" % [who, part.name, point, normal])
				return
	for part in PARTS:
		_check(_node(figure, part) != null, "%s: brak części %s" % [who, part])
	# Gienia with the two heaviest things from the walker stays below this.
	_check(triangles > 3000 and triangles < 66000, "%s: %d trójkątów" % [who, triangles])


## Lowest point of a shoe above the ground, in millimetres.
func _sole(figure: Node3D, leg: int) -> float:
	var shoe: MeshInstance3D = figure._legs[leg].get_node("Knee/Ankle")
	var lowest := INF
	for point in shoe.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		lowest = minf(lowest, (shoe.global_transform * point).y)
	return lowest * 1000.0


func _check_steps(figure: Node3D) -> void:
	for speed in [0.0, 1.7, 3.6, 6.0]:
		for i in 30:
			figure.update_motion(speed, 0.03)
		for i in 24:
			figure.update_motion(speed, 0.02)
			var soles := [_sole(figure, 0), _sole(figure, 1)]
			_check(minf(soles[0], soles[1]) > -14.0, "Stopa pod ziemią przy %.1f m/s: %.0f mm" % [speed, minf(soles[0], soles[1])])
			if speed < 2.0:
				_check(minf(soles[0], soles[1]) < 12.0, "Gienia wisi w powietrzu przy %.1f m/s: %.0f mm" % [speed, minf(soles[0], soles[1])])


func _check_grip(figure: Node3D) -> void:
	for weapon in [&"bag", &"cane"]:
		figure.hold(weapon)
		for speed in [0.0, 3.6]:
			for i in 20:
				figure.update_motion(speed, 0.03)
			var palm: Vector3 = figure.fist()
			var segment: PackedVector3Array = figure.weapon_segment()
			var near := Geometry3D.get_closest_point_to_segment(palm, segment[0], segment[1])
			_check(near.distance_to(palm) < 0.13, "%s w dłoni: %.2f m" % [weapon, near.distance_to(palm)])
			var elbow: MeshInstance3D = figure._arms[1].get_node("Elbow")
			var skin := INF
			for point in elbow.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				skin = minf(skin, (elbow.global_transform * point).distance_to(palm))
			_check(skin < 0.075, "Dłoń obejmuje uchwyt: %.3f m" % skin)


## In a guard and in a blow both feet stay on the ground, and a blow is a real lunge.
func _check_stance(figure: Node3D) -> void:
	figure.guard(true)
	for i in 20:
		figure.update_motion(0.0, 0.03)
	_check_feet(figure, "garda")
	figure.guard(false)
	for i in 20:
		figure.update_motion(0.0, 0.03)
	for weapon in Weapons.DATA:
		figure.hold(weapon)
		for blow: Dictionary in Weapons.DATA[weapon].light + [Weapons.DATA[weapon].heavy]:
			var widest := 0.0
			for phase in 3:
				var length: float = [blow.windup, blow.active, blow.recover][phase]
				for i in ceili(length * 60.0):
					figure.strike(blow, phase, minf(1.0, i / (length * 60.0)))
					figure.update_motion(0.0, 1.0 / 60.0)
					_check_feet(figure, "%s, faza %d" % [weapon, phase])
					var feet: Array = figure._legs.map(func(leg): return leg.get_node("Knee/Ankle").global_position)
					widest = maxf(widest, feet[0].distance_to(feet[1]))
			figure.relax()
			_check(widest > 0.42, "%s: wykrok %.2f m" % [weapon, widest])
			for i in 30:
				figure.update_motion(0.0, 0.03)


func _check_feet(figure: Node3D, when: String) -> void:
	for leg in 2:
		var sole := _sole(figure, leg)
		_check(sole > -16.0 and sole < 45.0, "Stopa %d, %s: %.0f mm" % [leg, when, sole])


## The loose ends hang when she stands, fly behind her in a sprint and lag in a turn.
func _check_scarf(figure: Node3D) -> void:
	for i in 60:
		figure.update_motion(0.0, 0.03)
	var hanging := _tail(figure)
	for i in 60:
		figure.update_motion(6.0, 0.03)
	var flying := _tail(figure)
	_check(flying.y > hanging.y + 0.03 and flying.z > hanging.z + 0.01, "Chusta powiewa w biegu: %s, w miejscu: %s" % [flying, hanging])
	for i in 60:
		figure.update_motion(0.0, 0.03)
	for i in 8:
		figure.rotation.y += 0.2
		figure.update_motion(0.0, 0.03)
	var turned: float = figure._scarf.rotation.y
	_check(absf(turned) > 0.1, "Chusta zostaje w tyle przy obrocie: %.2f" % turned)
	for i in 90:
		figure.update_motion(0.0, 0.03)
	_check(absf(figure._scarf.rotation.y) < 0.12, "Chusta się uspokaja: %.2f" % figure._scarf.rotation.y)
	figure.rotation.y = 0.0


## The end of the lower tail, seen from the knot, in the figure's own space.
func _tail(figure: Node3D) -> Vector3:
	var scarf: Node3D = figure._scarf
	var lowest := Vector3.UP
	for point in scarf.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if point.y < lowest.y:
			lowest = point
	return figure.global_basis.inverse() * (scarf.global_basis * lowest)


func _check(condition: bool, message: String) -> void:
	if not condition and not failed:
		failed = true
		push_error(message)
