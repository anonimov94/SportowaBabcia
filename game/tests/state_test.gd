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
