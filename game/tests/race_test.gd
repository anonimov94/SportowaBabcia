extends "res://tests/mission_test.gd"
## 1971: the race for number 73, played with the keyboard. A clean run wins, a run through
## every hurdle loses and can be repeated, and the prize is paid once.

const Stadium := preload("res://world/stadium.gd")


func _run() -> void:
	_sandbox()
	await _open()
	var parts := {"czysto": _clean_run, "bez": _no_jumps, "trudno": _clean_run.bind(2), "latwo": _sloppy_run}
	var wanted := OS.get_cmdline_user_args().slice(1)
	for part in parts:
		if wanted.is_empty() or part in wanted:
			await parts[part].call()
	_clean()
	if not failed:
		print("OK: wyścig 1971, płotki, rów z wodą, powtórka i nagroda")
	quit(1 if failed else 0)


func _enter_stadium(difficulty := 1) -> void:
	Settings.set_value(&"difficulty", difficulty)
	var saved := State.new()
	saved.stage = &"keys"
	saved.money = 40
	saved.rewarded = true
	saved.save()
	await _reload()
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Podsumowanie bazaru")
	await _press("Otwórz album Gieni")
	await _arrive("stadium")
	_check(main.state.stage == &"race", "Etap wyścigu, jest %s" % main.state.stage)
	await _talk(0)
	_check(main.hold and not main.chapter.running, "Przed startem trzeba czekać")
	_check(await _wait(400, func(): return main.chapter.running), "Start wyścigu")


## Holds W and sprint. Jumps `reach` metres before each obstacle listed in `jump`.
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


func _clean_run(difficulty := 1) -> void:
	await _enter_stadium(difficulty)
	var chapter: Node = main.chapter
	var respect: int = main.state.respect
	var money: int = main.state.money
	await _race_on(func(_mark): return true)
	_check(chapter.tripped == 0 and chapter.clean == 8, "Czyste skoki: %d, potknięcia: %d" % [chapter.clean, chapter.tripped])
	var best: float = chapter.rivals.map(func(rival): return rival.along).max()
	_check(best < Stadium.FINISH, "Gienia pierwsza, rywalka na %.1f m" % best)
	await _talk(0)
	await _arrive("shop")
	_check(main.state.stage == &"medal" and main.state.rush, "Po biegu: %s, pośpiech %s" % [main.state.stage, main.state.rush])
	_check(main.state.respect == respect + 25 and main.state.money == money + 40, "Nagroda: %d respektu, %d zł" % [main.state.respect - respect, main.state.money - money])
	await _reload()
	_check(await _wait(240, func(): return main.menu.page == &"over"), "Podsumowanie wspomnienia")
	_check(main.state.money == money + 40 and main.state.rush, "Po wczytaniu nagroda jest jedna")


func _no_jumps() -> void:
	await _enter_stadium()
	var chapter: Node = main.chapter
	var money: int = main.state.money
	await _race_on(func(_mark): return false)
	_check(chapter.tripped >= 7, "Bez skoków są potknięcia: %d" % chapter.tripped)
	_check(await _wait(300, func(): return main.menu.page == &"fallen" and main.menu.visible), "Przegrany bieg")
	_check(main.menu.defeat == "DRUGIE MIEJSCE TO NIE MIEJSCE", "Napis po przegranej")
	_check(main.state.money == money and not main.state.rush, "Przegrana nic nie daje")
	await _press("Spróbuj jeszcze raz")
	await _arrive("stadium")
	_check(await _wait(500, func(): return main.chapter.running), "Powtórka bez opowieści od początku")
	await _race_on(func(_mark): return true)
	await _talk(0)
	await _arrive("shop")
	_check(main.state.stage == &"medal", "Wygrana za drugim razem")


## On easy she may trip twice and still win.
func _sloppy_run() -> void:
	await _enter_stadium(0)
	await _race_on(func(mark): return mark != Stadium.HURDLES[2] and mark != Stadium.HURDLES[5])
	_check(main.chapter.tripped == 2, "Dwa potknięcia, jest %d" % main.chapter.tripped)
	await _talk(0)
	await _arrive("shop")
	_check(main.state.stage == &"medal", "Na łatwym dwa potknięcia nie odbierają wygranej")
