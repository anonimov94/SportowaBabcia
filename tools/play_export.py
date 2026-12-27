"""Plays both days, the market and the whole album in a finished build, the way a player gets it.

    python tools/play_export.py build/windows/SportowaBabcia.exe [folder for pictures]

A release build takes no scripts from the command line and holds no tests. So a copy of the
file gets a neighbour: override.cfg, which loads an automatic player from outside. The game
itself stays byte for byte the same. Saves go to a temporary folder, never to the player's own.
The days run in separate processes, like after closing the program.
"""
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TESTS = ["watch", "fight_fixture", "mission_test", "evening_test", "market_test", "bazaar_test", "album_test"]
# The tests are main loops. In a finished build they have to be a node instead.
AS_NODE = '''extends Node
var root: Window:
	get:
		return get_tree().root
var paused: bool:
	get:
		return get_tree().paused
	set(on):
		get_tree().paused = on
var physics_frame: Signal:
	get:
		return get_tree().physics_frame


func get_nodes_in_group(group: StringName) -> Array[Node]:
	return get_tree().get_nodes_in_group(group)


func quit(code := 0) -> void:
	print("KONIEC %d" % code)
	get_tree().quit(code)
'''
PLAYER = '''extends "TESTS/album_test.gd"
## Uses the scene the build has opened by itself, and its usual save files.

const SHOTS := "PICTURES"

var _taken := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.has_feature("web"):
		root.mouse_passthrough = true
	get_tree().physics_frame.connect(func(): _watchdog(0.0))
	_initialize()


func _sandbox() -> void:
	pass


func _clean() -> void:
	pass


func _open() -> void:
	if get_tree().current_scene == null or get_tree().current_scene.is_queued_for_deletion():
		await _ticks(2)
		get_tree().change_scene_to_file("res://main/main.tscn")
	await _wait(300, func(): return get_tree().current_scene != null and get_tree().current_scene.is_node_ready())
	main = get_tree().current_scene
	await _ticks(10)


func _run() -> void:
	_check(not OS.has_feature("editor") and OS.has_feature("template_release"), "To nie jest wersja wydana")
	_check(not ResourceLoader.exists("res://tests/mission_test.gd"), "Testy trafiły do pliku gry")
	var part: String = OS.get_cmdline_user_args()[1]
	match part:
		"dzien1", "dzien1_tip":
			await _mission(part == "dzien1_tip")
			await _wait(200, func(): return main.menu.page == &"over")
			await _picture()
			print("Po pierwszym dniu: %d zł, etap %s" % [main.state.money, main.state.stage])
		"dzien2":
			# The program was closed after the first day. Go on from its save.
			await _open()
			await _press("Kontynuuj")
			_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie po ponownym uruchomieniu")
			var money: int = main.state.money
			await _press("Następny dzień")
			await _arrive("shop")
			player = main.player
			combat = player.combat
			squad = main.squad
			await _use("counter")
			await _talk(0)
			_check(main.state.money == money + 20 and main.state.soles, "Sprzedaż z rabatem")
			await _open_notebook()
			await _picture()
			await _close_notebook()
			await _to_the_yard()
			await _sneak([KEY_C])
			_check(not main.squad.alerted, "Ciche przejście za patrolem")
			await _picture()
			await _take_the_receipt()
			await _picture()
			print("Po drugim dniu: %d zł, etap %s, alarm %s" % [main.state.money, main.state.stage, main.state.alarm])
		"bazar":
			# Again a new process. Saturday in the shop, the tracks, one defeat, both keys and the cashier.
			await _open()
			await _press("Kontynuuj")
			_check(await _wait(400, func(): return main.menu.page == &"over"), "Podsumowanie drugiego dnia")
			await _market(true)
			await _wait(200, func(): return main.menu.page == &"over")
			await _picture()
			print("Po bazarze: %d zł, etap %s, upadki %d" % [main.state.money, main.state.stage, main.state.falls])
		"album1":
			await _open()
			await _press("Kontynuuj")
			await _album_first()
			await _picture()
		"album2":
			await _open()
			await _press("Kontynuuj")
			await _album_second()
			await _picture()
		"warianty":
			await _variants()
		"drogi":
			await _open()
			for way in ["alarm", "patrol", "skrzynka"]:
				if not failed:
					await call("_part_" + way)
		"mysz":
			await _browser_mouse()
	if not failed:
		print("OK: %s, %d s gry" % [part, frames / 60])
	quit(1 if failed else 0)


func _arrive(where: String) -> void:
	await super(where)
	await _wait(60, func(): return main.hud.fade <= 0.0)
	await _picture()


func _challenge() -> void:
	await super()
	await _picture()
	main.squad.rang.connect(_picture)


func _picture() -> void:
	if OS.has_feature("web"):
		# These would cost seconds of start time, so the page cuts them out of the shaders.
		for kind in ["SpotLight3D", "AreaLight3D", "LightmapGI"]:
			_check(root.find_children("*", kind, true, false).is_empty(), "Strona wycina z grafiki %s, a gra go używa" % kind)
	if OS.has_feature("web") and not RenderingServer.is_render_loop_enabled():
		RenderingServer.force_draw()
		if SHOTS:
			_taken += 1
			await _ask("zdjecie %s_%02d" % [OS.get_cmdline_user_args()[1], _taken])
		return
	if SHOTS == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_taken += 1
	if OS.has_feature("web"):
		await _ask("zdjecie %s_%02d" % [OS.get_cmdline_user_args()[1], _taken])
		return
	root.get_texture().get_image().save_png("%s/%s_%02d.png" % [SHOTS, OS.get_cmdline_user_args()[1], _taken])


## Only in a browser: something that has to happen outside the game. See play_web.mjs.
func _ask(what: String) -> void:
	JavaScriptBridge.eval("window.prosba = '%s'" % what)
	await _wait(3600, func(): return JavaScriptBridge.eval("window.prosba") == null)
	await _ticks(20)


func _held() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


## A browser takes the mouse away on Esc without telling the game, and may refuse to give it.
func _browser_mouse() -> void:
	await _open()
	await _ask("klawisz Enter")
	await _wait(600, func(): return main.mode == &"play" and not main.moving)
	_check(_held(), "Mysz należy do gry po wyborze w menu")
	player = main.player
	var yaw: float = player.camera.yaw
	await _ask("ruch 160")
	_check(absf(player.camera.yaw - yaw) > 0.1, "Mysz obraca kamerę")
	await _ask("zwolnij mysz")
	_check(main.menu.visible and main.menu.page == &"pause" and paused, "Esc w przeglądarce włącza pauzę")
	await _picture()
	await _ask("klawisz Enter")
	_check(not paused and _held(), "Powrót z pauzy oddaje mysz grze")
	await _tap(KEY_E)
	await _wait(120, func(): return main.mode == &"talk")
	await _ask("zwolnij mysz")
	_check(main.mode == &"talk" and paused, "Pauza działa też w rozmowie")
	await _ask("zabron mysz")
	await _ask("klawisz Enter")
	_check(not paused and not _held() and main.hud.loose_mouse, "Bez myszy gra działa dalej i mówi, co zrobić")
	await _picture()
	await _ask("pozwol mysz")
	await _ask("klik 640 200")
	_check(_held() and not main.hud.loose_mouse, "Kliknięcie oddaje mysz grze")
'''


def write_player(tests: Path, address: str, pictures: str) -> None:
    """Puts the automatic player into a folder which the game sees at this address."""
    tests.mkdir()
    for name in TESTS:
        code = (ROOT / "game/tests" / f"{name}.gd").read_text(encoding="utf-8")
        code = code.replace("res://tests/", address + "/")
        if name == "fight_fixture":
            assert code.startswith("extends SceneTree\n")
            code = AS_NODE + code.removeprefix("extends SceneTree\n")
            code, count = re.subn(r"func _physics_process\(", "func _watchdog(", code)
            assert count == 1
        if name == "watch":
            code = code.replace("test: SceneTree", "test: Node")
        (tests / f"{name}.gd").write_text(code, encoding="utf-8", newline="\n")
    (tests / "player.gd").write_text(PLAYER.replace("TESTS/", address + "/").replace("PICTURES", pictures), encoding="utf-8", newline="\n")


def prepare(build: Path, folder: Path, pictures: str) -> Path:
    game = folder / build.name
    shutil.copy2(build, game)
    tests = folder / "automat"  # Not "tests": next to the build res:// would find it.
    write_player(tests, tests.as_posix(), pictures)
    # Silent, never focused: somebody may be using this computer.
    (folder / "override.cfg").write_text(
        f'[autoload]\nPlayer="*{tests.as_posix()}/player.gd"\n'
        '[audio]\ndriver/driver="Dummy"\n[display]\nwindow/size/no_focus=true\nwindow/vsync/vsync_mode=0\n', encoding="utf-8")
    return game


def play(game: Path, data: Path, part: str) -> tuple[bool, str]:
    data.mkdir(exist_ok=True)
    log = data / f"{part}.log"
    env = os.environ | {"APPDATA": str(data), "XDG_DATA_HOME": str(data)}
    try:
        display = ["--headless"] if os.environ.get("BABCIA_HEADLESS") == "1" else []
        code = subprocess.run([game, *display, "--fixed-fps", "60", "--log-file", log, "--", "73", part], env=env, cwd=game.parent, timeout=170).returncode
    except subprocess.TimeoutExpired:
        code = "przekroczony czas"
    text = log.read_text(encoding="utf-8", errors="replace") if log.exists() else "brak dziennika"
    lines = [line for line in text.splitlines() if re.match(r"OK|Po |KONIEC|SCRIPT ERROR|ERROR: \D|OpenGL|Godot", line)]
    good = code == 0 and "KONIEC 0" in text and "OK: " in text and "SCRIPT ERROR" not in text
    return good, f"== {part}: kod {code}\n   " + "\n   ".join(lines)


def main() -> None:
    build = Path(sys.argv[1]).resolve()
    pictures = ""
    if len(sys.argv) > 2:
        Path(sys.argv[2]).mkdir(parents=True, exist_ok=True)
        pictures = Path(sys.argv[2]).resolve().as_posix()
    print(f"{build.name}: {build.stat().st_size / 1e6:.0f} MB, sha256 {hashlib.sha256(build.read_bytes()).hexdigest()}")
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as name:
        folder = Path(name).resolve()
        game = prepare(build, folder, pictures)

        def every_day() -> list:
            results = []
            for part in ["dzien1", "dzien2", "bazar", "album1", "album2"]:
                results.append(play(game, folder / "a", part))
                if not results[-1][0]:
                    break
            return results

        with ThreadPoolExecutor(4) as pool:
            jobs = [pool.submit(every_day), pool.submit(lambda: [play(game, folder / "b", "dzien1_tip")]),
                    pool.submit(lambda: [play(game, folder / "c", "warianty")]), pool.submit(lambda: [play(game, folder / "d", "drogi")])]
            results = [result for job in jobs for result in job.result()]
    for _, text in results:
        print(text)
    sys.exit(0 if all(good for good, _ in results) else 1)


if __name__ == "__main__":
    main()
