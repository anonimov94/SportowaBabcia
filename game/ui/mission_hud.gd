extends Control
## Everything drawn over the mission: goal, vitals, enemy bars, hints and dialogue.

const INK := Color("11162eef")
const GOLD := Color("ffba4a")
const PAPER := Color("fff5d9")
const RED := Color("f03946")
const TEAL := Color("3fd0c0")
const Tell := preload("res://combat/tell.gd")
const MARGIN := 24.0
const LETTERS_PER_SECOND := 70.0

var evidence := preload("res://ui/evidence.gd").new()
var player: CharacterBody3D
var squad: Node
var boss: Node3D
## Two bosses at once share the top row.
var rivals: Array = []
## Something that takes a moment and can be interrupted, from 0 to 1.
var effort := 0.0
var gamepad := false
var active := false
var show_vitals := false
var objective := ""
var place := ""
var prompt := ""
var money := -1
var stock := ""
## "65 · Nasza Gienia" next to the till, or nothing.
var standing := ""
## Caption of a film scene. While it is set, only the story is on the screen.
var film := ""
## An old photograph: warm light and dark corners.
var memory := false
## Runners as [share of the course, colour], Gienia last.
var race: Array = []
var walker: Node3D
## Something the level counts down or up, as [label, share, colour].
var gauge: Array = []
var hints := false
## Only in a browser: the mouse doesn't turn the camera until the player clicks.
var loose_mouse := false
## Darkness over the whole screen while changing places.
var fade := 0.0
var choices: Array = []
var choice := 0

var _bold := FontVariation.new()
var _lines: Array = []
var _done: Callable
var _speaker := ""
var _wrapped: PackedStringArray = []
var _letters := 0.0
var _length := 0
var _popups: Array[Dictionary] = []
var _toast := ""
var _toast_age := INF
var _pain := 0.0
var _shown_health := 100.0
var _boss_health := 1.0
var _rival_health := {}
var _bark := ""
var _bark_age := INF


func _ready() -> void:
	add_child(evidence)
	_bold.base_font = ThemeDB.fallback_font
	_bold.variation_embolden = 0.65
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func talking() -> bool:
	return evidence.visible or not _lines.is_empty()


## Lines are [speaker, text] or [speaker, text, [answers]]. `done` gets the last answer.
func say(lines: Array, done := Callable()) -> void:
	_lines = lines.duplicate()
	_done = done
	choice = 0
	_open_line()


func inspect(item: StringName, done: Callable) -> void:
	_done = done
	evidence.display(item)


func hush() -> void:
	evidence.display(&"")
	_lines.clear()
	choices = []
	_done = Callable()


func _open_line() -> void:
	var line: Array = _lines[0]
	_speaker = line[0]
	choices = line[2] if line.size() > 2 else []
	if choices:
		choice = 0
	_wrapped = _wrap(line[1], minf(size.x - 160, 860) - 64, 23)
	_letters = 0.0
	_length = 0
	for row in _wrapped:
		_length += row.length()


## The first press completes the line, the next one moves on.
func advance() -> void:
	if evidence.visible:
		if evidence.page == &"photo":
			evidence.display(&"back")
		else:
			evidence.display(&"")
			var closed := _done
			_done = Callable()
			closed.call()
		return
	if _letters < _length:
		_letters = _length
		return
	_lines.pop_front()
	if _lines:
		_open_line()
		return
	choices = []
	var done := _done
	_done = Callable()
	if done.is_valid():
		done.call(choice)


func move_choice(step: int) -> void:
	if choices and _letters >= _length:
		choice = posmod(choice + step, choices.size())


func toast(text: String) -> void:
	_toast = text
	_toast_age = 0.0


## A short remark from Gienia during a fight. It doesn't stop the game. Somebody else's
## remark comes with a name and doesn't wait for its turn.
func bark(text: String, who := "") -> void:
	if who or _bark_age > 4.0:
		_bark = ("%s: „%s”" % [who, text]) if who else "„%s”" % text
		_bark_age = 0.0


func popup(at: Vector3, text: String, tint: Color, pixels := 24) -> void:
	_popups.append({"at": at, "text": text, "tint": tint, "size": pixels, "age": 0.0, "drift": randf_range(-24, 24)})
	if _popups.size() > 24:
		_popups.pop_front()


func pain(strength: float) -> void:
	_pain = maxf(_pain, strength)


func _process(delta: float) -> void:
	_letters += delta * LETTERS_PER_SECOND
	_pain = move_toward(_pain, 0.0, delta * 1.5)
	_toast_age += delta
	_bark_age += delta
	for item in _popups:
		item.age += delta
	_popups = _popups.filter(func(item): return item.age < 0.9)
	if player:
		_shown_health = move_toward(_shown_health, player.combat.health, delta * 70.0)
	if is_instance_valid(boss):
		_boss_health = move_toward(_boss_health, boss.health / boss.max_health, delta * 0.4)
	for foe in rivals:
		if is_instance_valid(foe):
			_rival_health[foe] = move_toward(_rival_health.get(foe, 1.0), foe.health / foe.max_health, delta * 0.4)
	queue_redraw()


func _draw() -> void:
	if evidence.visible:
		return
	if active and memory:
		_old_paper()
	if active and film:
		_curtains()
		if _lines:
			_dialogue()
	elif active:
		_edges()
		_over_heads()
		_arrows()
		_goal()
		if show_vitals and player and not _lines:
			_vitals()
			_call_plate()
		if race:
			_race()
		if gauge and not _lines:
			_gauge()
		if is_instance_valid(boss) and boss.awake and boss.health > 0.0:
			_boss_bar()
		if _rivals_awake():
			_rival_bars()
		if _lines:
			_dialogue()
		else:
			_prompt()
			_remark()
		_notice()
	if fade > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.09, fade))


func _plate(at: Vector2, width: float, height: float, tint: Color) -> void:
	var skew := height * 0.2
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(skew, 0), at + Vector2(width + skew, 0),
		at + Vector2(width, height), at + Vector2(0, height),
	]), tint)


func _text(at: Vector2, text: String, pixels: int, tint: Color, bold := true) -> void:
	draw_string(_bold if bold else ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, tint)


func _middle(y: float, text: String, pixels: int, tint: Color) -> void:
	draw_string_outline(_bold, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, pixels, 8, Color("11162ecc"))
	draw_string(_bold, Vector2(0, y), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, pixels, tint)


func _width(text: String, pixels: int, bold := true) -> float:
	return (_bold if bold else ThemeDB.fallback_font).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels).x


func _wrap(text: String, width: float, pixels: int) -> PackedStringArray:
	var rows: PackedStringArray = []
	var row := ""
	for word in text.split(" "):
		var longer := word if row == "" else row + " " + word
		if _width(longer, pixels, false) > width and row != "":
			rows.append(row)
			row = word
		else:
			row = longer
	rows.append(row)
	return rows


func _goal() -> void:
	if objective == "":
		return
	var width := maxf(_width(objective, 22), _width(place, 15)) + 70
	_plate(Vector2(MARGIN, MARGIN), width, 74, INK)
	_plate(Vector2(MARGIN, MARGIN), 6, 74, RED)
	_plate(Vector2(MARGIN + 10, MARGIN), 3, 74, GOLD)
	_text(Vector2(MARGIN + 36, MARGIN + 28), place, 15, GOLD)
	_text(Vector2(MARGIN + 31, MARGIN + 57), objective, 22, PAPER)
	if money >= 0:
		var purse := "%d zł" % money
		var wide := _width(purse, 24) + _width(stock, 17) + 76 + (_width(standing, 17) + 26 if standing else 0.0)
		_plate(Vector2(size.x - wide - MARGIN - 10, MARGIN), wide, 48, INK)
		_text(Vector2(size.x - wide - MARGIN + 14, MARGIN + 32), purse, 24, GOLD)
		_text(Vector2(size.x - wide - MARGIN + 38 + _width(purse, 24), MARGIN + 31), stock, 17, PAPER)
		if standing:
			_text(Vector2(size.x - MARGIN - 26 - _width(standing, 17), MARGIN + 31), standing, 17, GOLD)


func _bar(at: Vector2, width: float, height: float, share: float, tint: Color, ghost := 0.0) -> void:
	_plate(at - Vector2(3, 3), width + 6, height + 6, Color("0a0e1fdd"))
	if ghost > share:
		_plate(at, width * ghost, height, Color("fff5d9aa"))
	if share > 0.005:
		_plate(at, width * share, height, tint)


func _vitals() -> void:
	var combat: Node = player.combat
	var at := Vector2(MARGIN, size.y - 118)
	_plate(at, 372, 92, INK)
	_plate(at, 6, 92, RED)
	_text(at + Vector2(32, 24), "GIENIA", 16, GOLD)
	var weapon: Dictionary = combat.Weapons.DATA[combat.weapon]
	var label: String = weapon.name
	_text(at + Vector2(362 - _width(label, 16), 24), label, 16, PAPER)
	var low: bool = combat.health < 30.0
	var tint := RED if not low else RED.lerp(PAPER, 0.35 + 0.35 * sin(Time.get_ticks_msec() * 0.012))
	_bar(at + Vector2(27, 34), 318, 19, combat.health / 100.0, tint, _shown_health / 100.0)
	_bar(at + Vector2(22, 64), 268, 10, combat.stamina / 100.0, TEAL if combat.stamina > 25 else GOLD)
	if combat.counter > 0.0:
		var pulse := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.02)
		var offer := "Oddaj:  %s" % ("X" if gamepad else "LPM")
		if combat.catch():
			offer += "      Rzuć:  %s" % ("A" if gamepad else "E")
		_middle(size.y * 0.7, offer, roundi(32 * pulse), GOLD)


func _boss_bar() -> void:
	# Right of the goal in the top row, also at 16:9.
	var width := minf(620, size.x - 480)
	var at := Vector2(size.x - width - MARGIN - 12, 58)
	_plate(at + Vector2(-20, -34), width + 34, 62, INK)
	_text(at + Vector2(4, -13), (boss.data.name.to_upper() + " · " + boss.data.title) if boss.data.has("title") else boss.data.name.to_upper(), 18, GOLD)
	_bar(at, width, 18, boss.health / boss.max_health, boss.data.get("tint", Color("b9c3cf")) if boss.state != boss.State.DAZED else GOLD, _boss_health)


## Under the goal: how the race stands.
func _race() -> void:
	var at := Vector2(size.x - 470 - MARGIN, MARGIN)
	_plate(at, 460, 74, INK)
	var own: float = race[-1][0]
	var ahead := race.slice(0, -1).filter(func(row): return row[0] > own).size()
	_text(at + Vector2(30, 28), "%d. miejsce" % (ahead + 1), 22, GOLD if ahead == 0 else PAPER)
	_plate(at + Vector2(28, 48), 400, 6, Color("fff5d944"))
	for i in race.size():
		var last := i == race.size() - 1
		draw_circle(at + Vector2(30 + 396 * clampf(race[i][0], 0.0, 1.0), 51), 10 if last else 7, race[i][1])
		if last:
			draw_arc(at + Vector2(30 + 396 * clampf(race[i][0], 0.0, 1.0), 51), 10, 0, TAU, 20, PAPER, 2.0, true)


func _gauge() -> void:
	var wide := 300.0
	var at := Vector2(size.x - wide - MARGIN - 30, MARGIN + (66 if is_instance_valid(boss) else 0))
	_plate(at, wide + 20, 62, INK)
	_text(at + Vector2(30, 25), gauge[0], 17, GOLD)
	_bar(at + Vector2(24, 36), wide - 30, 13, clampf(gauge[1], 0.0, 1.0), gauge[2])


## The walker above her health: ready, on its way or resting.
func _call_plate() -> void:
	if not is_instance_valid(walker):
		return
	var at := Vector2(MARGIN + 18, size.y - 160)
	var label := "chodzik jedzie" if walker.rolling else "chodzik za %d s" % ceili(walker.waiting()) if walker.waiting() > 0.0 else "zawołaj chodzik"
	_plate(at, _width(label, 16) + 74, 34, INK)
	var ready: bool = not walker.rolling and walker.waiting() == 0.0
	_plate(at + Vector2(8, 5), 28, 24, GOLD if ready else Color("5a6380"))
	_text(at + Vector2(17, 23), "↑" if gamepad else "G", 16, Color("11162e"))
	_text(at + Vector2(52, 23), label, 16, PAPER if ready else Color("9fb0d0"))


func _curtains() -> void:
	var high := size.y * 0.09
	draw_rect(Rect2(0, 0, size.x, high), Color("0a0d1c"))
	draw_rect(Rect2(0, size.y - high, size.x, high), Color("0a0d1c"))
	_text(Vector2(MARGIN + 20, high * 0.66), film, 21, GOLD)


func _old_paper() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("d99a4e", 0.13))
	var dark := Color("3a2208", 0.42)
	var clear := Color(dark, 0.0)
	var depth := size * 0.2
	for side in [[Vector2.ZERO, Vector2(size.x, 0), Vector2(0, depth.y)], [Vector2(0, size.y), size, Vector2(0, -depth.y)],
			[Vector2.ZERO, Vector2(0, size.y), Vector2(depth.x, 0)], [Vector2(size.x, 0), size, Vector2(-depth.x, 0)]]:
		draw_polygon(PackedVector2Array([side[0], side[1], side[1] + side[2], side[0] + side[2]]),
				PackedColorArray([dark, dark, clear, clear]))


func _rivals_awake() -> bool:
	return rivals.any(func(foe): return is_instance_valid(foe) and foe.awake)


## One bar for each sister. Whoever is beaten has given up her key.
func _rival_bars() -> void:
	var width := minf(300, (size.x - 480) / 2 - 24)
	for i in rivals.size():
		var foe: Node3D = rivals[i]
		if not is_instance_valid(foe):
			continue
		var at := Vector2(size.x - (width + 46) * (rivals.size() - i) - MARGIN + 18, 58)
		_plate(at + Vector2(-20, -34), width + 34, 62, INK)
		_text(at + Vector2(4, -13), foe.data.name.to_upper(), 18, GOLD)
		var note := "klucz zdobyty" if foe.health <= 0.0 else "DZWONI!" if foe.calling else "odcięta" if squad._cut_off(foe) else "nie widzi" if squad.blind(foe) else ""
		_text(at + Vector2(width + 2 - _width(note, 16), -13), note, 16, RED if foe.calling else PAPER)
		_bar(at, width, 18, foe.health / foe.max_health, foe.TINTS[foe.kind], _rival_health.get(foe, 1.0))


func _over_heads() -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	if squad:
		for foe in squad.members:
			if foe == boss or foe in rivals or foe.health <= 0.0 or not foe.awake:
				continue
			var head: Vector3 = foe.global_position + Vector3.UP * 1.95 * foe.data.size
			if camera.is_position_behind(head):
				continue
			var at := camera.unproject_position(head)
			_bar(at - Vector2(30, 0), 60, 6, foe.health / foe.max_health, GOLD if foe.shielded() else RED)
		if player and is_instance_valid(player.combat.focus):
			var chest: Vector3 = player.combat.focus.global_position + Vector3.UP * 1.15
			if not camera.is_position_behind(chest):
				draw_arc(camera.unproject_position(chest), 13, 0, TAU, 24, GOLD, 2.5, true)
	for item in _popups:
		if camera.is_position_behind(item.at):
			continue
		var spot := camera.unproject_position(item.at) + Vector2(item.drift * item.age, -64 * item.age)
		var tint: Color = item.tint
		tint.a = clampf((0.9 - item.age) * 3.0, 0, 1)
		var pixels: int = item.size
		spot.x -= _width(item.text, pixels) / 2
		draw_string_outline(_bold, spot, item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, 7, Color(0.05, 0.07, 0.15, tint.a))
		draw_string(_bold, spot, item.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pixels, tint)


## Blows building up outside the picture, as directions on the screen.
func warnings() -> Array:
	var found := []
	var camera := get_viewport().get_camera_3d()
	if not camera or not player or not squad:
		return found
	for foe in squad.members:
		# The bell is worth an arrow too: it can be stopped.
		var rings: bool = foe in rivals and foe.calling
		if not foe.threat and not rings:
			continue
		var chest: Vector3 = foe.global_position + Vector3.UP * 1.2
		if not camera.is_position_behind(chest) and Rect2(size * 0.06, size * 0.88).has_point(camera.unproject_position(chest)):
			continue
		var offset: Vector3 = (foe.global_position - player.global_position).rotated(Vector3.UP, -camera.global_rotation.y)
		found.append({"way": Vector2(offset.x, offset.z).normalized(), "tint": Tell.FLASH if foe.cue else GOLD if rings else foe.tell.tint, "now": foe.cue})
	return found


func _arrows() -> void:
	for arrow in warnings():
		var way: Vector2 = arrow.way
		var across := way.orthogonal()
		var reach := 1.25 if arrow.now else 1.0
		var at: Vector2 = size / 2 + way * size.y * 0.34
		for layer in [[34.0, INK], [26.0, arrow.tint]]:
			var wide: float = layer[0] * reach
			draw_colored_polygon(PackedVector2Array([at + way * wide, at + across * wide - way * wide * 0.5,
					at - way * wide * 0.1, at - across * wide - way * wide * 0.5]), layer[1])


func _prompt() -> void:
	var y := size.y - 156
	if effort > 0.0:
		_bar(Vector2(size.x / 2 - 110, y - 40), 220, 14, effort, GOLD)
	elif prompt != "":
		var key := "A" if gamepad else "E"
		var width := _width(prompt, 21) + 88
		var at := Vector2((size.x - width) / 2, y - 60)
		_plate(at, width, 44, INK)
		_plate(at + Vector2(6, 6), 34, 32, GOLD)
		_text(at + Vector2(20, 30), key, 20, Color("11162e"))
		_text(at + Vector2(62, 30), prompt, 21, PAPER)
	if hints and (not is_instance_valid(boss) or not boss.awake) and not _rivals_awake():
		var keys := ["LS", "ruch", "X", "cios", "RB", "ciężki", "LT", "blok / kontra", "B", "unik", "→", "broń", "R3", "cel"] if gamepad \
				else ["LPM", "cios", "F", "ciężki", "PPM", "blok / kontra", "Spacja", "unik", "Q", "broń", "Tab", "cel"]
		var total := 0.0
		for i in keys.size():
			total += _width(keys[i], 16, i % 2 == 0) + (9 if i % 2 == 0 else 24)
		var pen := Vector2(maxf(size.x - total - 40, 420), size.y - 42)
		_plate(pen - Vector2(24, 27), total + 26, 42, INK)
		for i in keys.size():
			_text(pen, keys[i], 16, GOLD if i % 2 == 0 else PAPER, i % 2 == 0)
			pen.x += _width(keys[i], 16, i % 2 == 0) + (9 if i % 2 == 0 else 24)


func _remark() -> void:
	if _bark_age < 2.6:
		_middle(size.y - (232 if prompt else 170), _bark, 23, PAPER)


func _notice() -> void:
	if loose_mouse and not _lines:
		var ask := "Kliknij w grę, aby obracać kamerę"
		var span := _width(ask, 19) + 48
		_plate(Vector2((size.x - span) / 2, 168), span, 39, INK)
		draw_string(_bold, Vector2(0, 194), ask, HORIZONTAL_ALIGNMENT_CENTER, size.x, 19, GOLD)
	if _toast_age < 2.8:
		var alpha := clampf(minf(_toast_age * 5.0, (2.8 - _toast_age) * 3.0), 0, 1)
		var width := _width(_toast, 20) + 60
		# Below the gauge when a boss pushes it down, and below the prompt if there is one.
		var low := 0.0 if not gauge or not is_instance_valid(boss) else 96.0 if prompt else 48.0
		_plate(Vector2((size.x - width) / 2, 116 + low), width, 42, Color(INK, INK.a * alpha))
		draw_string(_bold, Vector2(0, 144 + low), _toast, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color(GOLD, alpha))


func _dialogue() -> void:
	var width := minf(size.x - 160, 860)
	var height := 74.0 + _wrapped.size() * 31 + (choices.size() * 36 + 10 if choices and _letters >= _length else 0)
	var at := Vector2((size.x - width) / 2, size.y - height - 40)
	draw_rect(Rect2(at, Vector2(width, height)), INK)
	draw_rect(Rect2(at, Vector2(7, height)), RED)
	var tag := _width(_speaker, 19) + 44
	_plate(at + Vector2(18, -18), tag, 36, RED if _speaker == "Gienia" else GOLD)
	_text(at + Vector2(39, 7), _speaker, 19, PAPER if _speaker == "Gienia" else Color("11162e"))
	var left := int(_letters)
	for i in _wrapped.size():
		if left <= 0:
			break
		_text(at + Vector2(34, 52 + i * 31), _wrapped[i].left(left), 23, PAPER, false)
		left -= _wrapped[i].length()
	if _letters < _length:
		return
	if not choices:
		_text(at + Vector2(width - 92, height - 16), "%s  dalej" % ("A" if gamepad else "E"), 16, GOLD)
	for i in choices.size():
		var row := at + Vector2(34, 58 + _wrapped.size() * 31 + i * 36)
		if i == choice:
			_plate(row + Vector2(-4, 0), width - 66, 32, Color("ffba4a2e"))
			_text(row + Vector2(6, 23), ">", 20, GOLD)
		_text(row + Vector2(28, 23), choices[i], 20, GOLD if i == choice else PAPER, i == choice)


func _edges() -> void:
	if _pain <= 0.0:
		return
	var strong := Color(0.85, 0.05, 0.12, 0.4 * _pain)
	var clear := Color(strong, 0.0)
	var depth := size.y * 0.24
	for side in [[Vector2.ZERO, Vector2(size.x, 0), Vector2(0, depth)], [Vector2(0, size.y), size, Vector2(0, -depth)],
			[Vector2.ZERO, Vector2(0, size.y), Vector2(depth, 0)], [Vector2(size.x, 0), size, Vector2(-depth, 0)]]:
		draw_polygon(PackedVector2Array([side[0], side[1], side[1] + side[2], side[0] + side[2]]),
				PackedColorArray([strong, strong, clear, clear]))
