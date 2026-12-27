extends Node3D
## One hurdle in one lane. Whoever doesn't jump knocks it over.

const LIME := Color("f4ead2")
const RED := Color("c8402a")

static var _paint := {}

var along := 0.0
var lane := 0
var down := false


static func create(parent: Node3D, at: Vector3, heading: float) -> Node3D:
	var hurdle := new()
	hurdle.position = at
	hurdle.rotation.y = heading
	parent.add_child(hurdle)
	return hurdle


func _ready() -> void:
	for part in [[Vector3(-0.52, 0.31, 0), Vector3(0.05, 0.62, 0.05), LIME], [Vector3(0.52, 0.31, 0), Vector3(0.05, 0.62, 0.05), LIME],
			[Vector3(-0.52, 0.03, 0.14), Vector3(0.05, 0.05, 0.4), LIME], [Vector3(0.52, 0.03, 0.14), Vector3(0.05, 0.05, 0.4), LIME],
			[Vector3(0, 0.62, 0), Vector3(1.12, 0.13, 0.04), LIME], [Vector3(-0.28, 0.62, 0), Vector3(0.2, 0.135, 0.045), RED],
			[Vector3(0.28, 0.62, 0), Vector3(0.2, 0.135, 0.045), RED]]:
		var bar := MeshInstance3D.new()
		bar.mesh = BoxMesh.new()
		bar.mesh.size = part[1]
		bar.position = part[0]
		if not _paint.has(part[2]):
			_paint[part[2]] = StandardMaterial3D.new()
			_paint[part[2]].albedo_color = part[2]
		bar.material_override = _paint[part[2]]
		add_child(bar)


func topple() -> void:
	if down:
		return
	down = true
	create_tween().tween_property(self, "rotation:x", -PI / 2 + 0.06, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
