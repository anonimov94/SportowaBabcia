extends Control

const INK := Color("11162eef")
const GOLD := Color("ffba4a")
const PAPER := Color("fff5d9")
const KEYS := ["WASD", "ruch", "Mysz / strzałki", "kamera", "Shift", "sprint", "C", "chód", "R", "od nowa", "Esc", "pauza"]
const BUTTONS := ["LS", "ruch", "RS", "kamera", "RT", "sprint", "LB", "chód", "Y", "od nowa", "Start", "pauza"]

const FIGHT_KEYS := ["LPM", "cios", "F", "ciężki", "PPM", "blok", "Spacja", "unik", "Q", "broń", "Esc", "pauza"]
const FIGHT_BUTTONS := ["X", "cios", "RB", "ciężki", "LT", "blok", "B", "unik", "D-pad", "broń", "Start", "pauza"]

var gamepad := false
var last_hit := 0.0
var training := false
var range_m := 0.0
var objective: String
var lap: int
var total: int
var seconds := 0.0
var _bold := FontVariation.new()


func _ready() -> void:
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.65


func _process(_delta: float) -> void:
	queue_redraw()


func _plate(at: Vector2, width: float, height: float, tint: Color) -> void:
	var skew := height * 0.2
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(skew, 0), at + Vector2(width + skew, 0),
		at + Vector2(width, height), at + Vector2(0, height),
	]), tint)


func _draw() -> void:
	_plate(Vector2(24, 24), 323, 79, INK)
	_plate(Vector2(24, 24), 6, 79, Color("f03946"))
	_plate(Vector2(34, 24), 3, 79, GOLD)
	if training:
		draw_string(_bold, Vector2(61, 53), "TRENING", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
		draw_string(_bold, Vector2(56, 84), "%.2f m  •  cios %d" % [range_m, roundi(last_hit)], HORIZONTAL_ALIGNMENT_LEFT, -1, 23, PAPER)
	else:
		_course_status()

	if get_tree().paused:
		draw_rect(Rect2(Vector2.ZERO, size), Color("10152cdc"))
		_center("PAUZA", -5, 48, GOLD)
		_center("Naciśnij Start, aby wrócić" if gamepad else "Kliknij lub naciśnij Esc, aby wrócić", 38, 21, PAPER)
		_center("Back: menu główne" if gamepad else "M: menu główne", 72, 21, PAPER)
	elif OS.has_feature("web") and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not gamepad:
		_plate(Vector2(size.x / 2 - 189, size.y - 128), 370, 39, INK)
		_center("Kliknij w grę, aby obracać kamerę", size.y / 2 - 102, 19, GOLD)
	_controls()


func _course_status() -> void:
	draw_string(_bold, Vector2(61, 53), "ROZGRZEWKA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GOLD)
	draw_string(_bold, Vector2(274, 53), "%d / %d" % [lap, total], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
	draw_string(_bold, Vector2(56, 84), objective, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, PAPER)

	var clock := "%02d:%02d.%02d" % [int(seconds / 60), int(seconds) % 60, int(seconds * 100) % 100]
	_plate(Vector2(size.x - 198, 24), 164, 52, INK)
	var dial := Vector2(size.x - 164, 51)
	draw_arc(dial, 10, 0, TAU, 28, GOLD, 2.5, true)
	draw_line(dial, dial + Vector2(4, -5), GOLD, 2.5, true)
	draw_line(dial + Vector2(-4, -14), dial + Vector2(4, -14), GOLD, 3)
	draw_string(_bold, Vector2(size.x - 141, 59), clock, HORIZONTAL_ALIGNMENT_LEFT, -1, 23, PAPER)


func _center(message: String, offset: float, pixels: int, color: Color) -> void:
	draw_string(_bold, Vector2(0, size.y / 2 + offset), message, HORIZONTAL_ALIGNMENT_CENTER, size.x, pixels, color)


func _controls() -> void:
	var items := BUTTONS if gamepad else KEYS
	if training:
		items = FIGHT_BUTTONS if gamepad else FIGHT_KEYS
	items = items + ["Back" if gamepad else "T", "wróć na tor" if training else "trening"]
	var font := ThemeDB.fallback_font
	var widths: Array[float] = []
	var width := 0.0
	for i in items.size():
		var face: Font = _bold if i % 2 == 0 else font
		var amount := face.get_string_size(items[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		widths.append(amount)
		width += amount + (12 if i % 2 == 0 else 28)
	_plate(Vector2((size.x - width) / 2 - 16, size.y - 70), width + 22, 46, INK)
	var pen := Vector2((size.x - width) / 2 + 14, size.y - 41)
	for i in items.size():
		var key := i % 2 == 0
		draw_string(_bold if key else font, pen, items[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD if key else PAPER)
		pen.x += widths[i] + (12 if key else 28)
