extends "res://tests/bazaar_test.gd"
## Old checkpoints, an interrupted exchange and a keepsake independent of the invoice.


func _run() -> void:
	_sandbox()
	await _open()
	await _old_keys()
	if not failed:
		await _old_album()
	if not failed:
		await _keepsake()
	if not failed:
		_scores()
	_clean()
	quit(1 if failed else 0)


## An abbreviated v1 record without the new fields or the optional clue flag.
func _legacy(where: String) -> void:
	var file := FileAccess.open(State.path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"version": 1, "stage": where, "money": 151,
		"respect": 65, "honours": ["parsley", "receipt", "bazaar"], "outfit": "apron",
		"hits": 100, "counters": 10, "falls": 4, "falls_before": 3}))
	file.close()
	await _reload()


func _old_keys() -> void:
	await _legacy("keys")
	_check(main.place_name == "bazaar" and main.mode == &"play", "Z kluczami Gienia sama podchodzi do kasy")
	if failed:
		return
	_check(main.squad.members.is_empty() and main.place.spots.cashier.enabled, "Bez kolejnego pojedynku")
	await _tap(KEY_ESCAPE)
	await _press("Zeszyt")
	_check(_notes().count("Kopia faktury nr 73") == 1 and "Jutrzenka" not in _notes(), "Przed kasą jest tylko kopia")
	await _tap(KEY_ESCAPE)
	await _tap(KEY_ESCAPE)
	await _use("cashier")
	_check(main.mode == &"talk" and main.hud._speaker == "Kasjerka", "Rozmowa przy okienku")
	await _ticks(60)
	_check(main.place.shutter.scale.y < 0.1, "Dwa zamki i podniesiona roleta")
	for i in 30:
		if main.hud.evidence.visible or main.mode != &"talk":
			break
		await _tap(KEY_E)
	_check(main.hud.evidence.page == &"invoice", "Oryginał do wpięcia")
	_check(main.state.money == 151 and State.read().stage == &"keys", "Przed wpięciem nie ma zwrotu")
	# Quit while holding the paper. We should be able to open the booth again.
	await _reload()
	_check(main.state.stage == &"keys" and main.state.money == 151, "Przerwany odbiór")
	if failed:
		return
	await _use("cashier")
	await _talk(0)
	await _arrive("shop")
	for i in 2:
		await _reload()
		_check(main.state.money == 181 and main.state.respect == 65, "Jeden zwrot po odczycie")
		_check(not main.state.settle_invoice() and main.state.money == 181, "Drugi odbiór odrzucony")
		_check(main.menu.summary[2] == "Celne ciosy: 0     Kontry: 0 (od wczytania)     Upadki: 1", "Dawne ciosy nie obciążają soboty")
		await _press("Zajrzyj do zeszytu")
		_check(_notes().count("faktury nr 73") == 1 and _notes().count("ROD Jutrzenka, działka 17") == 1, "Jeden oryginał z pieczątką")
		_check("Kopia" not in _notes() and "Halinę" in _notes() and not main.menu.photo, "Trop bez zdjęcia")
		await _press("Zamknij zeszyt")
	await _press("Otwórz album Gieni")
	await _arrive("stadium")
	_check(main.state.stage == &"race" and not main.state.partial_stats, "Po kasie rusza album")
	_report("dwa stare klucze, przerwany odbiór, dwa odczyty, jeden zwrot i jeden kwit")


func _old_album() -> void:
	await _legacy("medal")
	_check(main.state.stage == &"medal" and main.state.money == 151, "Otwarty album bez dodatkowej wypłaty")
	var expected: int = 151 + main.state.takings()
	await _press("Następny dzień")
	await _arrive("shop")
	_check(main.state.stage == &"errand" and main.state.money == expected, "Stary album idzie dalej")
	_report("album sprzed S17 zachowuje pieniądze, etap i utarg")


func _keepsake() -> void:
	await _evening({"stew": &"honest", "money": 151})
	await _walk_to(Vector3(1.6, 0, 13.0))
	await _use("photo")
	_check(main.hud.evidence.page == &"photo" and main.place.photo.visible, "Przód zdjęcia na straganie")
	var clock: float = main.place.train.clock
	await _ticks(45)
	await _tap(KEY_E)
	_check(main.hud.evidence.page == &"back" and main.place.train.clock == clock, "Odwrotna strona, czas na przeczytanie")
	_check(not main.state.photo and main.hud._lines.is_empty(), "Bez słów i bez zapisu przed schowaniem")
	await _tap(KEY_E)
	_check(main.state.photo and main.mode == &"play" and not main.place.photo.visible, "Zdjęcie znika z lady")
	await _reload()
	await _look_around()
	_check(not main.place.photo.visible and not main.place.spots.photo.enabled, "Nie ma drugiego zdjęcia")
	await _tap(KEY_ESCAPE)
	await _press("Zeszyt")
	_check(main.menu.photo and _notes().count("Gieni za ostatni wspólny garnek. B.") == 1, "Dedykacja w zeszycie")
	_check(main.state.money == 151 and main.state.stage == &"market", "Zdjęcie nie zmienia rozliczenia")
	_report("zdjęcie, dedykacja i powrót na stragan po wczytaniu")


func _scores() -> void:
	var state := State.new()
	state.stage = &"closed"
	state.hits = 91
	state.counters = 19
	state.falls = 8
	state.next_day()
	state.hits += 17
	state.counters += 3
	state.falls += 2
	state.save()
	state = State.read()
	_check(state.score() == "Celne ciosy: 17     Kontry: 3     Upadki: 2", "Wynik soboty po odczycie")
	_check(not state.settle_invoice(), "Nie ma zwrotu bez kluczy")
	state.stage = &"keys"
	state.clue = false
	_check(not state.settle_invoice(), "Nie ma wymiany bez kopii")
	state.clue = true
	_check(state.settle_invoice(), "Wymiana")
	state.next_day()
	_check(state.score() == "Celne ciosy: 0     Kontry: 0     Upadki: 0", "Czysta karta na stadionie")
	_report("wynik wieczoru, odczyt i następny dzień")
