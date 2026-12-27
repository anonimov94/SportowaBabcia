extends Node
## Directs "Awantura o pietruszkę". Builds one place at a time, reacts to what the
## player does there and moves the mission from one saved stage to the next.

const State := preload("res://core/state.gd")
const Settings := preload("res://core/settings.gd")
const Sound := preload("res://core/sound.gd")
const Lines := preload("res://main/dialogue.gd")
const Player := preload("res://player/player.tscn")
const Squad := preload("res://enemies/squad.gd")
const Duet := preload("res://enemies/duet.gd")
const Actor := preload("res://world/actor.gd")
const Gienia := preload("res://player/visual/gienia.gd")
const Patrol := preload("res://enemies/patrol.gd")
const Steps := preload("res://player/visual/steps.gd")
const Mornings := preload("res://main/mornings.gd")
const PLACES := {
	"shop": preload("res://world/shop.gd"),
	"basement": preload("res://world/basement.gd"),
	"parking": preload("res://world/parking.gd"),
	"market": preload("res://world/market.gd"),
	"bazaar": preload("res://world/bazaar.gd"),
	"stadium": preload("res://world/stadium.gd"),
	"allotment": preload("res://world/allotment.gd"),
	"queue": preload("res://world/queue.gd"),
	"courtyard": preload("res://world/courtyard.gd"),
}
## Newer places direct themselves.
const CHAPTERS := {
	"market": preload("res://main/market.gd"),
	"stadium": preload("res://main/race.gd"),
	"allotment": preload("res://main/plots.gd"),
	"queue": preload("res://main/line.gd"),
	"courtyard": preload("res://main/disco.gd"),
}
## Clothes she can fight in.
const ARMED: Array[StringName] = [&"tracksuit", &"coat"]
## Where each saved stage starts.
const STARTS := {
	&"morning": ["shop", "start"], &"gang": ["shop", "start"], &"basement": ["basement", "start"],
	&"night": ["parking", "start"], &"boss": ["parking", "boss"], &"return": ["parking", "boss"],
	&"epilogue": ["shop", "start"], &"done": ["shop", "start"],
	&"order": ["shop", "start"], &"evening": ["shop", "start"], &"dusk": ["basement", "start"],
	&"patrol": ["parking", "start"], &"closed": ["shop", "start"],
	&"saturday": ["shop", "start"], &"market": ["market", "start"], &"bazaar": ["bazaar", "start"], &"keys": ["bazaar", "keys"],
	&"invoice": ["shop", "start"],
	&"race": ["stadium", "start"], &"medal": ["shop", "start"], &"errand": ["shop", "start"],
	&"plots": ["allotment", "start"], &"king": ["allotment", "boss"], &"jars": ["shop", "start"],
	&"queue": ["queue", "start"], &"paper": ["shop", "start"], &"noise": ["shop", "start"],
	&"yard": ["courtyard", "start"], &"sebix": ["courtyard", "boss"], &"quiet": ["shop", "start"],
}
const GOLD := Color("ffba4a")
const PAPER := Color("fff5d9")
const BOSS_TALK := 7.0
## How close the sisters let her come: from behind they don't notice, from the tracks they do.
const SISTERS_TALK := {&"back": 2.4, &"tracks": 10.6}
## A sister caught with her back turned loses this long.
const SURPRISED := 1.8
const LESSON := 3
## Gienia on the title screen stands like in the logo: a low lunge, the cane pointed at you.
const LOGO_POSE := {"from": Vector2(0.45, -0.32), "to": Vector2(0.45, -0.32), "twist": 0.35, "bend": 0.16}

## menu, play, talk, fallen or over.
var mode := &"menu"
var state: RefCounted
var place: Node3D
var place_name := ""
var player: CharacterBody3D
var squad: Node
var boss: Node3D
var patrol: Node3D
## Directs the newer places. Older ones are directed below.
var chapter: Node
## Gienia waits for a signal.
var hold := false
var nearby: Node3D
## True while the screen is dark between places.
var moving := false

var _talk_from := BOSS_TALK
var _customer: Node3D
var _thugs: Array[Node3D] = []
var _slow := 0.0
var _title_camera: Camera3D
var _figure: Node3D
var _talk_camera := Camera3D.new()
var _clock := 0.0
var _wants_mouse := false
var _had_mouse := false
var _lost_mouse := false
var _fade: Tween

@onready var world := $World
@onready var hud := $Overlay/HUD
@onready var menu := $Overlay/Menu


func _ready() -> void:
	Settings.load_file()
	menu.chosen.connect(_on_menu)
	menu.changed.connect(_apply_settings)
	_apply_settings()
	_show_title()


func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if not _talk_camera.is_inside_tree():
		_talk_camera.free()


# --- Input and the clock -----------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.3):
		hud.gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		hud.gamepad = false
	if hud.loose_mouse and event is InputEventMouseButton and event.pressed:
		_grab_mouse(true)
	if moving:
		return
	if event.is_action_pressed("pause") or (menu.visible and event.is_action_pressed("ui_cancel")):
		if menu.visible:
			menu.go_back()
		elif mode == &"play" or mode == &"talk":
			_pause(true)
		get_viewport().set_input_as_handled()
	elif menu.visible:
		return
	elif mode == &"talk":
		if event.is_action_pressed("move_forward") or event.is_action_pressed("ui_up"):
			hud.move_choice(-1)
		elif event.is_action_pressed("move_back") or event.is_action_pressed("ui_down"):
			hud.move_choice(1)
		elif event.is_action_pressed("interact") or event.is_action_pressed("attack_light") or event.is_action_pressed("ui_accept"):
			Sound.play(&"tick", null, -12)
			hud.advance()
			get_viewport().set_input_as_handled()
	elif mode == &"play" and chapter and event.is_action_pressed("call_walker"):
		chapter.whistle()
	elif mode == &"play" and event.is_action_pressed("interact") and nearby and not player.combat.catch():
		Sound.play(&"select", null, -9)
		nearby.used.emit()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if OS.has_feature("web"):
		_watch_mouse()
	if _slow > 0.0:
		_slow -= delta / Engine.time_scale
		if _slow <= 0.0:
			Engine.time_scale = 1.0
	if _title_camera:
		_clock += delta
		_title_camera.position.x = 0.7 + 0.25 * sin(_clock * 0.23)
		_title_camera.look_at(Vector3(1.95, 1.2, -14.4))
		_figure.update_motion(0.0, delta)


func _physics_process(delta: float) -> void:
	if get_tree().paused or not player:
		return
	hud.active = mode != &"menu" and mode != &"over"
	player.control = mode == &"play" and not moving and not hold
	nearby = null
	hud.prompt = ""
	if mode != &"play" or moving:
		return
	state.seconds += delta
	var best := INF
	for spot in place.spots.values():
		var away: float = spot.global_position.distance_to(player.global_position)
		if spot.enabled and away < spot.radius and away < best:
			best = away
			nearby = spot
	hud.effort = place.awning.progress() if place_name == "bazaar" else 0.0
	if nearby and (nearby.in_fight or not (squad.alerted and not squad.members.is_empty() and squad._standing() > 0)):
		hud.prompt = nearby.label
	if is_instance_valid(boss) and not boss.awake and player.global_position.distance_to(boss.global_position) < _talk_from:
		_meet_boss()


# --- Menu, pause and settings --------------------------------------------------

func _on_menu(what: StringName) -> void:
	match what:
		&"new":
			State.erase()
			state = State.new()
			state.save()
			_resume()
		&"continue", &"retry":
			var previous: RefCounted = state
			state = State.read()
			if not state:
				state = State.new()
			if what == &"retry":
				if previous:
					state.hits = maxi(state.hits, previous.hits)
					state.counters = maxi(state.counters, previous.counters)
					state.falls = maxi(state.falls, previous.falls)
				state.health = 100.0
				state.save()
			_resume()
		&"next":
			state.next_day()
			state.save()
			_resume()
		&"ferrule":
			if state.trade_ferrule():
				Sound.play(&"till")
				_save(state.stage)
				_show_till()
				_write_notes()
			menu.open(&"notebook")
		&"resume":
			_pause(false)
		&"title":
			_show_title()
		&"course":
			get_tree().paused = false
			get_tree().change_scene_to_file("res://course/course.tscn")
		&"quit":
			get_tree().quit()
		_:
			_trade(what)


func _pause(on: bool) -> void:
	_normal_speed()
	get_tree().paused = on
	if on:
		_write_notes()
		menu.open(&"pause")
	else:
		menu.close()
	_grab_mouse(not on)


## What the notebook says today, and what can still be ordered from it.
func _write_notes() -> void:
	menu.notes.clear()
	menu.offers.clear()
	menu.photo = state.photo
	if state.album():
		menu.notes.append("Kasa: %d zł" % state.money)
		menu.notes.append("Respekt: %d · %s%s" % [state.respect, state.rank_name(), ", do następnej rangi %d" % state.to_next_rank() if state.to_next_rank() else ""])
		menu.notes.append(State.RANKS[state.rank()][2])
		menu.notes.append(chapter.Story.NOTES[state.stage] if chapter else "")
		_evidence_notes()
		return
	if not state.second_case():
		return
	var saturday: bool = State.STAGES.find(state.stage) >= State.STAGES.find(&"saturday")
	menu.notes.append("Kasa: %d zł      Partie ziemniaków: %d" % [state.money, state.potatoes])
	if state.order == &"":
		menu.notes.append("Szewc Mietek: partia ziemniaków, umówione %d zł. Odbiór dzisiaj." % State.ORDER_PRICE)
	elif state.soles:
		menu.notes.append("Szewc Mietek: zapłacił %d zł. Za rabat podkleił trampki." % (State.ORDER_PRICE - State.DISCOUNT))
		menu.notes.append("Na noc: filc pod trampkami. Patrol nie słyszy spokojnego kroku, sprint słyszy.")
	else:
		menu.notes.append("Szewc Mietek: zapłacił %d zł, bez rabatu." % State.ORDER_PRICE)
		if state.ferrule:
			menu.notes.append("Na noc: metalowe okucie laski od ślusarza Zenka. Podważy kratę %s." % ("przy torach na bazarze" if saturday else "przy śmietnikach"))
		elif not saturday:
			menu.notes.append("Na noc: bez ulepszenia. Zostaje główna brama, patrol słyszy kroki.")
	if state.card:
		menu.notes.append("Pan Czesław: rosół za 28 zł, uczciwie. Dał starą kartę przejazdową. Otwiera wszystko, co kolejowe.")
	elif state.crate:
		menu.notes.append("Pan Czesław: rosół za 35 zł. Zostawił solidną skrzynkę. Kto pod nią stoi i trzyma C, tego latarka nie widzi.")
	elif state.stage == &"saturday":
		menu.notes.append("Pan Czesław: włoszczyzna na niedzielny rosół, umówione %d zł. Odbiór dzisiaj." % State.STEW_PRICE)
	_evidence_notes()
	if state.stage in [&"saturday", &"market", &"bazaar"]:
		menu.notes.append("Trop: drugi raz kasują na bazarze pod wiaduktem. Budka kasjerki ma dwa zamki, a klucze noszą Siostry Promocja.")
	elif state.stage == &"keys":
		menu.notes.append("Dwa klucze od budki kasjerki na bazarze. Zdobyte w promocji.")
	if state.can_buy_ferrule():
		menu.notes.append("Oferta: ślusarz Zenek okuje laskę metalem. Do zamknięcia sklepu przyjmie zwrot.")
		menu.offers.append(["Kup okucie laski · %d zł" % State.FERRULE_PRICE, &"ferrule"])
	elif state.ferrule and state.stage == &"evening":
		menu.offers.append(["Oddaj okucie · %d zł" % State.FERRULE_PRICE, &"ferrule"])


func _evidence_notes() -> void:
	if state.stage == &"invoice" or state.album():
		menu.notes.append("Oryginał faktury nr 73 · " + State.STAMP)
		if state.stage == &"invoice":
			menu.notes.append("Zapytaj panią Halinę, kto podpisał odbiór na jej działce.")
	elif state.clue:
		menu.notes.append("Kopia faktury nr 73 z parkingu. Jedna dostawa, dwie wpłaty.")
	else:
		menu.notes.append("Trop: kopia faktury nr 73 wisi na budce na parkingu.")
	if state.photo:
		menu.notes.append("Zdjęcie Koła Gospodyń · Gienia i Zenon. „%s”" % hud.evidence.DEDICATION)


# --- The walker ------------------------------------------------------------------

## Everything on the walker. In the shop there are things to buy as well.
func _open_rack(shop: bool) -> void:
	_fill_rack(shop)
	_normal_speed()
	get_tree().paused = true
	menu.open(&"arsenal")
	_grab_mouse(false)


func _fill_rack(shop: bool) -> void:
	menu.rack.clear()
	for weapon: StringName in State.Weapons.DATA:
		var data: Dictionary = State.Weapons.DATA[weapon]
		if String(weapon) in state.owned:
			var hand := "   · prawa ręka" if weapon == state.weapon else "   · lewa ręka" if weapon == state.spare else ""
			menu.rack.append([data.name + hand, data.rule, StringName("take_" + weapon)])
		elif shop and data.has("price"):
			var short: int = data.price - state.money
			menu.rack.append(["Kup: %s   · %d zł%s" % [data.name, data.price, "" if short <= 0 else ", brakuje %d" % short], data.rule, StringName("buy_" + weapon)])


func _trade(what: StringName) -> void:
	var weapon := StringName(String(what).get_slice("_", 1))
	if what.begins_with("take_") and state.take(weapon):
		_arm()
		Sound.play(&"swap", null, -6)
		_pause(false)
	elif what.begins_with("buy_"):
		if state.buy(weapon):
			Sound.play(&"till")
			_save(state.stage)
			_show_till()
			_arm()
		else:
			Sound.play(&"tired", null, -5)
		_fill_rack(true)
		menu.open(&"arsenal")


## Puts the chosen weapons in her hands and the rest on the walker.
func _arm() -> void:
	var armed: bool = state.outfit in ARMED
	player.combat.weapon = state.weapon
	player.combat.spare = state.spare
	player.gienia.hold(state.weapon if armed else &"", state.spare)
	if chapter:
		chapter.stock()


func _open_notebook() -> void:
	_write_notes()
	_normal_speed()
	get_tree().paused = true
	menu.open(&"notebook")
	_grab_mouse(false)


func _grab_mouse(captured: bool) -> void:
	_wants_mouse = captured
	_lost_mouse = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE


## A browser takes the mouse back on Esc or when its window loses focus. The game gets no key
## press then, so a lost mouse means pause. A browser can also refuse to hand the mouse over.
func _watch_mouse() -> void:
	var held := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _had_mouse and not held and _wants_mouse:
		_lost_mouse = true
	_had_mouse = held
	if _lost_mouse and not moving:
		_lost_mouse = false
		if not menu.visible and (mode == &"play" or mode == &"talk"):
			_pause(true)
	hud.loose_mouse = _wants_mouse and not held and not hud.gamepad


func _apply_settings() -> void:
	Settings.apply(get_window())
	if player:
		player.camera.sensitivity = Settings.get_value(&"sensitivity")
		player.combat.parry_window = Settings.rules().parry
	if squad:
		squad.attackers = Settings.rules().attackers
		squad.damage_scale = Settings.rules().damage
		squad.health_scale = Settings.rules().health
		for foe in squad.members:
			foe.damage_scale = squad.damage_scale


func _show_title() -> void:
	_stop_fade()
	get_tree().paused = false
	_normal_speed()
	mode = &"menu"
	_clear()
	place = PLACES.parking.new()
	place_name = ""
	world.add_child(place)
	_figure = Gienia.new()
	_figure.position = Vector3(2.9, 0, -14.4)
	_figure.rotation.y = PI + 0.12
	world.add_child(_figure)
	_figure.hold(&"cane")
	_figure.strike(LOGO_POSE, 1, 1.0)
	# A warm lamp by the camera, or the night hides her face.
	var key := OmniLight3D.new()
	key.position = Vector3(1.5, 2.3, -11.7)
	key.light_color = Color("ffd2a0")
	key.light_energy = 2.4
	key.omni_range = 5.0
	world.add_child(key)
	_title_camera = Camera3D.new()
	_title_camera.position = Vector3(0.7, 1.3, -10.9)
	_title_camera.fov = 50.0
	world.add_child(_title_camera)
	_title_camera.make_current()
	hud.fade = 0.0
	hud.active = false
	menu.open(&"title")
	_grab_mouse(false)
	Sound.music(&"menu")


func _resume() -> void:
	menu.close()
	get_tree().paused = false
	_normal_speed()
	mode = &"play"
	_grab_mouse(true)
	var start: Array = STARTS[state.stage]
	_go(start[0], state.way if state.stage == &"bazaar" and state.way != &"" else start[1])


# --- Places ----------------------------------------------------------------------

func _clear() -> void:
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	hud.hush()
	hud.boss = null
	hud.rivals.clear()
	hud.effort = 0.0
	hud.player = null
	hud.squad = null
	hud.hints = false
	hud.film = ""
	hud.memory = false
	hud.race = []
	hud.gauge = []
	hud.walker = null
	hud.standing = ""
	menu.defeat = menu.DEFEAT
	hold = false
	chapter = null
	boss = null
	_talk_from = BOSS_TALK
	patrol = null
	nearby = null
	player = null
	squad = null
	_customer = null
	_thugs.clear()
	_title_camera = null
	_figure = null
	if _talk_camera.is_inside_tree():
		_talk_camera.get_parent().remove_child(_talk_camera)
	for child in world.get_children():
		world.remove_child(child)
		child.queue_free()


func _go(where: String, entry: String) -> void:
	_stop_fade()
	moving = true
	if player:
		player.control = false
	_fade = create_tween()
	_fade.tween_property(hud, "fade", 1.0, 0.28)
	_fade.tween_callback(_build.bind(where, entry))
	_fade.tween_interval(0.12)
	_fade.tween_callback(func(): moving = false)
	_fade.tween_property(hud, "fade", 0.0, 0.35)


## A quick hand can leave a place which still fades in. Then the first change must not
## give the controls back in the middle of the second.
func _stop_fade() -> void:
	if _fade:
		_fade.kill()
	moving = false


func _build(where: String, entry: String) -> void:
	_clear()
	place = PLACES[where].new()
	if "trial" in place:
		place.trial = state.second_case()
	place_name = where
	world.add_child(place)
	squad = Duet.new() if where == "bazaar" else Squad.new()
	squad.joined.connect(_on_joined)
	squad.cleared.connect(_on_cleared)
	squad.alarmed.connect(func():
		if state.stage == &"night":
			_goal("Noc · Parking", "Rozpraw się z ludźmi Kartelu")
			hud.toast("Gdy błyśnie pięść, podnieś gardę. Potem oddaj.")
		elif state.stage == &"patrol":
			state.alarm = true
			_goal("Noc · Parking", "Alarm! Rozpraw się z patrolem")
			_say_something(&"noticed", 1.0)
		elif state.stage == &"bazaar":
			_sisters_fight())
	world.add_child(squad)
	player = Player.instantiate()
	world.add_child(player)
	var at: Array = place.entries[entry]
	player.place(at[0], at[1], at[2])
	squad.prepare(place, player)
	var combat: Node = player.combat
	combat.struck.connect(_on_struck)
	combat.hurt.connect(_on_hurt)
	combat.defeated.connect(_on_defeated)
	combat.weapon_changed.connect(func():
		if state.outfit == &"tracksuit":
			state.weapon = combat.weapon
			state.spare = combat.spare)
	combat.can_rush = state.rush and state.outfit == &"tracksuit"
	combat.health = clampf(state.health, 1.0, 100.0)
	_dress()
	_apply_settings()
	hud.player = player
	hud.squad = squad
	if state.second_case() and where in ["basement", "parking", "market"]:
		world.add_child(Steps.new(player, state.soles))
	for spot in place.spots:
		place.spots[spot].used.connect(_on_used.bind(spot))
	if state.album() or CHAPTERS.has(where):
		chapter = CHAPTERS.get(where, Mornings).new()
		chapter.main = self
		world.add_child(chapter)
		return
	match where:
		"shop":
			_enter_shop()
		"basement":
			_enter_basement()
		"parking":
			_enter_parking()
		"bazaar":
			_enter_bazaar()


func _dress() -> void:
	var ready_to_fight: bool = state.outfit in ARMED
	if player.gienia.outfit != state.outfit:
		player.gienia.wear(state.outfit)
	player.combat.enabled = ready_to_fight
	_arm()
	hud.show_vitals = ready_to_fight


func _goal(where: String, what: String) -> void:
	hud.place = where
	hud.objective = what


func _show_till(on := true) -> void:
	hud.money = state.money if on else -1
	hud.stock = "ziemniaki: %d" % state.potatoes if state.second_case() and state.stage != &"saturday" else "pietruszka: %d" % state.parsley
	hud.standing = "respekt %d · %s" % [state.respect, state.rank_name()] if state.respect else ""


func _save(stage: StringName) -> void:
	state.stage = stage
	if player:
		state.health = player.combat.health
	if state.save():
		hud.toast("Zapisano")
	else:
		hud.toast("Nie udało się zapisać gry")


## Runs later, unless Gienia has left this place by then. Waits while paused.
func _later(seconds: float, what: Callable) -> void:
	var timer := place.create_tween()
	timer.tween_interval(seconds)
	timer.tween_callback(what)


func _talk(lines: Array, done := Callable(), partner: Node3D = null) -> void:
	mode = &"talk"
	if partner:
		_frame_both(partner)
	hud.say(lines, func(answer: int):
		mode = &"play"
		player.camera.make_current()
		if done.is_valid():
			done.call(answer))


## Show Gienia and the other person from the side while they talk.
func _frame_both(partner: Node3D) -> void:
	var here := player.global_position
	var there := partner.global_position
	var line := there - here
	line.y = 0
	player.gienia.rotation.y = atan2(-line.x, -line.z)
	var middle := (here + there) / 2.0 + Vector3.UP * 1.2
	var side := line.normalized().cross(Vector3.UP)
	var reach := maxf(2.5, line.length() * 0.85)
	var best := 0.0
	# Take the side with more room, a little behind Gienia.
	for sign_ in [-1.0, 1.0]:
		var way: Vector3 = (side * sign_ - line.normalized() * 0.32 + Vector3.UP * 0.12).normalized()
		var ray := PhysicsRayQueryParameters3D.create(middle, middle + way * (reach + 0.3), 1)
		var found := player.get_world_3d().direct_space_state.intersect_ray(ray)
		var room: float = middle.distance_to(found.position) - 0.3 if found else reach
		if room > best + 0.1:
			best = room
			_talk_camera.position = middle + way * room
	if not _talk_camera.is_inside_tree():
		world.add_child(_talk_camera)
	_talk_camera.fov = 52.0
	_talk_camera.look_at(middle + Vector3.DOWN * 0.18)
	_talk_camera.make_current()


# --- The shop ----------------------------------------------------------------------

func _enter_shop() -> void:
	var stage: StringName = state.stage
	place.close(stage == &"basement" or stage == &"dusk")
	place.show_parsley(state.parsley)
	place.show_potatoes(state.potatoes)
	_show_till()
	match stage:
		&"morning":
			Sound.music(&"day")
			_goal("Rano · Warzywniak", "Obsłuż panią Halinę")
			_customer = Actor.create(world, &"halina", Vector3(-0.7, 0, 1.4), 0.0)
			place.spots.counter.enabled = true
			_later(0.6, func(): Sound.play(&"bell"))
		&"gang":
			Sound.music(&"day")
			_goal("Rano · Warzywniak", "Ktoś wchodzi do sklepu")
			_later(0.9, _gang_comes)
		&"basement":
			Sound.music(&"night")
			_goal("Wieczór · Warzywniak", "Zejdź do piwnicy")
			place.spots.cellar.enabled = true
		&"epilogue":
			Sound.music(&"day")
			_goal("Następny poranek · Warzywniak", "Obsłuż panią Halinę")
			_customer = Actor.create(world, &"halina", Vector3(-0.7, 0, 1.4), 0.0)
			place.spots.counter.enabled = true
			_later(0.6, func(): Sound.play(&"bell"))
		&"done":
			Sound.music(&"day")
			_goal("Następny poranek · Warzywniak", "Sprawa załatwiona")
			_finish()
		&"order":
			Sound.music(&"day")
			_goal("Drugi dzień · Warzywniak", "Obsłuż szewca Mietka")
			_customer = Actor.create(world, &"szewc", Vector3(-0.7, 0, 1.4), 0.0)
			place.spots.counter.label = "Obsłuż szewca"
			place.spots.counter.enabled = true
			_later(0.6, func(): Sound.play(&"bell"))
		&"evening":
			Sound.music(&"day")
			_goal("Drugi dzień · Warzywniak", "Zajrzyj do zeszytu, potem zamknij sklep")
			for spot in ["notebook", "door", "cellar"]:
				place.spots[spot].enabled = true
		&"dusk":
			Sound.music(&"night")
			_goal("Drugi wieczór · Warzywniak", "Zejdź do piwnicy")
			place.spots.cellar.enabled = true
		&"closed":
			Sound.music(&"day")
			_goal("Następny poranek · Warzywniak", "Kwit w zeszycie")
			_finish()
		&"saturday":
			Sound.music(&"day")
			place.spots.notebook.enabled = true
			if state.stew != &"":
				_goal("Sobota · Warzywniak", "Zamknij sklep i idź na bazar")
				place.spots.door.label = "Zamknij sklep i idź na bazar"
				place.spots.door.enabled = true
				return
			_goal("Sobota · Warzywniak", "Obsłuż pana Czesława")
			_customer = Actor.create(world, &"czeslaw", Vector3(-0.7, 0, 1.4), 0.0)
			place.spots.counter.label = "Obsłuż pana Czesława"
			place.spots.counter.enabled = true
			_later(0.6, func(): Sound.play(&"bell"))
		&"invoice":
			Sound.music(&"day")
			_goal("Niedziela · Warzywniak", "Faktura rozliczona")
			_finish()


func _on_used(spot: String) -> void:
	if chapter and chapter.used(spot):
		return
	match spot:
		"counter":
			place.spots.counter.enabled = false
			if state.stage == &"epilogue":
				_talk(Lines.MORNING_AFTER, _after_reward, _customer)
			elif state.stage == &"order":
				_talk(Lines.COBBLER, _after_potatoes, _customer)
			elif state.stage == &"saturday":
				_talk(Lines.CZESLAW, _after_stew, _customer)
			else:
				_talk(Lines.ORDER, _after_order, _customer)
		"door":
			place.spots.door.enabled = false
			place.close(true)
			Sound.play(&"shutter")
			if state.stage == &"saturday":
				place.spots.notebook.enabled = false
				state.outfit = &"tracksuit"
				player.combat.health = 100.0
				_save(&"market")
				_talk(Lines.CLOSING_SATURDAY, func(_answer): _go("market", "start"))
				return
			var second: bool = state.stage == &"evening"
			_save(&"dusk" if second else &"basement")
			place.spots.notebook.enabled = false
			_talk(Lines.CLOSING_SECOND if second else Lines.CLOSING, func(_answer): _enter_shop())
		"notebook":
			_open_notebook()
		"cellar":
			_go("basement", "start")
		"stairs":
			_go("shop", "cellar")
		"wardrobe":
			_change_clothes()
		"spar":
			_practise()
		"exit":
			if state.outfit != &"tracksuit":
				_talk(Lines.NOT_DRESSED)
				return
			if state.stage == &"evening":
				_talk(Lines.STILL_OPEN)
				return
			player.combat.health = 100.0
			_save(&"patrol" if state.stage == &"dusk" else &"night")
			_go("parking", "start")
		"passage":
			place.spots.passage.enabled = false
			place.open_passage()
			squad.prepare(place, player)
			Sound.play(&"gate", player.global_position)
		"trial":
			place.spots.trial.enabled = not state.ferrule
			if state.ferrule:
				place.pry()
				Sound.play(&"gate", player.global_position)
				hud.toast("Okucie działa. Krata ustępuje.")
			else:
				Sound.play(&"block")
				hud.toast("Drewno się ślizga. Potrzebne metalowe okucie.")
		"grate":
			if not state.ferrule:
				_talk(Lines.GRATE_SHUT)
				return
			place.spots.grate.enabled = false
			place.open_grate()
			squad.prepare(place, player)
			Sound.play(&"gate", player.global_position)
		"receipt":
			if squad.alerted and squad._standing() > 0:
				return
			place.spots.receipt.enabled = false
			_talk(Lines.RECEIPT, _after_receipt)
		"soup":
			_drink_soup()
		"cashier":
			_open_booth()
		"rack":
			place.tip_rack(squad, player)
		"crank":
			place.awning.crank(player, squad)
		"home":
			player.combat.health = 100.0
			state.outfit = &"apron"
			_save(&"epilogue")
			_go("shop", "start")


func _after_order(answer: int) -> void:
	state.sell_parsley()
	state.tip = answer == 0
	Sound.play(&"till")
	place.show_parsley(state.parsley)
	_show_till()
	_save(&"gang")
	hud.popup(player.global_position + Vector3(0, 1.7, 0.9), "+%d zł" % State.PRICE, GOLD, 30)
	_talk(Lines.TIP if state.tip else Lines.NO_TIP, func(_answer):
		_customer.walk(Vector3(0, 0, 3.6), 0.0, true)
		_goal("Rano · Warzywniak", "Ktoś wchodzi do sklepu")
		_later(1.9, _gang_comes), _customer)


func _after_potatoes(answer: int) -> void:
	if not state.sell_potatoes(answer == 0):
		return
	Sound.play(&"till")
	place.show_potatoes(state.potatoes)
	_show_till()
	_save(&"evening")
	hud.popup(player.global_position + Vector3(0, 1.7, 0.9), "+%d zł" % (State.ORDER_PRICE - (State.DISCOUNT if state.soles else 0)), GOLD, 30)
	_talk(Lines.COBBLER_DISCOUNT if state.soles else Lines.COBBLER_FULL, func(_answer):
		_customer.walk(Vector3(0, 0, 3.6), 0.0, true)
		_enter_shop(), _customer)


func _after_stew(answer: int) -> void:
	var before: int = state.money
	if not state.sell_stew(answer == 0):
		return
	Sound.play(&"till")
	place.show_parsley(state.parsley)
	_show_till()
	_save(&"saturday")
	hud.popup(player.global_position + Vector3(0, 1.7, 0.9), "+%d zł" % (state.money - before), GOLD, 30)
	_talk(Lines.CZESLAW_HONEST if state.card else Lines.CZESLAW_CRATE, func(_answer):
		_customer.walk(Vector3(0, 0, 3.6), 0.0, true)
		_enter_shop(), _customer)


## The evening is over once the receipt is safe. Nobody has to walk back.
func _after_receipt(_answer: int) -> void:
	state.clue = true
	state.honour(&"receipt")
	state.outfit = &"apron"
	player.combat.health = 100.0
	Sound.play(&"victory")
	_save(&"closed")
	_go("shop", "start")


func _gang_comes() -> void:
	Sound.play(&"bell")
	Sound.music(&"night")
	for i in 3:
		var kind: StringName = [&"napastnik", &"ochroniarz", &"biegacz"][i]
		var thug: Node3D = Actor.create(world, kind, Vector3(0, 0, 3.7), 0.0)
		thug.walk(Vector3(-0.6 + [0.0, 1.25, -1.2][i], 0, 1.5 + [0.0, 0.35, 0.4][i]), i * 0.45)
		_thugs.append(thug)
	_later(1.7, func():
		_talk(Lines.THREAT, func(_answer):
			for i in 3:
				_thugs[i].walk(Vector3(0, 0, 3.7), i * 0.35, true)
			_goal("Rano · Warzywniak", "Zamknij sklep")
			place.spots.door.enabled = true, _thugs[0]))


func _after_reward(_answer: int) -> void:
	if state.pay_reward():
		Sound.play(&"till")
		hud.popup(player.global_position + Vector3(0, 1.7, 0.9), "+%d zł" % State.REWARD, GOLD, 34)
	state.honour(&"parsley")
	_show_till()
	_save(&"done")
	_customer.walk(Vector3(0, 0, 3.6), 0.4, true)
	Sound.play(&"victory")
	_later(1.6, _finish)


func _finish() -> void:
	mode = &"over"
	_write_notes()
	menu.next_day = state.stage in State.NEXT
	menu.next_label = {&"invoice": "Otwórz album Gieni"}.get(state.stage, "Następny dzień")
	menu.verdict = "KWIT ODZYSKANY" if state.clue else "SPRAWA ZAŁATWIONA"
	menu.summary = [
		"„Dwie w cenie jednej” · pierwszy wieczór",
		"Z alarmem: patrol długo popamięta torebkę" if state.alarm else "Bez alarmu: nikt nie wie, że Gienia tam była",
		state.score(),
		"W kasie: %d zł     W zeszycie: kopia faktury nr 73" % state.money,
		_standing(),
	] if state.clue else [
		"„Awantura o pietruszkę” · koniec pierwszej sprawy",
		"Czas: %d min %02d s" % [int(state.seconds) / 60, int(state.seconds) % 60],
		state.score(),
		"W kasie: %d zł     Trop: faktura numer 73" % state.money,
		_standing(),
	]
	if state.stage == &"invoice":
		menu.verdict = "RACHUNKI WYRÓWNANE"
		menu.summary = [
			"„Dwie w cenie jednej” · wieczór na bazarze%s" % {&"gate": ", przez bramę", &"back": ", za plecami patrolu", &"tracks": ", od strony torów"}.get(state.way, ""),
			"Pieczątka na fakturze nr 73: %s. Zapytaj Halinę." % State.STAMP,
			state.score(),
			"Zwrot za drugą wpłatę: +%d zł     W kasie: %d zł" % [State.REFUND, state.money],
			_standing(),
		]
	menu.open(&"over")
	_grab_mouse(false)


func _standing() -> String:
	return "Respekt na osiedlu: %d · %s" % [state.respect, state.rank_name()]


# --- The cellar ----------------------------------------------------------------------

func _enter_basement() -> void:
	Sound.music(&"night")
	_show_till(false)
	if place.trial:
		place.spots.trial.enabled = true
		hud.toast("Krąg wokół Gieni pokazuje, jak daleko słychać kroki.")
	place.spots.stairs.enabled = true
	place.spots.exit.enabled = true
	if state.outfit == &"tracksuit":
		place.take_suit()
		_ready_to_leave()
	else:
		place.spots.wardrobe.enabled = true
		_goal("Wieczór · Tajna piwnica", "Przebierz się przy szafie")


func _change_clothes() -> void:
	place.spots.wardrobe.enabled = false
	state.outfit = &"tracksuit"
	place.take_suit()
	_dress()
	Sound.play(&"zip")
	_save(state.stage)
	_talk(Lines.DRESSED, func(_answer): _ready_to_leave())


func _ready_to_leave() -> void:
	hud.hints = true
	place.spots.spar.enabled = true
	if state.stage == &"evening":
		_goal("Drugi wieczór · Tajna piwnica", "Wypróbuj sprzęt i wróć zamknąć sklep")
	else:
		_goal("Wieczór · Tajna piwnica", "Rozgrzej się lub wyjdź na podwórko")


## The dummy hits back until Gienia lands three counters.
func _practise() -> void:
	var dummy: Node3D = place.dummy
	place.spots.spar.enabled = false
	dummy.spar(player)
	var done := [0]
	_goal("Wieczór · Tajna piwnica", "Kontra: garda, gdy błyśnie, potem cios  0/%d" % LESSON)
	var count := func():
		done[0] += 1
		_goal("Wieczór · Tajna piwnica", "Kontra: garda, gdy błyśnie, potem cios  %d/%d" % [done[0], LESSON])
		if done[0] == LESSON:
			dummy.spar(null)
			for link in dummy.countered.get_connections():
				dummy.countered.disconnect(link.callable)
			hud.toast("Kontra opanowana")
			Sound.play(&"select")
			_ready_to_leave()
	dummy.countered.connect(count)


# --- The car park ----------------------------------------------------------------------

func _enter_parking() -> void:
	Sound.music(&"night")
	_show_till(false)
	hud.hints = true
	place.show_soup(false)
	match state.stage:
		&"night":
			_goal("Noc · Podwórko", "Dostań się na parking: brama albo furtka" if state.tip else "Wejdź na parking przez bramę")
			place.spots.passage.enabled = state.tip
			for member in place.GANG:
				squad.add(member[0], member[1], member[2])
		&"boss":
			_goal("Noc · Parking", "Znajdź szefa parkingu")
			_wait_for_boss()
		&"patrol":
			_goal("Drugi wieczór · Podwórko", "Zdobądź kwit z budki na parkingu")
			_later(1.0, func(): hud.toast(
				"Filc pod trampkami. Idź spokojnie (%s) za plecami patrolu." % ("LB" if hud.gamepad else "C") if state.soles
				else "Okucie na lasce. Krata jest przy śmietnikach." if state.ferrule
				else "Bez ulepszenia. Patrol słyszy kroki, a brama jest pilnowana."))
			state.alarm = false
			place.show_soup(not state.soup)
			for spot in ["passage", "grate", "receipt"]:
				place.spots[spot].enabled = true
			for member in place.GUARDS:
				squad.add(member[0], member[1], member[2])
			patrol = Patrol.new(squad, player, place.ROUND, state.soles)
			world.add_child(patrol)
		&"return":
			_goal("Noc · Parking", "Wróć do warzywniaka")
			place.spots.home.enabled = true


func _on_joined(foe: Node3D) -> void:
	foe.wounded.connect(_on_wounded)
	foe.landed.connect(_on_landed)
	foe.beaten.connect(func(_foe): _say_something(&"beaten", 0.6))


func _on_cleared() -> void:
	if chapter:
		chapter.cleared()
	elif state.stage == &"night":
		_save(&"boss")
		_goal("Noc · Parking", "Znajdź szefa parkingu")
		_later(1.0, _wait_for_boss)
	elif state.stage == &"patrol":
		_goal("Noc · Parking", "Zdejmij kwit z budki")
	elif state.stage == &"bazaar":
		Sound.music(&"night")
		place.fight_on(false)
		player.combat.health = 100.0
		state.honour(&"bazaar")
		state.stage = &"keys"
		# The combatant reports the last hit just after the squad emits cleared.
		_later(0.0, func(): _save(&"keys"))
		_later(1.7, func():
			_talk(Lines.SISTERS_BEATEN, func(_answer): _with_keys(), boss))
	elif state.stage == &"boss":
		Sound.music(&"night")
		_save(&"return")
		_later(1.7, func():
			_talk(Lines.BOSS_BEATEN, func(_answer):
				_goal("Noc · Parking", "Wróć do warzywniaka")
				place.spots.home.enabled = true, boss))


func _wait_for_boss() -> void:
	place.show_soup(not state.soup)
	squad.watching = false
	squad.alerted = false
	boss = squad.add(&"janusz", place.BOSS_AT, PI)
	boss.crashed.connect(_on_crash)
	hud.boss = boss


func _meet_boss() -> void:
	player.combat.focus = null
	if chapter:
		chapter.met()
		return
	if place_name == "bazaar":
		_talk({&"back": Lines.SISTERS_BEHIND, &"tracks": Lines.SISTERS_TRACKS}.get(state.way, Lines.SISTERS), _promotion, boss)
		return
	_talk(Lines.BOSS, func(_answer):
		Sound.music(&"boss")
		_goal("Noc · Parking", "Pokonaj Janusza Betona")
		hud.toast("Gdy opuści bark, zejdź mu z drogi. Najlepiej, żeby miał za tobą coś twardego.")
		squad.alert(), boss)


func _drink_soup() -> void:
	place.show_soup(false)
	state.soup = true
	player.combat.health = 100.0
	player.combat.stamina = 100.0
	Sound.play(&"soup")
	hud.popup(player.global_position + Vector3.UP * 1.9, "Moc rosołu!", GOLD, 30)
	_say_something(&"soup", 1.0)
	_save(state.stage)


# --- The market ------------------------------------------------------------------------

func _enter_bazaar() -> void:
	Sound.music(&"night")
	_show_till(false)
	if state.stage == &"keys":
		_with_keys()
		return
	hud.hints = true
	_goal("Wieczór · Bazar pod wiaduktem", "Podejdź do Sióstr Promocja")
	squad.watching = false
	squad.awning = place.awning
	# From behind the stalls Gienia finds them bent over the invoices.
	var facing := 0.0 if state.way == &"back" else PI
	_talk_from = SISTERS_TALK.get(state.way, BOSS_TALK)
	squad.add(&"danka", place.DANKA_AT, facing)
	squad.add(&"baska", place.BASKA_AT, facing)
	squad.rang.connect(_on_rang)
	squad.called_off.connect(func(): hud.popup(squad.baska.global_position + Vector3.UP * 2.3, "ODWOŁANE!", GOLD, 28))
	squad.left_alone.connect(func(foe): hud.bark(Lines.BARKS[StringName(foe.kind + "_alone")][0], foe.data.name.get_slice(" ", 0)))
	boss = squad.danka
	hud.rivals = [squad.danka, squad.baska]


func _with_keys() -> void:
	boss = null
	hud.rivals.clear()
	hud.hints = false
	place.spots.cashier.enabled = true
	_goal("Bazar · Dwa klucze", "Otwórz okienko pod szyldem KASA")


func _open_booth() -> void:
	if state.stage != &"keys" or not place.spots.cashier.enabled:
		return
	place.spots.cashier.enabled = false
	place.unlock()
	Sound.play(&"gate", null, -6.0)
	player.visible = false
	hud.film = "Bazar pod wiaduktem · Ostatnia klientka"
	_talk(Lines.CASHIER, func(_answer):
		hud.inspect(&"invoice", _file_invoice)
		mode = &"talk")
	if not _talk_camera.is_inside_tree():
		world.add_child(_talk_camera)
	_talk_camera.position = Vector3(0.28, 1.63, -7.95)
	_talk_camera.fov = 43.0
	_talk_camera.look_at(Vector3(-0.4, 1.22, -11.2))
	_talk_camera.make_current()


func _file_invoice() -> void:
	if not state.settle_invoice():
		return
	Sound.play(&"till")
	_save(&"invoice")
	player.visible = true
	hud.film = ""
	_talk(Lines.LEAD, func(_answer): _go("shop", "start"))


func _promotion(_answer: int) -> void:
	squad.alert()


## After the talk, or at once if Gienia strikes first.
func _sisters_fight() -> void:
	Sound.music(&"boss")
	_goal("Wieczór · Bazar pod wiaduktem", "Zdobądź oba klucze od Sióstr Promocja")
	hud.toast("Baśka podnosi dzwonek? Traf ją, zanim skończy.")
	place.fight_on(true)
	if state.way == &"back":
		for sister in squad.members:
			sister.tangle(SURPRISED)
			hud.popup(sister.global_position + Vector3.UP * 2.2, "ZASKOCZONA!", GOLD, 26)


func _on_rang() -> void:
	hud.toast("Dzwonek! Traf Baśkę albo szykuj dwie gardy.")
	_say_something(&"bell", 0.6)


# --- Feedback ----------------------------------------------------------------------

func _on_struck(target: Node3D, hit: Dictionary, result: StringName) -> void:
	if result == &"blocked":
		_freeze(0.03)
		return
	state.hits += 1
	if target.name == "Dummy":
		hud.popup(target.global_position + Vector3.UP * 1.9, "%d" % roundi(hit.damage), GOLD if hit.counter else PAPER, 30 if hit.heavy else 24)
	_freeze(0.09 if hit.heavy or hit.counter else 0.045)
	player.camera.shake(0.7 if hit.heavy or hit.counter else 0.28)


func _on_wounded(foe: Node3D, amount: float, result: StringName) -> void:
	var at := foe.global_position + Vector3.UP * 1.75
	if result == &"blocked":
		hud.popup(at, "blok", Color("9fb0d0"), 20)
	else:
		hud.popup(at, "%d" % roundi(amount), GOLD if amount >= 18.0 else PAPER, 34 if amount >= 18.0 else 25)


func _on_hurt(amount: float, result: StringName) -> void:
	var at := player.global_position + Vector3.UP * 1.8
	match result:
		&"parried":
			state.counters += 1
			hud.popup(at, "KONTRA!", GOLD, 34)
			Sound.play(&"parry")
			_slow_down(0.32, 0.3)
			_say_something(&"counter", 0.45)
		&"blocked", &"early":
			Sound.play(&"block")
			player.camera.shake(0.3)
			if result == &"early":
				hud.popup(at, "Za wcześnie", Color("9fb0d0"), 22)
		_:
			if result == &"broken":
				hud.popup(at, "Garda przełamana", Color("ff8a5c"), 24)
			Sound.play(&"hurt")
			hud.pain(clampf(amount / 22.0, 0.35, 1.0))
			player.camera.shake(clampf(amount / 20.0, 0.4, 1.2))
			_freeze(0.06)


func _on_landed(foe: Node3D, on: StringName) -> void:
	state.hits += 1
	player.camera.shake(1.1)
	_freeze(0.09)
	var shout: String = {&"floor": "BĘC!", &"wall": "ŁUP!", &"cartons": "DO KARTONU!"}[on]
	hud.popup(foe.global_position + Vector3.UP * 1.1, shout, GOLD, 40)
	_say_something(&"throw", 0.6)


func _on_crash(at: Vector3) -> void:
	player.camera.shake(1.4)
	hud.popup(at + Vector3.UP * 2.0, "ŁUP!", GOLD, 44)
	_say_something(&"crash", 0.8)


func _on_defeated() -> void:
	mode = &"fallen"
	state.falls += 1
	Sound.music(&"")
	Sound.play(&"defeat")
	_slow_down(0.4, 0.6)
	_later(1.5, func():
		menu.open(&"fallen")
		_grab_mouse(false))


func _say_something(about: StringName, chance: float) -> void:
	if randf() < chance:
		hud.bark(Lines.BARKS[about].pick_random())


## A few frames of near stillness give a hit its weight.
func _freeze(seconds: float) -> void:
	_slow_down(0.05, seconds)


func _slow_down(scale: float, seconds: float) -> void:
	Engine.time_scale = scale
	_slow = maxf(_slow, seconds)


func _normal_speed() -> void:
	_slow = 0.0
	Engine.time_scale = 1.0
