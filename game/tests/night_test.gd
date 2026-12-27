extends SceneTree
## Lights of every place: at most eight lamps on one mesh (the renderer drops the rest),
## signs that face the player, calm neon and reflections without characters. And after
## leaving a place nothing of it may stay in memory.

const Gienia := preload("res://player/visual/gienia.gd")
const Neon := preload("res://world/neon.gd")
const PLACES := ["shop", "basement", "parking", "basement+", "parking+", "market", "bazaar", "stadium", "allotment", "queue", "courtyard"]

var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


func _run() -> void:
	for place_name: String in PLACES:
		var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
		var place: Node3D = load("res://world/%s.gd" % place_name.trim_suffix("+")).new()
		# With a plus: as on the second evening.
		if place_name.ends_with("+"):
			place.trial = true
		root.add_child(place)
		await process_frame
		_check_lamps(place, place_name)
		if place_name == "parking":
			await _check_neon(place)
			_check_mirrors(place)
		place.free()
		await process_frame
		await process_frame
		var left := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)) - orphans
		_check(left <= 0, "%s: %d porzuconych węzłów po wyjściu" % [place_name, left])
	if failed:
		quit(1)
		return
	print("OK: światła, neony i odbicia")
	quit()


func _check_lamps(place: Node3D, place_name: String) -> void:
	var lamps := place.find_children("*", "OmniLight3D", true, false)
	_check(lamps.size() <= 32, "%s: %d lamp naraz" % [place_name, lamps.size()])
	for mesh: GeometryInstance3D in place.find_children("*", "GeometryInstance3D", true, false):
		if mesh is Label3D or _unlit(mesh):
			continue
		var box := mesh.global_transform * (mesh.custom_aabb if mesh.custom_aabb.has_volume() else mesh.get_aabb())
		_check(box.size.length() > 0.01, "%s: siatka bez wymiarów" % place_name)
		var near := lamps.filter(func(lamp): return _distance(box, lamp.global_position) < lamp.omni_range)
		_check(near.size() <= 8, "%s: %d lamp na siatce %s" % [place_name, near.size(), box])


func _unlit(mesh: GeometryInstance3D) -> bool:
	var paint := mesh.material_override
	return paint is ShaderMaterial or (paint and paint.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED)


func _distance(box: AABB, point: Vector3) -> float:
	return point.distance_to(point.clamp(box.position, box.end))


## A minute of every sign. A worn one dips, but never more than three times in a second.
func _check_neon(place: Node3D) -> void:
	var signs := place.get_children().filter(func(node): return node.get_script() == Neon)
	_check(signs.size() >= 4, "Neony na parkingu: %d" % signs.size())
	for neon in signs:
		var dips: Array[float] = []
		var bright: float = neon._lamp.light_energy
		var before := bright
		for i in 3600:
			neon._process(1.0 / 60.0)
			var now: float = neon._lamp.light_energy
			if now < before:
				dips.append(i / 60.0)
			before = now
		for i in dips.size() - 3:
			_check(dips[i + 3] - dips[i] > 1.0, "Neon miga za szybko: %.1f s" % dips[i])
		_check(dips.size() > 3 if neon._worn else dips.is_empty(), "Przygasanie neonu: %d" % dips.size())


func _check_mirrors(place: Node3D) -> void:
	var mirrors := place.find_children("*", "ReflectionProbe", true, false)
	_check(mirrors.size() == 2, "Odbicia: %d" % mirrors.size())
	var figure := Gienia.new()
	place.add_child(figure)
	for mesh: MeshInstance3D in figure.find_children("*", "MeshInstance3D", true, false):
		for mirror: ReflectionProbe in mirrors:
			_check(mesh.layers & mirror.cull_mask == 0, "Postać zostaje w odbiciu: %s" % mesh.name)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
