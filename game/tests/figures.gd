extends SceneTree
## Renders the figures on a plain background, for judging the models by eye.
## godot --path game --script res://tests/figures.gd -- <output folder> [name...]

const Gienia := preload("res://player/visual/gienia.gd")
const Thug := preload("res://enemies/thug.gd")
const Weapons := preload("res://combat/weapons.gd")
const Sister := preload("res://enemies/sister.gd")

var folder: String
var only: PackedStringArray
var stage := Node3D.new()
var camera := Camera3D.new()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.unfocusable = true
	root.set_disable_input(true)
	var args := OS.get_cmdline_user_args()
	folder = args[0]
	only = args.slice(1)
	root.msaa_3d = Viewport.MSAA_4X
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("39456f")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("aab4e0")
	world.environment.ambient_light_energy = 0.4
	root.add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 205, 0)
	sun.light_color = Color("fff0d8")
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	root.add_child(sun)
	root.add_child(stage)
	camera.fov = 26
	root.add_child(camera)
	await _sheet("gienia", [&"front", &"quarter", &"side", &"back"], func(): return _gienia(&"tracksuit"))
	await _sheet("gienia_face", [&"face", &"face_quarter", &"face_back"], func(): return _gienia(&"tracksuit"))
	await _sheet("poses", [&"logo", &"run", &"guard", &"hit"], func(): return _gienia(&"tracksuit"))
	await _sheet("moves_walk", [&"walk1", &"walk2", &"walk3", &"sprint1", &"sprint2"], func(): return _gienia(&"tracksuit"))
	await _sheet("moves_dodge", [&"flip1", &"flip2", &"roll1", &"roll2", &"down"], func(): return _gienia(&"tracksuit"))
	await _sheet("moves_blows", [&"bag1", &"bag2", &"bag3", &"cane1", &"cane2", &"cane3"], func(): return _gienia(&"tracksuit"))
	await _sheet("arsenal", [&"beater4", &"pin3", &"umbrella1", &"umbrella0", &"potatoes1", &"rack"], func(): return _gienia(&"tracksuit"))
	await _sheet("krol", [&"front", &"quarter", &"back", &"face"], func(): return _thug(&"krol"))
	await _sheet("sebix", [&"front", &"quarter", &"back", &"face"], func(): return _thug(&"sebix"))
	for kind in [&"cwaniak", &"spryciarz", &"kierownik"]:
		await _sheet(kind, [&"front", &"face"], func(): return _thug(kind))
	for look in [&"coat", &"kolejka1", &"jadwiga", &"kierowniczka"]:
		await _sheet(look, [&"front", &"face"], func(): return _gienia(look))
	await _sheet("women", [&"front", &"back"], func(): return _gienia(&"apron"))
	await _sheet("halina", [&"front", &"face"], func(): return _gienia(&"halina"))
	for kind: StringName in Sister.BLOWS:
		await _sheet("blows_" + kind, [&"blow1", &"blow2", &"blow3"] + ([&"bell"] if kind == &"baska" else [&"clear"]), func(): return _thug(kind))
	for kind in [&"napastnik", &"ochroniarz", &"biegacz", &"janusz", &"szewc", &"czeslaw", &"danka", &"baska"]:
		await _sheet("gang_" + kind, [&"front", &"quarter", &"back"], func(): return _thug(kind))
	quit()


func _gienia(outfit: StringName) -> Node3D:
	var figure := Gienia.new()
	figure.outfit = outfit
	stage.add_child(figure)
	if outfit == &"tracksuit":
		figure.hold(&"cane")
	else:
		figure.hold(&"")
	return figure


func _thug(kind: StringName) -> Node3D:
	var figure := Thug.new()
	figure.kind = kind
	stage.add_child(figure)
	figure.hold({&"danka": &"tote", &"baska": &"handbell"}.get(kind, &""))
	return figure


## One picture per view, side by side.
func _sheet(label: String, views: Array, make: Callable) -> void:
	if only and label not in only and label.get_slice("_", 0) not in only:
		return
	var width := 640
	root.size = Vector2i(width, 820)
	var sheet := Image.create(width * views.size(), 820, false, Image.FORMAT_RGB8)
	for i in views.size():
		var figure: Node3D = make.call()
		_strike_pose(figure, views[i])
		for frame in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var picture := root.get_texture().get_image()
		picture.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(picture, Rect2i(0, 0, width, 820), Vector2i(width * i, 0))
		figure.free()
	sheet.save_png(folder.path_join(label + ".png"))


func _strike_pose(figure: Node3D, view: StringName) -> void:
	var turn := 0.0
	var reach := 4.6
	var aim := Vector3(0, 0.92, 0)
	for i in 10:
		figure.update_motion(0.0, 0.03)
	match view:
		&"quarter":
			turn = 0.6
		&"side":
			turn = PI / 2
		&"back":
			turn = PI
		&"face", &"face_quarter", &"face_back":
			turn = {&"face": 0.0, &"face_quarter": -0.7, &"face_back": PI - 0.6}[view]
			reach = 1.75
			aim = Vector3(0, 1.5, 0)
		&"logo":
			turn = 0.5
			figure.strike(preload("res://main/main.gd").LOGO_POSE, 1, 1.0)
		&"run":
			turn = -0.9
			for i in 34:
				figure.update_motion(5.5, 0.03)
		&"guard":
			turn = 0.4
			figure.guard(true)
			for i in 12:
				figure.update_motion(0.0, 0.03)
		&"hit":
			turn = PI + 0.5
			figure.hold(&"bag")
			figure.strike(Weapons.DATA[&"bag"].light[0], 1, 0.7)
		&"bell", &"clear":
			turn = 0.4
			reach = 5.6
			figure.strike(Sister.BELL if view == &"bell" else Sister.CLEAR, 1, 0.6)
			figure.update_motion(0.0, 0.01)
	if view == &"rack":
		figure.visible = false
		var walker := preload("res://world/walker.gd").create(figure.get_parent(), Vector3.ZERO, 0.5)
		walker.stock(["bag", "cane", "beater", "pin", "umbrella", "potatoes"], &"", &"")
		figure.tree_exited.connect(walker.queue_free)
		reach = 4.2
		aim = Vector3(0, 0.65, 0)
	var step := int(String(view)[-1])
	match String(view).rstrip("0123456789"):
		"walk", "sprint":
			turn = -PI / 2 + 0.25
			for i in 40 + step * 5:
				figure.update_motion(1.7 if view.begins_with("walk") else 6.0, 0.03)
		"flip", "roll":
			turn = -PI / 2
			figure.flip_back = view.begins_with("flip")
			figure.somersault(0.28 + 0.3 * (step - 1))
			reach = 7.0
			figure.update_motion(0.0, 0.01)
		"down":
			turn = -PI / 2 + 0.4
			figure.fall(1.0)
			reach = 7.0
			figure.update_motion(0.0, 0.01)
		"blow":
			# The end of the wind-up: this is what the player has to recognise.
			turn = 0.4
			reach = 5.6
			figure.strike((Sister.BLOWS[figure.kind] + [Sister.TOGETHER[figure.kind]])[step - 1], 0, 1.0)
			figure.update_motion(0.0, 0.01)
		"bag", "cane", "beater", "pin", "umbrella", "potatoes":
			turn = 0.5
			var kind := StringName(String(view).left(-1))
			figure.hold(kind)
			if step == 0:
				figure.guard(true)
				for i in 12:
					figure.update_motion(0.0, 0.03)
				step = 1
				camera.position = aim + Vector3(sin(turn) * reach, 0.12 * reach, -cos(turn) * reach)
				camera.look_at(aim)
				return
			figure.strike(Weapons.DATA[kind].light[step - 1], 1, 0.55)
			figure.update_motion(0.0, 0.01)
	figure.rotation.y = 0.0
	if view in [&"logo", &"hit"]:
		figure.update_motion(0.0, 0.0)
	camera.position = aim + Vector3(sin(turn) * reach, 0.12 * reach, -cos(turn) * reach)
	camera.look_at(aim)
