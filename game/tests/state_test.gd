extends SceneTree
## S06, S10: the save survives a restart and a damaged file. Settings persist.

const State := preload("res://core/state.gd")
const Settings := preload("res://core/settings.gd")
const FILE := "user://test_zapis.json"

var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	State.path = FILE
	State.erase()
	_check(State.read() == null, "Brak zapisu na początku")

	var state := State.new()
	var parsley: int = state.parsley
	var money: int = state.money
	state.sell_parsley()
	_check(state.parsley == parsley - 1 and state.money == money + State.PRICE, "Sprzedaż pietruszki")
	state.tip = true
	state.outfit = &"tracksuit"
	state.weapon = &"cane"
	state.health = 63.0
	state.stage = &"night"
	_check(state.save(), "Zapis")

	var copy := State.read()
	_check(copy != null, "Odczyt")
	for field in ["parsley", "money", "tip", "outfit", "weapon", "health", "stage"]:
		_check(copy.get(field) == state.get(field), "Pole %s: %s" % [field, copy.get(field)])
	_check(typeof(copy.stage) == TYPE_STRING_NAME and typeof(copy.money) == TYPE_INT, "Typy po odczycie")

	# The previous good copy survives a damaged file.
	copy.stage = &"boss"
	copy.save()
	_write(FILE, "{ popsute")
	var rescued := State.read()
	_check(rescued != null and rescued.stage == &"night", "Kopia po uszkodzeniu pliku")
	_write(FILE, "[1, 2]")
	_write(FILE + ".bak", "")
	_check(State.read() == null, "Oba pliki uszkodzone")
	_write(FILE, JSON.stringify({"version": 999, "stage": "boss"}))
	_check(State.read() == null, "Zapis z nieznanej wersji")
	_write(FILE, JSON.stringify({"version": State.VERSION, "stage": "nowhere"}))
	_check(State.read() == null, "Nieznany etap misji")

	# The reward is paid once, also after loading the same save again.
	state = State.new()
	money = state.money
	_check(state.pay_reward() and not state.pay_reward(), "Nagroda tylko raz")
	_check(state.money == money + State.REWARD, "Kwota nagrody")
	state.save()
	_check(not State.read().pay_reward(), "Nagroda nie powtarza się po odczycie")

	# A save from before the second case knows nothing about potatoes. It still loads.
	_write(FILE, JSON.stringify({"version": 1, "stage": "done", "parsley": 11, "money": 103, "tip": false, "outfit": "apron",
			"weapon": "bag", "health": 100.0, "soup": true, "rewarded": true, "seconds": 148.0, "hits": 72, "counters": 0, "falls": 3}))
	var old := State.read()
	_check(old != null and old.stage == &"done" and old.money == 103 and old.potatoes == 4 and old.order == &"", "Zapis sprzed drugiej sprawy")
	old.next_day()
	_check(old.second_case() and old.sell_potatoes(false) and not old.sell_potatoes(true), "Jedna partia na zamówienie")
	_check(old.money == 133 and old.potatoes == 3 and not old.trade_ferrule(), "Okucie dopiero po sprzedaży: %d zł" % old.money)
	old.stage = &"evening"
	_check(old.trade_ferrule() and old.money == 123 and old.trade_ferrule() and old.money == 133 and old.trade_ferrule(), "Kupno, zwrot, kupno")
	old.stage = &"dusk"
	_check(not old.trade_ferrule() and old.ferrule and old.money == 123, "Po zamknięciu sklepu bez zwrotu")
	old.save()
	old = State.read()
	_check(old.ferrule and old.money == 123 and old.potatoes == 3 and old.order == &"full" and not old.soles, "Zakupy po odczycie")

	# Saturday's order is settled once. A save from before it knows nothing about it.
	_check(old.stew == &"" and old.way == &"" and not old.card and not old.crate, "Zapis sprzed soboty")
	_check(old.sell_stew(true) and not old.sell_stew(false) and old.money == 151 and old.parsley == 10, "Uczciwy rosół: %d zł" % old.money)
	old.save()
	old = State.read()
	_check(old.card and not old.crate and old.stew == &"honest" and not old.sell_stew(false), "Karta po odczycie")
	old = State.new()
	_check(old.sell_stew(false) and old.crate and not old.card and old.money == 27 + 35, "Większa siatka: %d zł" % old.money)
	old.stage = &"closed"
	old.next_day()
	_check(old.stage == &"saturday" and old.outfit == &"apron", "Po kwicie przychodzi sobota")
	State.erase()
	State.erase()
	_check(State.read() == null and not FileAccess.file_exists(FILE + ".bak"), "Skasowanie zapisu")

	Settings.path = "user://test_ustawienia.cfg"
	DirAccess.remove_absolute(Settings.path)
	Settings.load_file()
	_check(Settings.get_value(&"difficulty") == 1, "Domyślny poziom trudności")
	Settings.set_value(&"music", 0.25)
	Settings.set_value(&"difficulty", 2)
	Settings.set_value(&"sensitivity", 99.0)
	Settings.values = {}
	Settings.load_file()
	_check(is_equal_approx(Settings.get_value(&"music"), 0.25), "Głośność po restarcie")
	_check(Settings.get_value(&"difficulty") == 2, "Trudność po restarcie")
	_check(Settings.get_value(&"sensitivity") <= 3.0, "Zakres czułości")
	_check(Settings.rules().damage > 1.0, "Trudność zmienia obrażenia")
	DirAccess.remove_absolute(Settings.path)
	if not failed:
		print("OK: zapis, kopia zapasowa, nagroda i ustawienia")
	quit(1 if failed else 0)


func _write(file: String, text: String) -> void:
	var handle := FileAccess.open(file, FileAccess.WRITE)
	handle.store_string(text)
	handle.close()


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
