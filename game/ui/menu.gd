extends Control
## Title screen, pause, settings and the end cards. Works with mouse, keys and pad.

signal chosen(what: StringName)
signal changed

const Settings := preload("res://core/settings.gd")
const State := preload("res://core/state.gd")
const Sound := preload("res://core/sound.gd")
const LOGO := preload("res://ui/logo.webp")
const INK := Color("11162e")
const GOLD := Color("ffba4a")
const PAPER := Color("fff5d9")
const RED := Color("e7253b")

const DEFEAT := "GIENIA MUSI ODSAPNĄĆ"

const CONTROLS := [
	["WASD / lewa gałka", "ruch"], ["Mysz / prawa gałka", "kamera"], ["Shift / RT", "sprint"], ["C / LB", "cichy chód"],
	["LPM / X", "lekki cios, do trzech w serii"], ["F / RB", "ciężki cios, przełamuje gardę"],
	["PPM / LT", "blok, a gdy błyśnie pięść, kontra"], ["Spacja / B", "unik"], ["Q / krzyżak w prawo", "zamień broń w rękach"], ["G / krzyżak w górę", "zawołaj chodzik"],
	["Tab / R3", "pilnuj celu"], ["E / A", "użyj, rozmawiaj, po kontrze rzuć wrogiem"], ["Esc / Start", "pauza"],
]

var page := &""
var summary: Array = []
var verdict := "SPRAWA ZAŁATWIONA"
## Set when another day follows this case.
var next_day := false
var next_label := "Następny dzień"
## Pages of the notebook under the counter. Offers are [label, what].
var photo := false
var notes: Array[String] = []
var offers: Array = []
## The walker: rows of [label, rule, what].
var rack: Array = []
var defeat := DEFEAT
var _box := VBoxContainer.new()
var _logo := TextureRect.new()
var _title := ""
var _sure := false
var _back := &"title"
var _reading_from := &""
var _bold := FontVariation.new()
var _wide := FontVariation.new()


func _ready() -> void:
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.65
	_wide.base_font = ThemeDB.fallback_font
	_wide.variation_embolden = 1.25
	_wide.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.18, 1), Vector2.ZERO)
	theme = _theme()
	_box.add_theme_constant_override("separation", 10)
	add_child(_box)
	_logo.name = "Logo"
	_logo.texture = LOGO
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_SCALE
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_logo)
	resized.connect(_arrange)
	visible = false


func can_continue() -> bool:
	return State.read() != null


func open(which: StringName) -> void:
	if which == &"notebook" and page != &"notebook":
		_reading_from = page
	page = which
	visible = true
	_sure = false
	for child in _box.get_children():
		_box.remove_child(child)
		child.queue_free()
	match which:
		&"title":
			_title = ""
			if can_continue():
				_add("Kontynuuj", &"continue")
			_add("Nowa gra", &"new")
			_add("Rozgrzewka na torze", &"course")
			_add("Ustawienia", &"settings")
			_add("Sterowanie", &"controls")
			if not OS.has_feature("web"):
				_add("Wyjście", &"quit")
			_back = &"title"
		&"pause":
			_title = "PAUZA"
			_add("Wróć do gry", &"resume")
			if notes:
				_add("Zeszyt", &"notebook")
			_add("Od ostatniego zapisu", &"retry")
			_add("Ustawienia", &"settings")
			_add("Sterowanie", &"controls")
			_add("Wyjdź do menu", &"title")
			_back = &"pause"
		&"fallen":
			_title = defeat
			_add("Spróbuj jeszcze raz", &"retry")
			_add("Ustawienia", &"settings")
			_add("Wyjdź do menu", &"title")
			_back = &"fallen"
		&"over":
			_title = verdict
			for line in summary:
				_label(line, 21)
			_label("", 5)
			if next_day:
				_add(next_label, &"next")
			if notes:
				_add("Zajrzyj do zeszytu", &"notebook")
			_add("Wróć do menu", &"title")
		&"notebook":
			_title = "ZESZYT POD LADĄ"
			for line in notes:
				_label(line, 21)
			for offer in offers:
				_add(offer[0], offer[1])
			_add("Zamknij zeszyt", &"back")
		&"arsenal":
			_title = "CHODZIK"
			var note := _label("", 21)
			note.custom_minimum_size.y = 62
			for row in rack:
				var entry := _add(row[0], row[2])
				entry.focus_entered.connect(func(): note.text = row[1])
			_add("Zostaw, jak jest", &"resume")
		&"settings":
			_title = "USTAWIENIA"
			_slider("Muzyka", &"music", 0.0, 1.0)
			_slider("Efekty", &"effects", 0.0, 1.0)
			_slider("Czułość kamery", &"sensitivity", 0.2, 3.0)
			_cycle("Trudność", &"difficulty", Settings.DIFFICULTY.map(func(level): return level.name))
			_cycle("Grafika", &"quality", Settings.QUALITY)
			if not OS.has_feature("web"):
				_cycle("Pełny ekran", &"fullscreen", ["Nie", "Tak"])
			_add("Gotowe", &"back")
		&"controls":
			_title = "STEROWANIE"
			var grid := GridContainer.new()
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 28)
			_box.add_child(grid)
			for row in CONTROLS:
				for i in 2:
					var cell := Label.new()
					cell.text = row[i]
					cell.add_theme_font_size_override("font_size", 18)
					cell.add_theme_color_override("font_color", PAPER if i else GOLD)
					grid.add_child(cell)
			_add("Gotowe", &"back")
	_arrange()
	for child in _box.get_children():
		if child is Button:
			child.grab_focus()
			break
	queue_redraw()


func close() -> void:
	visible = false
	page = &""


func button(label: String) -> Button:
	for child in _box.get_children():
		if child is Button and child.text == label:
			return child
	return null


## Escape and the pad's B button.
func go_back() -> void:
	match page:
		&"settings", &"controls":
			open(_back)
		&"pause", &"arsenal":
			chosen.emit(&"resume")
		&"notebook":
			if _reading_from == &"":
				chosen.emit(&"resume")
			else:
				open(_reading_from)


func _add(label: String, what: StringName) -> Button:
	var entry := Button.new()
	entry.text = label
	entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
	entry.custom_minimum_size = Vector2(390, 46)
	entry.pressed.connect(_pick.bind(what, entry))
	entry.mouse_entered.connect(entry.grab_focus)
	entry.focus_entered.connect(func(): Sound.play(&"tick", null, -14))
	_box.add_child(entry)
	return entry


func _pick(what: StringName, entry: Button) -> void:
	Sound.play(&"select", null, -6)
	match what:
		&"settings", &"controls", &"notebook":
			open(what)
		&"back":
			go_back()
		&"new":
			# Don't throw away somebody's progress by accident.
			if can_continue() and not _sure:
				_sure = true
				entry.text = "Skasować zapis i zacząć?"
				return
			chosen.emit(what)
		_:
			chosen.emit(what)


func _label(text: String, pixels: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", PAPER)
	if page in [&"notebook", &"arsenal"]:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = 860
	_box.add_child(label)
	return label


func _row(text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size.x = 560
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = 210
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", PAPER)
	row.add_child(label)
	_box.add_child(row)
	return row


func _slider(text: String, key: StringName, low: float, high: float) -> void:
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 0.05
	slider.value = Settings.get_value(key)
	slider.custom_minimum_size = Vector2(330, 34)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(value: float):
		Settings.set_value(key, value)
		changed.emit()
		if key == &"effects":
			Sound.play(&"select", null, -6))
	_row(text).add_child(slider)


func _cycle(text: String, key: StringName, names: Array) -> void:
	var entry := Button.new()
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entry.custom_minimum_size.y = 42
	entry.text = names[int(Settings.get_value(key))]
	entry.pressed.connect(func():
		var next := (int(Settings.get_value(key)) + 1) % names.size()
		Settings.set_value(key, bool(next) if Settings.DEFAULTS[key] is bool else next)
		entry.text = names[next]
		Sound.play(&"select", null, -6)
		changed.emit())
	_row(text).add_child(entry)


func _arrange() -> void:
	_box.reset_size()
	_logo.visible = page == &"title"
	_logo.size = Vector2(LOGO.get_size().aspect(), 1.0) * size.y * 0.355
	_logo.position = Vector2(maxf(64, size.x * 0.07) - 10, size.y * 0.022)
	var top := size.y * 0.475 if page == &"title" else 178.0
	_box.position = Vector2(maxf(64, size.x * 0.07), minf(top, size.y - _box.get_combined_minimum_size().y - 36))
	queue_redraw()


func _draw() -> void:
	if page == &"title":
		# Shade the side with text, keep the scene visible.
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x * 0.62, 0), Vector2(size.x * 0.46, size.y), Vector2(0, size.y)]),
				PackedColorArray([Color(INK, 0.92), Color(INK, 0.0), Color(INK, 0.0), Color(INK, 0.92)]))
		var at := Vector2(maxf(64, size.x * 0.07) + 4, size.y * 0.41)
		draw_string(_bold, at, "Część I – Warzywniak po zmroku", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, PAPER)
		draw_string(ThemeDB.fallback_font, at + Vector2(0, 24), "Wiek to tylko liczba. Torebka to argument.", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, GOLD)
	else:
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, 0.86))
		var at := Vector2(maxf(64, size.x * 0.07), 116)
		draw_string(_wide, at, _title, HORIZONTAL_ALIGNMENT_LEFT, -1, 48, GOLD)
		draw_rect(Rect2(at + Vector2(0, 18), Vector2(300, 6)), RED)


		if page == &"notebook" and photo:
			draw_set_transform(Vector2(size.x - 168, 146), 0.09)
			draw_rect(Rect2(-126, -86, 252, 183), PAPER)
			draw_texture_rect(preload("res://ui/kolo.webp"), Rect2(-117, -78, 234, 156), false)
			draw_set_transform(Vector2.ZERO)


func _theme() -> Theme:
	var look := Theme.new()
	look.default_font = _bold
	look.default_font_size = 22
	for part in [["normal", Color(INK, 0.82), PAPER], ["hover", RED, PAPER], ["focus", RED, PAPER], ["pressed", GOLD, INK]]:
		var plate := StyleBoxFlat.new()
		plate.bg_color = part[1]
		plate.skew = Vector2(0.18, 0)
		plate.content_margin_left = 24
		plate.content_margin_right = 24
		plate.border_width_left = 6
		plate.border_color = GOLD if part[0] != "normal" else RED
		look.set_stylebox(part[0], "Button", plate)
	for state in ["font_color", "font_hover_color", "font_focus_color"]:
		look.set_color(state, "Button", PAPER)
	look.set_color("font_pressed_color", "Button", INK)
	var groove := StyleBoxFlat.new()
	groove.bg_color = Color("2b3358")
	groove.content_margin_top = 5
	groove.content_margin_bottom = 5
	look.set_stylebox("slider", "HSlider", groove)
	for part in ["grabber_area", "grabber_area_highlight"]:
		var filled := groove.duplicate()
		filled.bg_color = GOLD if part == "grabber_area" else RED
		look.set_stylebox(part, "HSlider", filled)
	return look
