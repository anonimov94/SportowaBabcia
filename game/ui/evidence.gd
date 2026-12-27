extends Control
## The two objects Gienia can turn over at the market. They use the dialogue controls.

const State := preload("res://core/state.gd")
const PHOTO := preload("res://ui/kolo.webp")
const LINES := ["Gieni za ostatni wspólny", "garnek.", "B."]
const DEDICATION := LINES[0] + " " + LINES[1] + " " + LINES[2]
const PAPER := Color("f6e8ca")
const INK := Color("273556")
const STAMP_INK := Color("ac302c")
const GOLD := Color("ffba4a")
const ACTION := {&"photo": "Odwróć zdjęcie", &"back": "Schowaj zdjęcie", &"invoice": "Wepnij do zeszytu"}

var page := &""
var _pen := FontVariation.new()
var _time := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pen.base_font = ThemeDB.fallback_font
	_pen.variation_transform = Transform2D(Vector2.RIGHT, Vector2(0.21, 1), Vector2.ZERO)
	display(&"")


func display(which: StringName) -> void:
	page = which
	_time = 0.0
	visible = which != &""
	set_process(visible)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	if _time >= 0.45:
		set_process(false)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var zoom := minf(size.y / 720.0, size.x / 1040.0)
	var t := minf(_time / 0.24, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color("080e20d6"))
	var scale_xy := Vector2.ONE * zoom
	if page == &"back":
		scale_xy.x *= maxf(0.02, absf(cos(t * PI)))
	else:
		scale_xy *= 1.0 - 0.06 * pow(1.0 - t, 3.0)
	draw_set_transform(center - Vector2(0, 20 * zoom), -0.035, scale_xy)
	var paper := Rect2(-356, -251, 712, 502)
	draw_rect(Rect2(paper.position + Vector2(7, 9), paper.size).grow(6), Color("05071199"))
	draw_rect(paper, PAPER)
	if page == &"invoice":
		_invoice(center - Vector2(0, 20 * zoom), zoom)
	elif page == &"photo" or t < 0.5:
		draw_texture_rect(PHOTO, Rect2(-335, -232, 670, 446), false)
		draw_string(_pen, Vector2(-335, 241), "Koło Gospodyń   ·   Gienia i Zenon", HORIZONTAL_ALIGNMENT_CENTER, 670, 20, INK)
	else:
		for i in 3:
			draw_line(Vector2(-270, i * 58 - 26), Vector2(270, i * 58 - 26), Color("b9a784"), 1.5)
		draw_string(_pen, Vector2(-270, -40), LINES[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, INK)
		draw_string(_pen, Vector2(-270, 18), LINES[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, INK)
		draw_string(_pen, Vector2(188, 80), LINES[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 48, INK)
	draw_set_transform(center, 0, Vector2.ONE * zoom)
	var key := "A" if get_parent().gamepad else "E"
	draw_string(ThemeDB.fallback_font, Vector2(-350, 304), "%s    %s" % [key, ACTION[page]], HORIZONTAL_ALIGNMENT_CENTER, 700, 24, GOLD)


func _invoice(center: Vector2, zoom: float) -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(-356, -251, 712, 12), INK)
	for i in 14:
		draw_circle(Vector2(-333, -218 + 34 * i), 4, Color("b29e7b"))
	draw_string(font, Vector2(-292, -181), "ŻELAZOGRÓD    /    TARGOWISKO POD WIADUKTEM", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, INK)
	draw_string(font, Vector2(-292, -115), "FAKTURA   73", HORIZONTAL_ALIGNMENT_LEFT, -1, 46, INK)
	draw_string(font, Vector2(160, -119), "ORYGINAŁ", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
	for y in [-88, -24, 40]:
		draw_line(Vector2(-292, y), Vector2(292, y), INK, 2)
	for i in 2:
		var y := -46 + i * 64
		draw_string(font, Vector2(-292, y), ["Dostawa warzyw · 1 skrzynka", "Zwrot drugiej wpłaty"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)
		draw_string(font, Vector2(124, y), "%s%d zł" % ["" if i == 0 else "+", State.REFUND], HORIZONTAL_ALIGNMENT_RIGHT, 168, 25, INK)
	draw_string(font, Vector2(-292, 108), "ODBIORCA", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, INK)
	# The stamp lands with a slight bounce.
	var t := minf(_time / 0.45, 1.0)
	draw_set_transform(center + Vector2(62, 148) * zoom, -0.14, Vector2.ONE * zoom * (1.0 + 0.18 * pow(1.0 - t, 2.0)))
	draw_rect(Rect2(-223, -51, 446, 102), STAMP_INK, false, 5)
	draw_rect(Rect2(-214, -42, 428, 84), STAMP_INK, false, 1.5)
	draw_string(font, Vector2(-214, 9), State.STAMP, HORIZONTAL_ALIGNMENT_CENTER, 428, 27, STAMP_INK)
