extends SceneTree
## S10: the supplied logo tops the title page and never covers the buttons.

const State := preload("res://core/state.gd")
const Settings := preload("res://core/settings.gd")

var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


func _run() -> void:
	State.path = "user://test_menu_%d.json" % OS.get_process_id()
	Settings.path = "user://test_menu_%d.cfg" % OS.get_process_id()
	# A save adds "Kontynuuj", so this is the longest list.
	State.new().save()
	var main: Node = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var menu: Control = main.menu
	var logo := menu.get_node_or_null("Logo") as TextureRect
	_check(logo != null and logo.texture != null, "Logo w menu")
	if logo:
		for window: Vector2i in [Vector2i(1280, 720), Vector2i(2560, 1080), Vector2i(1024, 768), Vector2i(1050, 450)]:
			root.size = window
			menu.open(&"title")
			await process_frame
			await process_frame
			var area := logo.get_global_rect()
			var page := menu.get_global_rect()
			_check(logo.visible and page.encloses(area), "Logo mieści się w %s: %s w %s" % [window, area, page])
			_check(area.size.y > page.size.y * 0.25, "Logo jest duże w %s: %s" % [window, area.size])
			_check(absf(area.size.aspect() - logo.texture.get_size().aspect()) < 0.01, "Proporcje logo w %s" % window)
			for label in ["Kontynuuj", "Nowa gra", "Wyjście"]:
				var button: Rect2 = menu.button(label).get_global_rect()
				_check(not button.intersects(area) and page.encloses(button), "%s w %s: %s" % [label, window, button])
		menu.open(&"settings")
		_check(not logo.visible, "Ustawienia bez logo")
		menu.go_back()
		_check(logo.visible, "Logo po powrocie")
	State.erase()
	if not failed:
		print("OK: logo i przyciski w czterech rozmiarach okna")
	quit(1 if failed else 0)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
