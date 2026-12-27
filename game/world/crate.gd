extends Node3D
## A solid crate from Mr Czesław. While Gienia holds the calm step and stands still, it
## covers her, and a torch finds only a crate. A crate that walks fools nobody, and whoever
## bumps into it looks inside.

const Sound := preload("res://core/sound.gd")
const SETTLE := 0.15
const BUMP := 0.95
const WOOD := Color("c98a4e")

var hiding := false

var _player: CharacterBody3D
var _squad: Node
var _still := 0.0
var _box := Node3D.new()


func _init(player: CharacterBody3D, squad: Node) -> void:
	_player = player
	_squad = squad


func _ready() -> void:
	add_child(_box)
	# Slats on four sides and the bottom of the crate over her head.
	for side in 4:
		var turn := Basis(Vector3.UP, side * PI / 2.0)
		for i in 4:
			_block(turn * Vector3(0, 0.3 + i * 0.2, 0.42), Vector3(0.94, 0.15, 0.05), WOOD.darkened(0.07 * ((i + side) % 3)), side * PI / 2.0)
		_block(turn * Vector3(0.42, 0.58, 0.42), Vector3(0.1, 0.84, 0.1), WOOD.darkened(0.3))
	_block(Vector3(0, 1.0, 0), Vector3(0.94, 0.06, 0.94), WOOD.darkened(0.12))
	_block(Vector3(0, 0.6, 0), Vector3(0.78, 0.76, 0.78), Color("241a18"))
	# Two trainers and two lenses give her away. Only to the player.
	for side in [-1, 1]:
		_block(Vector3(side * 0.16, 0.07, -0.1), Vector3(0.17, 0.12, 0.34), Color("f4f0e6"))
		_block(Vector3(side * 0.16, 0.03, -0.1), Vector3(0.18, 0.05, 0.36), Color("347085"))
		_block(Vector3(side * 0.12, 0.6, -0.455), Vector3(0.18, 0.05, 0.02), Color("fff5d9"))
		_block(Vector3(side * 0.12, 0.6, -0.468), Vector3(0.06, 0.045, 0.02), Color("15121f"))
	visible = false


func _block(at: Vector3, size: Vector3, tint: Color, turn := 0.0) -> void:
	var block := MeshInstance3D.new()
	block.mesh = BoxMesh.new()
	block.mesh.size = size
	var paint := StandardMaterial3D.new()
	paint.albedo_color = tint
	paint.roughness = 0.85
	block.material_override = paint
	block.position = at
	block.rotation.y = turn
	block.layers = 2
	_box.add_child(block)


func _physics_process(delta: float) -> void:
	var speed := Vector2(_player.velocity.x, _player.velocity.z).length()
	var calm: bool = _player.control and Input.is_action_pressed("walk") and speed < 0.3 \
			and _player.combat.state == _player.combat.State.FREE and not _squad.alerted
	_still = _still + delta if calm else 0.0
	var was := hiding
	hiding = _still > SETTLE
	if hiding != was:
		Sound.play(&"block", _player.global_position, -16)
		_player.hidden = hiding
	visible = hiding
	if hiding:
		global_position = _player.global_position
		rotation.y = _player.gienia.rotation.y
		# It drops over her with a small bounce.
		var t := minf(1.0, (_still - SETTLE) / 0.16)
		_box.position.y = 0.5 * (1.0 - t) * (1.0 - t)


## Does the crate fool somebody who stands there?
func hides(from: Vector3) -> bool:
	return hiding and (from - _player.global_position).length() > BUMP
