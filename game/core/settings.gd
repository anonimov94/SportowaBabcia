extends RefCounted
## Player preferences, kept apart from the mission save.

const DEFAULTS := {&"music": 0.35, &"effects": 0.9, &"sensitivity": 1.0, &"difficulty": 1, &"quality": 2, &"fullscreen": false}
const LIMITS := {&"music": [0.0, 1.0], &"effects": [0.0, 1.0], &"sensitivity": [0.2, 3.0], &"difficulty": [0, 2], &"quality": [0, 2]}
const DIFFICULTY := [
	{"name": "Spokojna emerytura", "damage": 0.55, "health": 0.85, "attackers": 1, "parry": 0.28},
	{"name": "Osiedlowa", "damage": 1.0, "health": 1.0, "attackers": 2, "parry": 0.2},
	{"name": "Koło Gospodyń Specjalnych", "damage": 1.35, "health": 1.15, "attackers": 3, "parry": 0.15},
]
const QUALITY := ["Niska", "Średnia", "Wysoka"]

static var path := "user://ustawienia.cfg"
static var values := {}


static func load_file() -> void:
	values = DEFAULTS.duplicate()
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	for key in DEFAULTS:
		var stored: Variant = file.get_value("gra", key, DEFAULTS[key])
		if typeof(stored) == typeof(DEFAULTS[key]):
			values[key] = _limit(key, stored)


static func get_value(key: StringName) -> Variant:
	return values.get(key, DEFAULTS[key])


static func set_value(key: StringName, value: Variant) -> void:
	values[key] = _limit(key, value)
	var file := ConfigFile.new()
	for name in values:
		file.set_value("gra", name, values[name])
	file.save(path)


static func rules() -> Dictionary:
	return DIFFICULTY[get_value(&"difficulty")]


static func apply(window: Window) -> void:
	for bus in [[&"Muzyka", &"music"], [&"Efekty", &"effects"]]:
		var index := AudioServer.get_bus_index(bus[0])
		if index >= 0:
			var volume: float = get_value(bus[1])
			AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
			AudioServer.set_bus_mute(index, volume <= 0.001)
	var quality: int = get_value(&"quality")
	window.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][quality]
	window.scaling_3d_scale = [0.7, 1.0, 1.0][quality]
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][quality], true)
	if DisplayServer.get_name() != "headless" and not OS.has_feature("web"):
		var full: bool = get_value(&"fullscreen")
		if full != (window.mode == Window.MODE_FULLSCREEN):
			window.mode = Window.MODE_FULLSCREEN if full else Window.MODE_WINDOWED


static func _limit(key: StringName, value: Variant) -> Variant:
	return clamp(value, LIMITS[key][0], LIMITS[key][1]) if LIMITS.has(key) else value
