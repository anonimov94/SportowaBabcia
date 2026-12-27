extends SceneTree
## Renders the main moments of the mission to PNG files for a visual check.
## godot --path game --script res://tests/shots.gd -- <output folder> [name...]

const State := preload("res://core/state.gd")
const Settings := preload("res://core/settings.gd")

var main: Node
var folder: String
var only: PackedStringArray


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# The window must not take the keyboard from whoever is using the computer, or make noise.
	root.unfocusable = true
	root.set_disable_input(true)
	AudioServer.set_bus_mute(0, true)
	var args := OS.get_cmdline_user_args()
	folder = args[0]
	only = args.slice(1)
	State.path = "user://test_shots_%d.json" % OS.get_process_id()
	Settings.path = "user://test_shots_%d.cfg" % OS.get_process_id()
	main = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	await _shot("menu", 40)
	main.menu.open(&"settings")
	await _shot("settings", 5)
	main.menu.open(&"controls")
	await _shot("controls", 5)
	if _wanted("shop"):
		await _stage(&"morning")
		await _shot("shop", 40)
		main._on_used("counter")
		for i in 5:
			main.hud.advance()
			await _frames(3)
		await _shot("shop_talk", 90)
	if _wanted("gang"):
		await _stage(&"gang")
		await _shot("gang", 230)
	if _wanted("cellar"):
		await _stage(&"basement")
		await _shot("cellar", 30)
		main.state.outfit = &"tracksuit"
		main._dress()
		main._ready_to_leave()
		main.player.place(Vector3(-2.0, 0.06, -0.4), 0.3, Vector2(0.7, -0.15))
		main.player.combat._begin(main.player.combat.Weapons.DATA[&"bag"].light[0], 0)
		await _shot("cellar_hit", 13)
	if _wanted("yard"):
		await _stage(&"night", true)
		await _shot("yard", 30)
		main.player.place(Vector3(6.4, 0, 1.5), 0.0, Vector2(0.05, -0.14))
		await _shot("gate", 20)
	if _wanted("fight"):
		await _stage(&"night", true)
		main.player.place(Vector3(5.8, 0, -7.4), 0.0, Vector2(0.3, -0.2))
		main.squad.alert()
		await _frames(80)
		main.player.combat._begin(main.player.combat.Weapons.DATA[&"cane"].light[0], 0)
		await _shot("fight1", 14)
		main.player.combat.state = 0
		main.player.combat._begin(main.player.combat.Weapons.DATA[&"bag"].heavy, 0)
		await _shot("fight2", 26)
		main.player.combat.take_hit({"damage": 20.0, "push": 2.0, "from": main.player.position + Vector3.FORWARD})
		await _shot("fight3", 10)
		main.player.combat._dodge(Vector3.LEFT)
		await _shot("dodge", 11)
	if _wanted("counter"):
		await _stage(&"night", true)
		main.player.place(Vector3(5.8, 0, -7.4), 0.0, Vector2(0.3, -0.2))
		main.squad.alert()
		await _until(func(): return main.squad.members.any(func(foe): return foe.threat and foe.clock > 0.08 and not foe.cue))
		await _shot("counter_windup", 1)
		await _until(func(): return main.squad.members.any(func(foe): return foe.cue and foe.time_to_impact() < 0.26))
		await _shot("counter_flash", 1)
		var combat: Node = main.player.combat
		var from: Vector3 = main.player.position - main.player.gienia.global_basis.z
		combat._enter(combat.State.BLOCK)
		combat.take_hit({"damage": 8.0, "push": 2.0, "from": from})
		await _shot("counter_parried", 6)
	if _wanted("throw"):
		await _stage(&"night", true)
		main.player.place(Vector3(2.2, 0, -8.8), 0.32, Vector2(0.75, -0.16))
		main.squad.alert()
		for foe in main.squad.members.slice(1):
			foe.set_physics_process(false)
		var target: Node3D = main.squad.members[0]
		target.global_position = Vector3(1.8, 0, -10.0)
		target.figure.rotation.y = 0.32 + PI
		target._wind_up(0)
		await _until(func(): return target.time_to_impact() < 0.1)
		Input.action_press("block")
		await _until(func(): return main.player.combat.counter > 0.0)
		Input.action_release("block")
		await _shot("throw_offer", 22)
		main.player.combat._grab(target)
		await _shot("throw_lift", 14)
		await _shot("throw_hold", 14)
		await _until(func(): return target.state == target.State.THROWN)
		await _shot("throw_fly", 14)
		await _until(func(): return target.state != target.State.THROWN)
		await _shot("throw_hit", 16)
		await _shot("throw_boxes", 14)
		await _shot("throw_end", 70)
	if _wanted("order"):
		await _stage(&"order")
		await _shot("order", 40)
		main._on_used("counter")
		for i in 7:
			main.hud.advance()
			await _frames(3)
		await _shot("order_talk", 90)
	if _wanted("notebook"):
		await _stage(&"evening", false, {"order": &"full", "money": 30})
		await _shot("evening", 40)
		main._open_notebook()
		await _shot("notebook", 10)
		main._on_menu(&"ferrule")
		await _shot("notebook_bought", 10)
		main._pause(false)
	if _wanted("trial"):
		await _stage(&"dusk", true, {"order": &"full", "ferrule": true})
		main.player.place(Vector3(1.9, 0, -0.6), PI, Vector2(PI - 0.5, -0.2))
		await _shot("trial", 20)
		main._on_used("trial")
		await _shot("trial_open", 40)
	if _wanted("patrol"):
		await _stage(&"patrol", true, {"order": &"discount"})
		await _shot("patrol_yard", 70)
		main.player.place(Vector3(7.0, 0, 8.6), -PI / 2, Vector2(-PI / 2, -0.12))
		await _shot("patrol_grate", 20)
		main.place.open_grate()
		main.player.place(Vector3(10.7, 0, 8.4), 0.0, Vector2(0.0, -0.12))
		await _shot("patrol_alley", 20)
		main.player.place(Vector3(-4.6, 0, -7.4), -0.5, Vector2(-0.7, -0.22))
		main.patrol.guard.global_position = Vector3(-1.0, 0, -10.6)
		Input.action_press("move_forward")
		Input.action_press("walk")
		await _shot("patrol_sneak", 40)
		Input.action_release("move_forward")
		Input.action_release("walk")
		main.player.place(Vector3(7.4, 0, -24.9), -0.9, Vector2(-1.9, -0.1))
		await _shot("patrol_booth", 20)
		main.player.place(Vector3(-1.4, 0, -13.0), PI, Vector2(0.4, -0.2))
		await _shot("patrol_doubt", 24)
	if _wanted("race"):
		await _race()
	if _wanted("plots"):
		await _plots()
	if _wanted("queue"):
		await _queue()
	if _wanted("views"):
		await _views()
	if _wanted("disco"):
		await _disco()
	if _wanted("bazaar"):
		await _bazaar()
	if _wanted("cashier"):
		await _cashier()
	if _wanted("market"):
		await _market()
	if _wanted("closed"):
		await _stage(&"closed", false, {"order": &"full", "ferrule": true, "clue": true})
		await _shot("closed", 60)
	if _wanted("spar"):
		await _stage(&"basement", true)
		main.player.place(Vector3(-2.1, 0.06, -0.5), 0.2, Vector2(0.5, -0.2))
		main._practise()
		await _until(func(): return main.place.dummy.cue and main.place.dummy.time_to_impact() < 0.26)
		await _shot("spar_flash", 1)
	if _wanted("boss"):
		await _stage(&"boss", true)
		await _shot("boss_far", 40)
		main.player.place(Vector3(1.4, 0, -15.6), 0.0, Vector2(0.1, -0.14))
		await _shot("boss_talk", 60)
		main.hud.hush()
		main.mode = &"play"
		main.squad.alert()
		main.boss.prefer_charge()
		for i in 200:
			await _frames(1)
			if main.boss.state == main.boss.State.CHARGE_WINDUP and main.boss.clock > 0.5:
				break
		await _shot("boss_charge", 1)
	if _wanted("end"):
		await _stage(&"epilogue", true)
		await _shot("epilogue", 30)
		main.state.hits = 61
		main.state.counters = 7
		main.state.seconds = 754
		main._finish()
		await _shot("over", 5)
	State.erase()
	DirAccess.remove_absolute(Settings.path)
	quit()


func _wanted(what: String) -> bool:
	return only.is_empty() or what in only


func _stage(stage: StringName, dressed := false, also := {}) -> void:
	var state := State.new()
	state.stage = stage
	if dressed:
		state.outfit = &"tracksuit"
		state.tip = true
	for field in also:
		state.set(field, also[field])
	state.save()
	main._on_menu(&"continue")
	while main.moving:
		await _frames(1)
	await _frames(25)


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _until(ready: Callable) -> void:
	for i in 900:
		if ready.call():
			return
		await process_frame


func _shot(label: String, wait: int) -> void:
	await _frames(wait)
	if not _wanted(label.get_slice("_", 0).rstrip("0123456789")) and not _wanted(label):
		return
	if not RenderingServer.is_render_loop_enabled():
		RenderingServer.force_draw()
	else:
		await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder.path_join(label + ".png"))


## 1971: every line of the story, the run itself and the podium.
func _race() -> void:
	await _stage(&"race", false, {"outfit": &"young", "respect": 65, "money": 40})
	await _until(func(): return main.mode == &"talk")
	for i in main.chapter.Story.RACE.size():
		await _shot("race_story%d" % i, 80)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)
	await _until(func(): return main.chapter.running)
	await _shot("race_start", 1)
	var stadium: Node3D = main.place
	for row in [["race_hop", 19.2, true, 12], ["race_trip", 27.4, false, 14], ["race_bend", 47.0, false, 20], ["race_ditch", 51.7, true, 13], ["race_back", 84.0, false, 20]]:
		var from: float = row[1]
		main.player.place(stadium.at(from, stadium.LANES[stadium.LANE]), stadium.heading(from), Vector2(stadium.heading(from), -0.2))
		for i in 3:
			main.chapter.rivals[i].along = from + 2.0 - i * 1.6
		main.chapter._along = from
		Input.action_press("move_forward")
		Input.action_press("sprint")
		await _frames(8)
		if row[2]:
			main.player.combat._dodge(-main.player.gienia.global_basis.z)
		await _shot(row[0], row[3])
	Input.action_release("move_forward")
	Input.action_release("sprint")
	for rival in main.chapter.rivals:
		rival.along = 60.0
	main.chapter._finish()
	await _until(func(): return main.mode == &"talk")
	for i in main.chapter.Story.RACE_WON.size():
		await _shot("race_won%d" % i, 80)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)
	await _until(func(): return main.menu.page == &"over" and not main.moving)
	await _shot("race_summary", 60)


## The allotments: story, collectors, walker, king, water and the end.
func _plots() -> void:
	await _stage(&"errand", false, {"respect": 90, "money": 95, "falls_before": 0})
	await _shot("plots_shop", 60)
	main._on_used("counter")
	await _shot("plots_halina", 80)
	main.hud._lines.clear()
	await _stage(&"errand", false, {"respect": 90, "money": 95, "honours": ["favour_errand"]})
	main._open_rack(true)
	await _shot("plots_rack", 10)
	main._on_menu(&"resume")
	await _stage(&"plots", true, {"respect": 90, "owned": ["bag", "cane", "beater", "pin", "umbrella"], "weapon": &"beater"})
	await _until(func(): return main.mode == &"talk")
	for i in main.chapter.Story.PLOTS.size():
		await _shot("plots_story%d" % i, 90)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)
	await _frames(20)
	await _shot("plots_start", 10)
	main.player.place(Vector3(0, 0, 7.6), 0.0, Vector2(0.1, -0.2))
	main.chapter.whistle()
	await _frames(24)
	await _shot("plots_walker", 1)
	await _frames(70)
	main.player.combat._begin(main.player.combat.Weapons.DATA[&"beater"].light[0], 0)
	await _shot("plots_fight", 12)
	await _stage(&"king", true, {"respect": 90, "owned": ["bag", "cane", "umbrella"], "weapon": &"umbrella"})
	main.player.place(Vector3(0, 0, -16.6), 0.0, Vector2(0.0, -0.2))
	await _until(func(): return main.mode == &"talk")
	await _shot("plots_king_talk", 60)
	while main.mode == &"talk":
		main.hud.advance()
		await _frames(2)
	var king: Node3D = main.chapter.king
	main.player.combat.enabled = false
	king._until_call = 0.0
	await _until(func(): return king.calling and king.clock > 0.5)
	await _shot("plots_decree", 1)
	await _until(func(): return not king.calling)
	await _shot("plots_lane", 45)
	await _shot("plots_water", 50)
	king._dry = 0.0
	king.wet(Vector3(4, 0, -16))
	await _shot("plots_slip", 30)
	king.health = 1.0
	king.take_hit({"damage": 9.0, "push": 2.0, "from": main.player.position, "heavy": true})
	await _until(func(): return main.mode == &"talk")
	await _shot("plots_beaten", 60)
	while main.mode == &"talk":
		main.hud.advance()
		await _frames(2)
	main.chapter._open_water()
	await _until(func(): return main.mode == &"talk")
	await _shot("plots_end", 110)

## 1981: the story, the first jumpers, a fight and the invitation to the Circle.
func _queue() -> void:
	await _stage(&"queue", false, {"outfit": &"coat", "respect": 125})
	await _until(func(): return main.mode == &"talk")
	for i in main.chapter.Story.QUEUE.size():
		await _shot("queue_story%d" % i, 90)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)
	await _until(func(): return main.squad.members.size() > 0)
	await _shot("queue_first", 50)
	main.player.camera.yaw = PI * 0.75
	await _shot("queue_come", 60)
	var foe: Node3D = main.squad.members[0]
	main.player.place(foe.global_position + Vector3(0.9, 0, -0.9), PI * 0.75, Vector2(PI * 0.75, -0.2))
	main.player.combat._begin(main.player.combat.Weapons.DATA[&"potatoes"].light[0], 0)
	await _shot("queue_fight", 15)
	main.chapter._lost_a_roll(foe)
	main.player.place(Vector3(-0.6, 0, 1.5), 0.0, Vector2(0.0, -0.2))
	await _shot("queue_lost", 25)
	main.chapter.over = true
	main.squad.clear()
	main.chapter._held()
	await _until(func(): return main.mode == &"talk")
	for i in main.chapter.Story.QUEUE_WON.size():
		await _shot("queue_won%d" % i, 80)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)

## Saturday with Mr Czesław, the three ways, the crate, the train and the sisters surprised.
func _market() -> void:
	await _stage(&"saturday", false, {"order": &"full", "money": 133, "clue": true})
	await _shot("market_shop", 60)
	main._on_used("counter")
	await _shot("market_czeslaw", 90)
	for i in 6:
		main.hud.advance()
		await _frames(3)
	await _shot("market_choice", 90)
	main.hud.hush()
	await _stage(&"market", true, {"order": &"discount", "stew": &"crate", "money": 48, "clue": true})
	await _until(func(): return main.mode == &"talk")
	for i in 4:
		await _shot("market_story%d" % i, 70)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)
	await _shot("market_start", 30)
	var guard: Node3D = main.patrol.guard
	main.patrol.set_physics_process(false)
	main.player.place(Vector3(-9.4, 0, 10.6), 0.0, Vector2(0.0, -0.2))
	guard.global_position = Vector3(-8.0, 0, 2.4)
	await _shot("market_corner", 30)
	main.player.place(Vector3(-9.0, 0, 4.0), 0.0, Vector2(-0.8, -0.2))
	guard.global_position = Vector3(-5.4, 0, 2.4)
	Input.action_press("walk")
	Input.action_press("move_forward")
	await _shot("market_sneak", 20)
	Input.action_release("move_forward")
	main.player.place(Vector3(-9.6, 0, 3.6), 0.6, Vector2(0.9, -0.2))
	guard.global_position = Vector3(-10.0, 0, 7.6)
	guard.beat = Callable()
	guard.figure.rotation.y = -0.1
	await _shot("market_crate", 45)
	Input.action_release("walk")
	main.player.place(Vector3(0.6, 0, 12.6), 0.0, Vector2(-0.35, -0.12))
	await _shot("market_lane", 20)
	main.player.place(Vector3(3.0, 0, 8.2), 0.0, Vector2(0.0, -0.12))
	await _shot("market_gate", 4)
	main.player.place(Vector3(10.4, 0, 11.4), -0.6, Vector2(-0.6, -0.14))
	await _shot("market_grate", 20)
	main.place.open_grate()
	main.player.place(Vector3(13.0, 0, 9.4), 0.0, Vector2(0.0, -0.14))
	main.place.train.clock = 13.2
	await _shot("market_warning", 40)
	main.player.place(Vector3(13.0, 0, 7.2), 0.0, Vector2(-0.25, -0.12))
	main.place.train.clock = 15.6
	await _shot("market_train", 24)
	main.place.train.clock = 2.0
	main.player.place(Vector3(13.0, 0, -2.8), 0.0, Vector2(0.5, -0.14))
	await _shot("market_door", 30)
	main.player.place(Vector3(3.0, 0, 5.4), 0.0, Vector2(0.2, -0.2))
	main.squad.alert()
	await _shot("market_alarm", 70)
	for way in ["back", "tracks"]:
		await _stage(&"bazaar", true, {"order": &"full", "way": StringName(way)})
		await _shot("market_%s" % way, 30)
	await _stage(&"bazaar", true, {"order": &"full", "way": &"back"})
	main.player.place(Vector3(-2.6, 0, -7.1), -0.6, Vector2(-0.6, -0.16))
	await _until(func(): return main.mode == &"talk")
	await _shot("market_behind", 60)
	while main.mode == &"talk":
		main.hud.advance()
		await _frames(2)
	await _shot("market_surprised", 10)


## Where each story camera starts and passes halfway: nothing may stand in its way.
func _views() -> void:
	for stage: StringName in [&"race", &"plots", &"queue", &"yard", &"market"]:
		await _stage(stage, true)
		await _until(func(): return main.mode == &"talk")
		main.chapter.set_process(false)
		main.hud.visible = false
		for i in main.place.views.size():
			var view: Array = main.place.views[i]
			for step in 3:
				main._talk_camera.position = view[0].lerp(view[1], step / 2.0)
				main._talk_camera.look_at(view[2])
				await _shot("views_%s_%d%d" % [stage, i, step], 3)
		main.hud.visible = true


## Block B at night: story, strips, a loudspeaker, Sebix, his drop and the silence.
func _disco() -> void:
	await _stage(&"yard", true, {"respect": 125, "owned": ["bag", "cane", "beater", "umbrella"], "weapon": &"beater"})
	await _until(func(): return main.mode == &"talk")
	for i in main.chapter.Story.YARD.size():
		await _shot("disco_story%d" % i, 90)
		main.hud.advance()
		main.hud.advance()
		await _frames(2)
	main.player.place(Vector3(0, 0, 4.0), 0.0, Vector2(0.0, -0.24))
	await _until(func(): return range(5).any(main.place.dancefloor.warned))
	await _shot("disco_warn", 40)
	await _until(func(): return main.place.dancefloor._hot.any(func(hot): return hot > 0.0))
	await _shot("disco_boom", 3)
	var speaker: Node3D = main.place.speakers[0]
	main.player.place(speaker.global_position + Vector3(1.3, 0, 0), PI / 2, Vector2(PI / 2 + 0.5, -0.2))
	main.player.combat._begin(main.player.combat.Weapons.DATA[&"beater"].light[0], 0)
	await _shot("disco_speaker", 12)
	await _stage(&"sebix", true, {"respect": 125, "weapon": &"cane"})
	main.player.place(Vector3(0, 0, -1.4), 0.0, Vector2(0.0, -0.2))
	await _until(func(): return main.mode == &"talk")
	await _shot("disco_talk", 60)
	while main.mode == &"talk":
		main.hud.advance()
		await _frames(2)
	var sebix: Node3D = main.chapter.sebix
	main.player.combat.enabled = false
	await _until(func(): return sebix.threat and sebix.clock > 0.3)
	await _shot("disco_blow", 1)
	sebix._until_drop = 0.0
	await _until(func(): return sebix.calling and sebix.clock > 0.7)
	await _shot("disco_slider", 1)
	await _until(func(): return range(5).any(main.place.dancefloor.warned))
	await _shot("disco_drop", 30)
	sebix.health = 1.0
	sebix.take_hit({"damage": 9.0, "push": 2.0, "from": main.player.position, "heavy": true})
	await _until(func(): return main.mode == &"talk")
	await _shot("disco_beaten", 60)
	main.hud._lines.clear()
	main.hud.film = ""
	main.mode = &"play"
	main.place.lights_out()
	main.chapter.tell(main.chapter.CAPTION, main.chapter.Story.YARD_END, func(_a): pass, [[Vector3(-3.0, 1.6, 3.0), Vector3(-2.4, 2.6, 4.4), Vector3(0, 2.4, -8)]])
	await _shot("disco_end", 100)
	await _stage(&"quiet", false, {"respect": 165, "money": 120, "outfit": &"apron"})
	await _shot("disco_summary", 60)

## The square and every special moment of the duel.
func _bazaar() -> void:
	await _stage(&"bazaar", true, {"order": &"full", "clue": true})
	await _shot("bazaar_start", 30)
	main.player.place(Vector3(0.4, 0, -4.4), 0.0, Vector2(0.0, -0.16))
	await _until(func(): return main.mode == &"talk")
	await _shot("bazaar_talk", 70)
	while main.mode == &"talk":
		main.hud.advance()
		await _frames(2)
	var duet: Node = main.squad
	main.player.combat.enabled = false
	await _until(func(): return duet.danka.threat and duet.danka.clock > 0.45)
	await _shot("bazaar_danka", 1)
	await _until(func(): return duet.baska.threat and duet.baska.clock > 0.35)
	await _shot("bazaar_baska", 1)
	duet.call_bell()
	await _until(func(): return duet.baska.calling and duet.baska.clock > 0.5)
	await _shot("bazaar_bell", 1)
	await _until(func(): return duet.act == duet.Act.TOGETHER and duet._act_clock > 0.75)
	await _shot("bazaar_together", 1)
	await _until(func(): return duet.act == duet.Act.NONE)
	main.player.place(Vector3(6.6, 0, -5.4), 0.6, Vector2(0.9, -0.16))
	await _frames(20)
	await _shot("bazaar_rack", 10)
	main.place.tip_rack(duet, main.player)
	await _shot("bazaar_baskets", 70)
	await _until(func(): return not duet.barrier_up())
	main.player.place(main.place.awning.to_global(Vector3(-0.7, 0, 1.3)), -PI / 2, Vector2(-PI / 2, -0.16))
	await _frames(30)
	main.place.awning.crank(main.player, duet)
	await _shot("bazaar_crank", 40)
	await _until(func(): return main.place.awning.state == main.place.awning.State.DOWN)
	await _shot("bazaar_cloth", 60)
	await _until(func(): return main.place.awning.state == main.place.awning.State.RESTING)
	duet.baska.health = 1.0
	duet.baska.take_hit({"damage": 9.0, "push": 2.0, "from": main.player.position, "heavy": true})
	main.player.combat.enabled = true
	await _shot("bazaar_alone", 40)
	duet.danka.health = 1.0
	duet.danka.take_hit({"damage": 9.0, "push": 2.0, "from": main.player.position, "heavy": true})
	await _until(func(): return main.mode == &"talk")
	await _shot("bazaar_beaten", 60)
	await _stage(&"invoice", false, {"order": &"full", "clue": true})
	await _shot("bazaar_summary", 60)

func _cashier() -> void:
	await _stage(&"market", true, {"order": &"discount", "clue": true})
	while main.mode == &"talk":
		main.hud.advance()
	main.player.place(Vector3(main.place.PHOTO_AT.x, 0, 11.87), 0.0, Vector2(0, -0.17))
	await _shot("cashier_stall", 205)
	main._on_used("photo")
	await _shot("cashier_print", 24)
	main.hud.advance()
	await _shot("cashier_back", 24)
	main.hud.advance()
	await _stage(&"keys", true, {"order": &"discount", "clue": true, "way": &"back", "money": 151, "stew": &"honest",
			"photo": true, "respect": 65, "hits": 47, "counters": 6, "falls": 1})
	await _shot("cashier_square", 155)
	main.player.place(Vector3(-0.55, 0, -9.32), 0.0, Vector2(0, -0.10))
	await _shot("cashier_locked", 22)
	main._on_used("cashier")
	await _shot("cashier_window", 75)
	while not main.hud.evidence.visible and main.hud.talking():
		main.hud.advance()
	await _shot("cashier_invoice", 36)
	main.hud.advance()
	while main.mode == &"talk":
		main.hud.advance()
	await _shot("cashier_end", 68)
	main.menu.open(&"notebook")
	await _shot("cashier_notes", 8)
