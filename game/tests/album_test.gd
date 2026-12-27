extends "res://tests/bazaar_test.gd"
## The whole album on one save: the race, the allotments, the queue and the disco, with one
## defeat, a purchase and a restart on the way. Nothing is set by hand after the start.

const Stadium := preload("res://world/stadium.gd")


func _run() -> void:
	_sandbox()
	await _open()
	var saved := State.new()
	saved.stage = &"keys"
	saved.outfit = &"tracksuit"
	saved.money = 20
	saved.rewarded = true
	saved.respect = 70
	saved.honours = ["parsley", "receipt", "bazaar"]
	saved.save()
	await _reload()
	await _album_first()
	await _reload()
	await _album_second()
	_clean()
	if not failed:
		print("OK: cały album na jednym zapisie, %d s gry" % (frames / 60))
	quit(1 if failed else 0)


## From the summary of the market to the water running again.
func _album_first() -> void:
	_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie bazaru")
	var money: int = main.state.money
	var respect: int = main.state.respect
	await _press("Otwórz album Gieni")
	await _arrive("stadium")
	await _talk(0)
	_check(await _wait(400, func(): return main.chapter.running), "Start wyścigu")
	await _race_on(func(_mark): return true)
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie wyścigu")
	_check(main.state.money == money + 40 and main.state.respect == respect + 25, "Po wyścigu: %d zł, respekt %d" % [main.state.money, main.state.respect])

	await _press("Następny dzień")
	await _arrive("shop")
	await _use("counter")
	await _talk(0)
	_check(main.state.respect == respect + 35, "Słoiki za darmo: respekt %d" % main.state.respect)
	await _use("walker")
	var beater: Dictionary = State.Weapons.DATA[&"beater"]
	await _press("Kup: %s   · %d zł" % [beater.name, beater.price])
	await _press(beater.name)
	await _use("door")
	await _arrive("allotment")
	_check(combat.weapon == &"beater", "Trzepaczka w ręce: %s" % combat.weapon)
	await _talk(0)
	await _walk_to(Vector3(0, 0, 6))
	await _win(func(): return main.chapter._wave == 2 and squad.members.size() == 5)
	await _walk_to(Vector3(0, 0, -2))
	await _win(func(): return main.state.stage == &"king")
	await _meet_king()
	combat.health = 1.0
	_check(await _wait(3000, func(): return main.mode == &"fallen"), "Porażka z królem")
	_check(await _wait(200, func(): return main.menu.visible), "Ekran po porażce")
	await _press("Spróbuj jeszcze raz")
	await _arrive("allotment")
	await _meet_king()
	await _win(func(): return main.chapter.king.health <= 0.0)
	await _talk(0)
	await _use("valve")
	_check(main.state.respect == respect + 65, "Bez dodatku za styl po porażce: respekt %d" % main.state.respect)
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie działek")
	print("Po działkach: %d zł, respekt %d, %s" % [main.state.money, main.state.respect, main.state.rank_name()])


func _meet_king() -> void:
	await _wait(120, func(): return main.boss != null)
	await _walk_to(Vector3(0, 0, -17))
	await _talk(0)


## From the queue to the quiet night.
func _album_second() -> void:
	_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie po ponownym uruchomieniu")
	var money: int = main.state.money
	await _press("Następna karta albumu")
	await _arrive("queue")
	await _talk(0)
	await _defend_door()
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie kolejki")
	_check(main.state.money == money + 35 and "potatoes" in main.state.owned, "Po kolejce: %d zł, bronie %s" % [main.state.money, main.state.owned])
	_check(main.state.weapon == &"beater", "Broń z dzisiaj wraca do ręki")

	await _press("Następny dzień")
	await _arrive("shop")
	await _use("counter")
	await _talk(1)
	await _use("walker")
	await _press(State.Weapons.DATA[&"potatoes"].name)
	await _use("door")
	await _arrive("courtyard")
	await _talk(0)
	await _walk_to(Vector3(0, 0, 4.0))
	await _win(func(): return main.chapter._wave == 3)
	for speaker: Node3D in main.place.speakers:
		await _break_down(speaker)
	await _wait(200, func(): return main.boss != null)
	await _walk_to(Vector3(0, 0, -1.6))
	await _talk(0)
	await _win(func(): return main.chapter.sebix.health <= 0.0)
	await _talk(0)
	_check(await _wait(200, func(): return main.state.stage == &"quiet"), "Cisza nocna")
	await _talk(0)
	await _arrive("shop")
	_check(await _wait(400, func(): return main.menu.page == &"over"), "Ostatnie podsumowanie")
	_check(main.state.rank() >= 3, "Ranga na koniec: %s" % main.state.rank_name())
	print("Po albumie: %d zł, respekt %d, %s" % [main.state.money, main.state.respect, main.state.rank_name()])


## Holds W and sprint. Jumps before each obstacle for which `jump` says so.
func _race_on(jump: Callable) -> void:
	var chapter: Node = main.chapter
	_key(KEY_W, true)
	_key(KEY_SHIFT, true)
	var marks: Array = Stadium.HURDLES.duplicate()
	marks.append(Stadium.DITCH.x + 0.4)
	marks.sort()
	for i in 60 * 60:
		if chapter.done or main.mode != &"play":
			break
		if marks and chapter._along > marks[0] - 1.15:
			if jump.call(marks[0]):
				await _tap(KEY_SPACE)
			marks.pop_front()
		await _ticks(1)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_check(chapter.done, "Bieg dobiega końca, %.1f z %.1f m" % [chapter._along, Stadium.FINISH])


## Goes for whoever is closest to the shop, with the keys a player has.
func _defend_door() -> void:
	var held := false
	for i in 60 * 130:
		if main.chapter.over or main.mode != &"play":
			break
		var goal: Node3D = null
		for foe in squad.members:
			if foe.health > 0.0 and (goal == null or foe.global_position.distance_to(main.place.DOOR) < goal.global_position.distance_to(main.place.DOOR)):
				goal = foe
		var to: Vector3 = goal.global_position + goal.velocity * 0.25 if goal else Vector3(-1.5, 0, 0.5)
		var offset: Vector3 = to - player.global_position
		offset.y = 0
		player.camera.yaw = atan2(-offset.x, -offset.z)
		var near := offset.length() < 1.35
		if near == held:
			held = not near
			_key(KEY_W, held)
			_key(KEY_SHIFT, held)
		if goal and near and i % 14 == 0:
			await _click()
		else:
			await _ticks(1)
	_key(KEY_W, false)
	_key(KEY_SHIFT, false)
	_check(main.chapter.over and main.chapter.rolls > 0, "Kolejka obroniona: rolek %d, fala %d" % [main.chapter.rolls, main.chapter.wave])


## Walks to the front of a loudspeaker and hits it until it falls.
func _break_down(speaker: Node3D) -> void:
	var front := speaker.global_position + speaker.global_basis.z * 1.15
	for i in 20:
		if speaker.health <= 0.0:
			return
		combat.health = 100.0
		if player.global_position.distance_to(front) > 0.6:
			await _walk_to(front, 0.4)
		var way := speaker.global_position - player.global_position
		player.camera.yaw = atan2(-way.x, -way.z)
		_key(KEY_W, true)
		await _ticks(4)
		_key(KEY_W, false)
		for j in 6:
			await _click()
			await _ticks(16)
	_check(speaker.health <= 0.0, "Kolumna pada, zostało %.0f" % speaker.health)
