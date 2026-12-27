extends "res://tests/mission_test.gd"
## 1981: the queue holds if Gienia works, the paper runs out if she doesn't, and the bag of
## potatoes joins the walker without touching what she carries today.

const Line := preload("res://main/line.gd")


func _run() -> void:
	_sandbox()
	await _open()
	var parts := {"obrona": _defence, "bierna": _stands_by, "klotnia": _quarrel}
	var wanted := OS.get_cmdline_user_args().slice(1)
	for part in parts:
		if wanted.is_empty() or part in wanted:
			await parts[part].call()
	_clean()
	if not failed:
		print("OK: kolejka 1981 ", " ".join(wanted))
	quit(1 if failed else 0)


func _enter(also := {}) -> void:
	var saved := State.new()
	saved.stage = &"queue"
	saved.outfit = &"coat"
	saved.owned = ["bag", "cane", "beater"]
	saved.weapon = &"beater"
	saved.spare = &"cane"
	saved.money = 50
	saved.respect = 125
	for field in also:
		saved.set(field, also[field])
	saved.save()
	await _reload()
	_check(combat.weapon == &"potatoes" and combat.spare == &"bag", "W 1981 siatka i torebka")
	if not also.has("falls"):
		_check(main.hold, "Przed opowieścią Gienia stoi")
		await _talk(0)
	_check(await _wait(200, func(): return main.chapter.wave == 0), "Pierwsza fala")


## Goes for whoever is closest to the door, with the keys a player has.
func _defence() -> void:
	await _enter()
	var chapter: Node = main.chapter
	_key(KEY_Q, true)
	await _ticks(2)
	_key(KEY_Q, false)
	await _ticks(3)
	_check(combat.weapon == &"bag", "Q zamienia siatkę na torebkę")
	await _tap(KEY_Q)
	var held := false
	for i in 60 * 130:
		if chapter.over or main.mode != &"play":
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
	_check(chapter.over and chapter.rolls > 0, "Kolejka obroniona: rolek %d, fala %d" % [chapter.rolls, chapter.wave])
	_check(chapter.stopped + (Line.ROLLS - chapter.rolls) == 15, "Wszyscy policzeni: %d zatrzymanych, %d weszło" % [chapter.stopped, Line.ROLLS - chapter.rolls])
	print("Zatrzymani: %d, rolki: %d, zdrowie: %.0f" % [chapter.stopped, chapter.rolls, combat.health])
	await _talk(0)
	await _arrive("shop")
	_check(main.state.stage == &"paper" and "potatoes" in main.state.owned, "Siatka trafia na chodzik")
	_check(main.state.weapon == &"beater" and main.state.spare == &"cane", "Dzisiejsza broń bez zmian: %s, %s" % [main.state.weapon, main.state.spare])
	_check(main.state.money == 50 + 35 and main.state.respect == 125 + 30, "Nagroda: %d zł, respekt %d" % [main.state.money, main.state.respect])
	await _reload()
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Podsumowanie kolejki")


func _stands_by() -> void:
	await _enter()
	player.place(Vector3(9.8, 0, 9.4), 0.0, Vector2.ZERO)
	_check(await _wait(60 * 90, func(): return main.menu.page == &"fallen" and main.menu.visible), "Papier się kończy, rolek %d" % main.chapter.rolls)
	_check(main.menu.defeat == "PAPIER WYSZEDŁ", "Napis: %s" % main.menu.defeat)
	await _press("Spróbuj jeszcze raz")
	await _arrive("queue")
	_check(main.chapter.rolls == Line.ROLLS, "Od nowa pełny zapas")
	_check(await _wait(200, func(): return main.chapter.wave == 0), "Bez opowieści od początku")


## A blow makes him argue. Left alone he goes back to the door.
func _quarrel() -> void:
	await _enter({"falls": 1})
	_check(await _wait(600, func(): return squad.members.size() > 0), "Pierwszy cwaniak")
	var foe: Node3D = squad.members[0]
	_check(foe.kind == &"cwaniak", "To cwaniak")
	player.place(Vector3(9.8, 0, 9.4), 0.0, Vector2.ZERO)
	await _ticks(20)
	var before: float = foe.global_position.distance_to(foe.door)
	await _ticks(40)
	_check(foe.global_position.distance_to(foe.door) < before - 0.8, "Idzie do drzwi")
	foe.take_hit({"damage": 5.0, "push": 1.0, "from": foe.global_position + Vector3.BACK})
	_check(foe.anger > 3.0, "Kłóci się")
	await _ticks(60)
	_check(foe.anger > 0.0 and foe.global_position.distance_to(foe.door) > 2.0, "Kłótnia ważniejsza od drzwi")
	_check(await _wait(60 * 14, func(): return main.chapter.rolls < Line.ROLLS), "Złość mija i cwaniak wchodzi")
