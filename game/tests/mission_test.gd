extends "res://tests/fight_fixture.gd"
## S05–S08: play the whole mission from the menu with simulated keyboard and mouse.
## Pass "-- 73 tip" to take the shortcut, as learnt from the customer.

const State := preload("res://core/state.gd")
const Settings := preload("res://core/settings.gd")

var main: Node


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var tip := args.size() > 1 and args[1] == "tip"
	_sandbox()
	await _mission(tip)
	_clean()
	if not failed:
		print("OK: cała misja, %s, %d s gry" % ["skrót przez garaże" if tip else "główna brama", frames / 60])
	quit(1 if failed else 0)


## Saves and settings of the test never touch the player's own.
func _sandbox() -> void:
	State.path = "user://test_misja_%d.json" % OS.get_process_id()
	Settings.path = "user://test_misja_%d.cfg" % OS.get_process_id()


func _clean() -> void:
	State.erase()
	DirAccess.remove_absolute(Settings.path)


func _mission(tip: bool) -> void:
	State.erase()
	await _open()
	_check(main.menu.visible and main.mode == &"menu", "Menu na początku")
	_check(not main.menu.can_continue(), "Brak kontynuacji bez zapisu")
	await _press("Nowa gra")
	await _arrive("shop")

	# Morning: serve the customer.
	var parsley: int = main.state.parsley
	var money: int = main.state.money
	await _use("counter")
	await _talk(0 if tip else 1)
	_check(main.state.parsley == parsley - 1 and main.state.money > money, "Pietruszka sprzedana")
	_check(main.state.tip == tip, "Wskazówka o garażach")

	# The Cartel comes in. Reload in the middle: the sale must not repeat.
	money = main.state.money
	await _reload()
	_check(main.state.money == money and main.state.parsley == parsley - 1, "Stan sklepu po odczycie")
	await _talk(0)
	await _use("door")
	await _talk(0)
	_check(main.state.stage == &"basement", "Sklep zamknięty")
	await _use("cellar")
	await _arrive("basement")

	# Going up again must be possible, and leaving in the apron must not.
	await _use("stairs")
	await _arrive("shop")
	await _use("cellar")
	await _arrive("basement")
	await _walk_to(main.place.spots["exit"].global_position)
	await _tap(KEY_E)
	await _talk(0)
	_check(main.place_name == "basement", "W fartuchu na akcję nie wychodzimy")
	await _use("wardrobe")
	_check(await _wait(120, func(): return main.state.outfit == &"tracksuit"), "Czerwony dres")
	await _talk(0)
	var dummy: Node3D = main.place.get_node("Dummy")
	await _walk_to(dummy.global_position, 1.1)
	await _click()
	_check(await _wait(60, func(): return dummy.hits > 0), "Trening na manekinie")
	await _wait(60, func(): return combat.state == combat.State.FREE)
	if tip:
		await _practice(dummy)
	await _use("exit")
	await _arrive("parking")
	_check(main.state.stage == &"night", "Zapis przy wyjściu z piwnicy")

	# After a restart the extortion scene doesn't come back.
	await _reload()
	_check(main.place_name == "parking" and main.state.outfit == &"tracksuit", "Odczyt po zmianie stroju")

	if tip:
		await _use("passage")
		await _walk_to(Vector3(-5.9, 0, -5.5))
		_check(not main.squad.alerted, "Skrót prowadzi za plecy grupy")
	else:
		_check(not main.place.spots["passage"].enabled, "Skrót tylko ze wskazówką")
		await _walk_to(Vector3(6.6, 0, 1.0))
		await _walk_to(Vector3(6.6, 0, -4.5))
	await _win(func(): return main.state.stage == &"boss")
	await _wait(200, func(): return main.mode == &"play")

	await _use("soup")
	_check(combat.health == 100.0, "Rosół przywraca zdrowie")

	# Lose on purpose and retry the duel without repeating the day.
	await _walk_to(main.boss.global_position, 5.0)
	await _talk(0)
	_check(main.boss.awake, "Początek pojedynku")
	combat.health = 1.0
	_check(await _wait(1500, func(): return main.mode == &"fallen"), "Porażka z bossem")
	await _wait(120, func(): return main.menu.visible)
	await _press("Spróbuj jeszcze raz")
	await _arrive("parking")
	_check(main.state.stage == &"boss" and combat.health == 100.0 and main.boss.health == main.boss.max_health, "Ponowienie bossa")
	await _walk_to(main.boss.global_position, 5.0)
	await _talk(0)
	await _win(func(): return main.state.stage == &"return")
	await _talk(0)

	money = main.state.money
	await _use("home")
	await _arrive("shop")
	await _use("counter")
	await _talk(0)
	_check(main.state.stage == &"done" and main.state.money == money + State.REWARD, "Nagroda")
	_check(await _wait(120, func(): return main.mode == &"over"), "Podsumowanie misji")
	await _reload()
	_check(main.state.money == money + State.REWARD, "Nagroda po odczycie nie powiela się")


## Three counters on the sparring dummy finish the lesson.
func _practice(dummy: Node3D) -> void:
	await _use("spar")
	for i in 3:
		_check(await _wait(400, func(): return dummy.cue), "Błysk trenażera")
		await _ticks(15)
		_mouse(MOUSE_BUTTON_RIGHT, true)
		_check(await _wait(60, func(): return combat.counter > 0.0), "Kontra na treningu")
		_mouse(MOUSE_BUTTON_RIGHT, false)
		await _ticks(2)
		await _click()
		await _wait(60, func(): return combat.state == combat.State.FREE)
	_check(dummy.partner == null and main.place.spots["spar"].enabled, "Trening kontry zaliczony")
	_check(combat.health == 100.0, "Trening nie odbiera zdrowia")


func _open() -> void:
	main = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	await _ticks(10)


## Close the program and choose Continue.
func _reload() -> void:
	main.queue_free()
	paused = false
	await _ticks(3)
	await _open()
	_check(main.menu.can_continue(), "Kontynuacja dostępna")
	await _press("Kontynuuj")
	await _wait(180, func(): return main.mode != &"menu" and not main.moving)
	await _ticks(5)
	player = main.player
	combat = player.combat
	squad = main.squad


func _press(label: String) -> void:
	var button: Button = main.menu.button(label)
	_check(button != null and button.is_visible_in_tree(), "Przycisk %s" % label)
	if button:
		button.grab_focus()
		await _tap(KEY_ENTER)
	await _ticks(3)


func _arrive(where: String) -> void:
	_check(await _wait(240, func(): return main.place_name == where and not main.moving), "Miejsce: %s" % where)
	await _ticks(5)
	player = main.player
	combat = player.combat
	squad = main.squad


func _use(spot: String) -> void:
	var node: Node3D = main.place.spots[spot]
	_check(await _wait(120, func(): return node.enabled), "Dostępne: %s" % spot)
	await _walk_to(node.global_position, node.radius * 0.7)
	_check(main.nearby == node, "Podpowiedź przy: %s" % spot)
	await _tap(KEY_E)
	await _ticks(2)


## Step through a conversation and pick this answer if there is a choice.
func _talk(answer: int) -> void:
	_check(await _wait(240, func(): return main.mode == &"talk"), "Rozmowa")
	for i in 400:
		if main.mode != &"talk":
			return
		if main.hud.choices.size() > 0 and main.hud.choice != answer:
			await _tap(KEY_S)
		else:
			await _tap(KEY_E)
		await _ticks(3)
	_check(false, "Rozmowa się nie kończy")


func _walk_to(goal: Vector3, stop := 0.3) -> void:
	var map: RID = player.get_world_3d().navigation_map
	_key(KEY_W, true)
	for i in 1500:
		# Some places end as soon as she walks out of them.
		if main.moving:
			break
		var gap := goal - player.global_position
		gap.y = 0
		if gap.length() < stop or main.mode != &"play":
			break
		var next := goal
		for point in NavigationServer3D.map_get_path(map, player.global_position, goal, true):
			var step := point - player.global_position
			step.y = 0
			if step.length() > 0.4:
				next = point
				break
		var way := next - player.global_position
		player.camera.yaw = atan2(-way.x, -way.z)
		await _ticks(1)
	_key(KEY_W, false)
	if main.moving:
		return
	await _ticks(8)
	if main.moving:
		return
	var left := goal - player.global_position
	left.y = 0
	_check(left.length() < stop + 0.4 or main.mode != &"play", "Dojście do %s, brakuje %.1f m" % [goal, left.length()])


## Fight with a full health bar until this happens. Fair wins are covered by the other tests.
func _win(done: Callable) -> void:
	for i in 40:
		combat.health = 100.0
		if await _fight(300, done):
			return
	_check(false, "Walka bez końca")
