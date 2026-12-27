extends "res://world/builder.gd"
## Both padlocks drop away before the slats roll up.

var locks: Array[Node3D] = []


func _ready() -> void:
	for i in 10:
		_box(Vector3(0, -0.059 - i * 0.118, 0), Vector3(2.38, 0.116, 0.075), STEEL)
		_box(Vector3(0, -0.11 - i * 0.118, 0.04), Vector3(2.38, 0.012, 0.02), NAVY)
	_flush()
	for x in [-0.46, 0.46]:
		var lock := preload("res://world/builder.gd").new()
		add_child(lock)
		lock.position = Vector3(x, -0.66, 0.08)
		for side in [-1, 1]:
			lock._box(Vector3(side * 0.095, 0.16, 0), Vector3(0.041, 0.16, 0.056), CREAM)
		lock._box(Vector3(0, 0.24, 0), Vector3(0.23, 0.044, 0.055), CREAM)
		lock._lit(Vector3.ZERO, Vector3(0.34, 0.26, 0.09), ORANGE)
		lock._ball(Vector3(0, 0.03, 0.05), Vector3(0.088, 0.088, 0.04), NAVY)
		lock._box(Vector3(0, -0.027, 0.055), Vector3(0.037, 0.1, 0.02), NAVY)
		lock._flush()
		locks.append(lock)


func lift() -> void:
	var motion := create_tween().set_trans(Tween.TRANS_QUAD)
	for lock in locks:
		motion.tween_property(lock, "position:y", -1.36, 0.18).set_ease(Tween.EASE_IN)
		motion.tween_callback(lock.hide)
	motion.tween_property(self, "scale:y", 0.045, 0.42).set_ease(Tween.EASE_OUT)
