extends SceneTree
## Frame times during a night fight with three enemies, or in the duel at the market. Run in
## a window, without vsync:
## godot --path game --disable-vsync --script res://tests/perf_probe.gd -- [seconds] [bazar]

const State := preload("res://core/state.gd")

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	# The window must not take the keyboard from whoever is using the computer, or make noise.
	root.unfocusable = true
	root.set_disable_input(true)
	AudioServer.set_bus_mute(0, true)
	State.path = "user://test_perf.json"
	var state := State.new()
	var args := OS.get_cmdline_user_args()
	var market := args.size() > 1 and args[1] == "bazar"
	state.stage = &"bazaar" if market else &"night"
	state.outfit = &"tracksuit"
	state.save()
	var main: Node = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	main._on_menu(&"continue")
	await create_timer(1.5).timeout
	if market:
		main.player.place(Vector3(0.5, 0, -2.4), 0.0, Vector2(0.0, -0.2))
		main._promotion(0)
	else:
		main.player.place(Vector3(5.8, 0, -7.4), 0.0, Vector2(0.3, -0.2))
		main.squad.alert()
	var times: PackedFloat32Array = []
	var last := Time.get_ticks_usec()
	var end := Time.get_ticks_msec() + (int(args[0]) * 1000 if args else 20000)
	while Time.get_ticks_msec() < end:
		await process_frame
		main.player.combat.health = 100.0
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		last = now
	times.sort()
	var total := 0.0
	for time in times:
		total += time
	print("%s, %s, MSAA %d | %d klatek, średnio %.0f FPS, 95. percentyl %.2f ms, najdłuższa %.1f ms" % [
		RenderingServer.get_video_adapter_name(), root.size, root.msaa_3d, times.size(),
		times.size() / (total / 1000.0), times[int(times.size() * 0.95)], times[-1]])
	State.erase()
	quit()
