extends Node3D
## Reads out a blow before it lands. An amber mark means it is building up. The
## flash on the fist and a glassy ting mean: guard now. A red mark can't be guarded.

const Sound := preload("res://core/sound.gd")
## From the flash to the contact. Human reflexes have to fit, see counter_test.
const LEAD := 0.4
const AMBER := Color("ffba4a")
const RED := Color("ff3b46")
const FLASH := Color("9ff6ff")
const FLASH_TIME := 0.34

## True from the flash until the blow is over.
var cue := false
var tint := AMBER

var _mark := Label3D.new()
var _glint := MeshInstance3D.new()
var _age := 0.0


func _init(height := 2.2) -> void:
	_mark.text = "!"
	_mark.font_size = 150
	_mark.pixel_size = 0.0036
	_mark.outline_size = 34
	_mark.outline_modulate = Color("11162e")
	_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mark.no_depth_test = true
	_mark.position.y = height
	add_child(_mark)
	_glint.mesh = _star()
	_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_glint)
	rest()


## Call every step of a blow. `eta` is the time left to the contact, INF for a charge.
func track(eta: float, fist: Vector3, delta: float) -> void:
	_age += delta
	if not cue and eta <= LEAD:
		cue = true
		_age = 0.0
		Sound.play(&"cue", fist, 2, 0.0)
	_mark.visible = true
	_mark.modulate = FLASH if cue else tint
	# The mark breathes while the blow builds up and jumps at the flash.
	_mark.scale = Vector3.ONE * (1.15 + 0.75 * maxf(0.0, 1.0 - _age / 0.2) if cue else 0.95 + 0.12 * sin(_age * 16.0))
	_glint.visible = cue and _age < FLASH_TIME
	if _glint.visible:
		var t := _age / FLASH_TIME
		_glint.global_position = fist
		_glint.scale = Vector3.ONE * (0.35 + 0.9 * sin(PI * pow(t, 0.6)))


func rest() -> void:
	cue = false
	_age = 0.0
	_mark.visible = false
	_glint.visible = false


## A four-pointed star with a soft square core, bright in the middle.
static func _star() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part in [[0.5, 0.045, 0.0], [0.26, 0.05, PI / 4]]:
		for i in 4:
			var out: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, i * PI / 2 + part[2])
			var side: Vector3 = out.cross(Vector3.BACK) * part[1]
			for corner in [[side, 1.0], [out * part[0], 0.0], [-side, 1.0], [side, 1.0], [-side, 1.0], [-out * part[1], 1.0]]:
				surface.set_color(Color.WHITE.lerp(FLASH, 1.0 - corner[1]))
				surface.add_vertex(corner[0])
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.billboard_keep_scale = true
	material.no_depth_test = true
	material.render_priority = 2
	surface.set_material(material)
	return surface.commit()
