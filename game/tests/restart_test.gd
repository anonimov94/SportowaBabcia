extends SceneTree
## S06, S10: progress and settings survive closing the program. Run it twice, as two
## separate processes: first with "-- zapis", then with "-- odczyt".

const State := preload("res://core/state.gd")
const Settings := preload("res://core/settings.gd")

var failed := false
var main: Node


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


func _run() -> void:
	State.path = "user://test_restart.json"
	Settings.path = "user://test_restart.cfg"
	var writing := "zapis" in OS.get_cmdline_user_args()
	if writing:
		State.erase()
		DirAccess.remove_absolute(Settings.path)
	main = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	await _frames(5)
	if writing:
		_check(not main.menu.can_continue(), "Czysty początek")
		main._on_menu(&"new")
		await _arrive()
		main.state.sell_parsley()
		main.state.tip = true
		main.state.outfit = &"tracksuit"
		main._save(&"night")
		for pair in [[&"difficulty", 2], [&"quality", 0], [&"sensitivity", 2.0], [&"music", 0.0]]:
			Settings.set_value(pair[0], pair[1])
	else:
		_check(main.menu.can_continue(), "Kontynuacja w menu")
		main._on_menu(&"continue")
		await _arrive()
		var state: RefCounted = main.state
		_check(state.parsley == 11 and state.money == 30, "Towar i pieniądze: %d, %d zł" % [state.parsley, state.money])
		_check(state.tip and state.stage == &"night" and main.place_name == "parking", "Wskazówka, pora dnia i miejsce")
		_check(main.squad.attackers == 3 and main.player.combat.parry_window == Settings.DIFFICULTY[2].parry, "Trudność działa")
		_check(root.msaa_3d == Viewport.MSAA_DISABLED and root.scaling_3d_scale < 0.75, "Grafika działa")
		_check(is_equal_approx(main.player.camera.sensitivity, 2.0), "Czułość działa")
		_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Muzyka")), "Muzyka wyłączona")
		State.erase()
		DirAccess.remove_absolute(Settings.path)
	if not failed:
		print("OK: " + ("zapisano grę i ustawienia" if writing else "gra i ustawienia po ponownym uruchomieniu programu"))
	quit(1 if failed else 0)


func _arrive() -> void:
	await _frames(5)
	while main.moving:
		await _frames(1)
	await _frames(20)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
