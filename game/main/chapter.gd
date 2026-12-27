extends Node
## One chapter of the album in one place. main.gd builds the place and Gienia, then
## passes on what happens there. Stories are told like films: the camera drifts over
## the place while Gienia talks.

const Story := preload("res://main/story.gd")
const Sound := preload("res://core/sound.gd")
const Walker := preload("res://world/walker.gd")
const GOLD := Color("ffba4a")
const TEAL := Color("7fe0c8")
const DRIFT := 9.0
const JAR := 40.0

var main: Node
var state: RefCounted:
	get:
		return main.state
var place: Node3D:
	get:
		return main.place
var player: CharacterBody3D:
	get:
		return main.player
var squad: Node:
	get:
		return main.squad
var hud: Control:
	get:
		return main.hud
var walker: Node3D
## Jars of broth the neighbours still have for her here.
var jars := 0

var _views: Array = []
var _told := 0
var _shown := -1
var _age := 0.0


func _ready() -> void:
	enter()


func enter() -> void:
	pass


## Returns true if this chapter has dealt with it.
func used(_spot: String) -> bool:
	return false


func cleared() -> void:
	pass


## Gienia has come close to a boss who isn't awake yet.
func met() -> void:
	pass


# --- Telling -------------------------------------------------------------------

## Each view is [from, to, target]. The camera takes one for every line.
func tell(caption: String, lines: Array, done: Callable, views: Array = place.views) -> void:
	_views = views
	_told = lines.size()
	_shown = -1
	hud.film = caption
	main._talk(lines, func(answer: int):
		_views = []
		hud.film = ""
		done.call(answer))
	var camera: Camera3D = main._talk_camera
	if not camera.is_inside_tree():
		main.world.add_child(camera)
	camera.fov = 48.0
	_drift(0.0)
	camera.make_current()


func _process(delta: float) -> void:
	if _views:
		_drift(delta)


func _drift(delta: float) -> void:
	var line := clampi(_told - hud._lines.size(), 0, _told - 1)
	_age += delta
	if line != _shown:
		_shown = line
		_age = 0.0
	var view: Array = _views[line % _views.size()]
	var t := 1.0 - pow(1.0 - minf(1.0, _age / DRIFT), 2.0)
	main._talk_camera.position = (view[0] as Vector3).lerp(view[1], t)
	main._talk_camera.look_at(view[2])


func bark(about: StringName, chance := 1.0) -> void:
	if randf() < chance:
		hud.bark(Story.BARKS[about].pick_random())


# --- Rewards --------------------------------------------------------------------

## Respect and money for the mission, once in every save.
func reward(mission: StringName) -> void:
	var paid: Dictionary = state.honour(mission)
	if paid.is_empty():
		return
	Sound.play(&"till")
	var at := player.global_position + Vector3.UP * 1.9
	hud.popup(at, "+%d respektu" % paid.respect, TEAL, 32)
	if paid.money:
		hud.popup(at + Vector3.UP * 0.4, "+%d zł" % paid.money, GOLD, 32)
	if paid.promoted:
		hud.toast("Nowa ranga na osiedlu: %s" % state.rank_name())


# --- Help -----------------------------------------------------------------------

func bring_walker(at: Vector3, heading: float, shop := false) -> void:
	walker = Walker.create(place, at, heading)
	walker.player = player
	walker.squad = squad
	place.spots["walker"] = walker.spot
	walker.spot.used.connect(main._open_rack.bind(shop))
	hud.walker = walker
	stock()


func stock() -> void:
	if walker:
		walker.stock(state.owned, state.weapon, state.spare)


func whistle() -> void:
	if walker and walker.summon(12.0 if state.rank() >= 3 else 20.0):
		bark(&"walker")


func _physics_process(_delta: float) -> void:
	var combat: Node = player.combat
	if jars == 0 or main.mode != &"play" or not squad.alerted or combat.health >= 30.0 or combat.health <= 0.0:
		return
	jars -= 1
	combat.health = minf(100.0, combat.health + JAR)
	combat.stamina = 100.0
	Sound.play(&"soup")
	hud.popup(player.global_position + Vector3.UP * 2.0, "+%d rosołu" % JAR, GOLD, 34)
	hud.bark(Story.BARKS[&"jar"].pick_random(), "Sąsiadka")
