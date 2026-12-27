extends "res://main/chapter.gd"
## 1971. Number 73 on a cinder track against three rivals. A roll in the right moment
## clears a hurdle and adds speed, a late one costs time. Fighting is not allowed here.

const Rival := preload("res://world/rival.gd")
const Settings := preload("res://core/settings.gd")
const Actor := preload("res://world/actor.gd")
const CAPTION := "Album Gieni · 1971 · Stadion Kolejarza"
const TINTS := [Color("4f8fd0"), Color("e2b33c"), Color("5fae6a"), Color("e7253b")]
const RIVALS := [[&"niebieska", 0, 5.05, 4], [&"zolta", 2, 5.3, 2], [&"zielona", 3, 5.5, 5]]
const COUNT := ["Do biegu...", "Gotowi...", "START!"]
const BOOST := 1.17
const BOOST_TIME := 1.1
const TRIP := 0.55

var rivals: Array[Node3D] = []
var running := false
var done := false
var clean := 0
var tripped := 0

var _along := 0.0
var _fast := 0.0


func enter() -> void:
	Sound.music(&"day")
	hud.memory = true
	main._show_till(false)
	main._goal("1971 · Spartakiada", "Dobiegnij pierwsza")
	main.menu.defeat = "DRUGIE MIEJSCE TO NIE MIEJSCE"
	main.hold = true
	player.combat.enabled = true
	player.combat.unarmed = true
	player.gienia.leap = 0.55
	var pace: float = [0.93, 1.0, 1.04][Settings.get_value(&"difficulty")]
	for row in RIVALS:
		rivals.append(Rival.create(place, row[0], row[1], row[2] * pace, row[3]))
	_along = place.progress(player.global_position)
	_show_standings()
	if state.falls > state.falls_before:
		# She knows the story by now and wants another go.
		main._later(0.6, _count_down)
	else:
		main._later(0.4, func(): tell(CAPTION, Story.RACE, func(_answer): _count_down()))


func _count_down() -> void:
	player.camera.reset_view(player.global_position, Vector2(0.0, -0.2))
	hud.toast("Sprint: Shift i W. Skok przez płotek: Spacja, tuż przed." if not hud.gamepad else "Sprint: RT. Skok przez płotek: B, tuż przed.")
	for i in COUNT.size():
		main._later(1.2 + i * 0.9, func():
			var last := i == COUNT.size() - 1
			hud.popup(place.at(6.0) + Vector3.UP * 2.2, COUNT[i], GOLD, 64 if last else 46)
			Sound.play(&"whistle" if last else &"tick", null, -4 if last else 0)
			if last:
				_go())


func _go() -> void:
	running = true
	main.hold = false
	place.cheer()
	for rival in rivals:
		rival.running = true


func _physics_process(delta: float) -> void:
	if done:
		return
	var before := _along
	_along = place.progress(player.global_position)
	for rival in rivals:
		rival.chase(_along, delta)
	_show_standings()
	if not running:
		return
	_fast = maxf(0.0, _fast - delta)
	player.locomotion.haste = BOOST if _fast > 0.0 else 1.0
	_steer(delta)
	_obstacles(before, _along)
	if _along >= place.FINISH:
		_finish()


func _show_standings() -> void:
	hud.race = []
	for i in rivals.size():
		hud.race.append([rivals[i].along / place.FINISH, TINTS[i]])
	hud.race.append([_along / place.FINISH, TINTS[-1]])


## The camera keeps an eye on the track, so one key is enough to run the bend.
func _steer(delta: float) -> void:
	var lane: float = place.LANES[place.LANE]
	var ahead: Vector3 = place.at(minf(_along + 5.0, place.LENGTH), lane) - player.global_position
	var camera: Camera3D = player.camera
	camera.yaw = lerp_angle(camera.yaw, atan2(-ahead.x, -ahead.z), 1.0 - exp(-4.0 * delta))


func _obstacles(before: float, now: float) -> void:
	var combat: Node = player.combat
	var jumping: bool = combat.state == combat.State.DODGE
	for hurdle in place.hurdles:
		if hurdle.down or before >= hurdle.along or now < hurdle.along:
			continue
		if hurdle.global_position.distance_to(player.global_position) > 0.85:
			continue
		if jumping:
			_clear_jump()
		else:
			hurdle.topple()
			_trip()
	var ditch: Vector2 = place.DITCH
	if now > ditch.x + 0.15 and now < ditch.y - 0.15 and not jumping and combat.state != combat.State.STAGGER:
		if before <= ditch.x + 0.15 or _fast == 0.0:
			Sound.play(&"splash", player.global_position)
			hud.popup(player.global_position + Vector3.UP * 1.6, "PLUSK!", Color("9fdcf0"), 38)
			_trip()
	elif before <= ditch.y and now > ditch.y and jumping:
		_clear_jump()


func _clear_jump() -> void:
	clean += 1
	_fast = BOOST_TIME
	hud.popup(player.global_position + Vector3.UP * 1.9, "HOP!", GOLD, 36)
	Sound.play(&"select", null, -4)
	place.cheer(0.8)
	bark(&"hop", 0.35)


func _trip() -> void:
	tripped += 1
	_fast = 0.0
	player.combat.stumble(TRIP, -player.gienia.global_basis.z)
	player.camera.shake(0.7)
	Sound.play(&"fall", player.global_position, -3)
	bark(&"trip", 0.6)


func _finish() -> void:
	done = true
	running = false
	main.hold = true
	player.locomotion.haste = 1.0
	hud.race = []
	place.cheer(2.0)
	Sound.play(&"cheer")
	if rivals.any(func(rival): return rival.along >= place.FINISH):
		_lost()
		return
	Sound.play(&"victory")
	hud.popup(player.global_position + Vector3.UP * 2.2, "PIERWSZA!", GOLD, 54)
	main._later(1.6, _podium)


func _lost() -> void:
	state.falls += 1
	main.mode = &"fallen"
	Sound.play(&"defeat")
	main._later(1.4, func():
		main.menu.open(&"fallen")
		main._grab_mouse(false))


func _podium() -> void:
	player.place(Vector3(-2.6, 0.62, 0.6), PI, Vector2(0.0, -0.1))
	for i in 2:
		var rival := rivals[2 - i]
		rival.stand(Vector3(-3.6 + i * 2.0, [0.42, 0.28][i], 0.6), PI)
	Actor.create(place, &"trener", Vector3(-0.6, 0, 1.6), 2.2)
	Actor.create(place, &"skarbnik", Vector3(-4.6, 0, 1.9), -2.3)
	var front := [
		[Vector3(-0.9, 1.5, 4.6), Vector3(-1.5, 1.5, 4.2), Vector3(-2.2, 1.25, 0.6)],
		[Vector3(-3.4, 1.6, 3.6), Vector3(-3.0, 1.7, 3.3), Vector3(-2.6, 1.7, 0.6)],
		[Vector3(-3.0, 1.55, 4.0), Vector3(-3.3, 1.5, 3.6), Vector3(-4.3, 1.4, 1.4)],
		[Vector3(-1.6, 1.4, 5.0), Vector3(-0.4, 2.4, 7.4), Vector3(-2.6, 1.3, 0.6)],
		[Vector3(-0.4, 2.4, 7.4), Vector3(2.4, 4.4, 10.0), Vector3(-2.6, 1.6, -2.0)],
	]
	tell(CAPTION, Story.RACE_WON, func(_answer):
		state.rush = true
		state.outfit = &"apron"
		reward(&"race")
		main._save(&"medal")
		main._go("shop", "start"), front)
