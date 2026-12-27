extends "res://main/chapter.gd"
## Saturday night at the market. Three ways lead to the square, and an alarm leaves one:
## through the gate, over the guards. What Gienia sold in the morning helps, but no way
## needs it except the one along the tracks.

const Lines := preload("res://main/dialogue.gd")
const Patrol := preload("res://enemies/patrol.gd")
const Actor := preload("res://world/actor.gd")
const Crate := preload("res://world/crate.gd")
const PLACE := "Wieczór · Bazar pod wiaduktem"
## A guard remarks on the crate, then lets it be for a while.
const REMARK := 14.0

var crate: Node3D
var _leaving := false
var _remarked := 0.0


func enter() -> void:
	Sound.music(&"night")
	main._show_till(false)
	hud.hints = true
	state.alarm = false
	state.way = &""
	squad.watching = false
	squad.alarmed.connect(_alarm)
	place.show_soup(not state.soup)
	place.photo.visible = not state.photo
	place.spots.photo.enabled = not state.photo
	place.train.player = player
	place.train.squad = squad
	place.train.swept.connect(_on_swept)
	for guard in place.GUARDS:
		squad.add(guard[0], guard[1], guard[2])
	# The sisters count invoices on the square, in sight of the gate.
	Actor.create(main.world, &"danka", place.DANKA_AT, PI)
	Actor.create(main.world, &"baska", place.BASKA_AT, PI)
	if state.crate:
		crate = Crate.new(player, squad)
		main.world.add_child(crate)
	main._goal(PLACE, "Dostań się na plac przed budką kasjerki")
	if state.falls > state.falls_before:
		_begin(0)
	else:
		tell("Sobota wieczorem · Bazar pod wiaduktem", Lines.MARKET, _begin)


func _begin(_answer: int) -> void:
	main.patrol = Patrol.new(squad, player, place.ROUND, state.soles)
	main.patrol.cover = crate
	main.patrol.noise = func(): return place.train.loud
	main.world.add_child(main.patrol)
	hud.toast("Skrzynka od pana Czesława: stań i trzymaj %s. Latarka zobaczy tylko skrzynkę." % ("LB" if hud.gamepad else "C") if state.crate
			else "Karta pana Czesława otwiera kratę przy torach." if state.card
			else "Okucie laski podważy też kratę przy torach." if state.ferrule
			else "Filc pod trampkami. Idź spokojnie (%s) za plecami patrolu." % ("LB" if hud.gamepad else "C") if state.soles
			else "Brama, luka między straganami albo tory. Patrol słyszy kroki.")


func _physics_process(delta: float) -> void:
	super(delta)
	if _leaving or main.moving or main.mode != &"play":
		return
	_remarked -= delta
	if crate and crate.hiding and main.patrol and _remarked <= 0.0:
		for foe in squad.members:
			if main.patrol.lights(foe) and foe.global_position.distance_to(player.global_position) < 5.0:
				_remarked = REMARK
				hud.bark(Lines.BARKS[&"crate"].pick_random(), foe.data.name)
				break
	var way: StringName = place.way_at(player.global_position)
	if way != &"":
		_enter_square(way)


## The save keeps the way, so a lost fight starts again from the same side.
func _enter_square(way: StringName) -> void:
	_leaving = true
	state.way = way
	player.combat.health = 100.0
	main._save(&"bazaar")
	main._go("bazaar", way)


func _alarm() -> void:
	state.alarm = true
	place.lock()
	squad.prepare(place, player)
	place.spots.grate.enabled = false
	place.spots.photo.enabled = false
	Sound.play(&"shutter", place.GAP_AT, -4)
	main._goal(PLACE, "Alarm! Rozpraw się z ochroną")
	hud.toast("Luka i furtka zatrzaśnięte. Klucz do bramy ma ochrona.")
	main._say_something(&"noticed", 1.0)


func cleared() -> void:
	place.spots.photo.enabled = not state.photo
	place.open_gate()
	squad.prepare(place, player)
	Sound.play(&"gate", place.GATE_AT)
	main._goal(PLACE, "Ochrona miała klucz. Wejdź przez bramę")


func used(spot: String) -> bool:
	if spot == "photo":
		if place.spots.photo.enabled:
			place.spots.photo.enabled = false
			main.mode = &"talk"
			# Looking at the print must not let the patrol spot her or the train hit her.
			main.world.process_mode = Node.PROCESS_MODE_DISABLED
			hud.inspect(&"photo", _pocket_photo)
		return true
	if spot != "grate":
		return false
	if squad.alerted:
		return true
	if not state.card and not state.ferrule:
		main._talk(Lines.RAILS_SHUT)
		return true
	place.spots.grate.enabled = false
	place.open_grate()
	squad.prepare(place, player)
	Sound.play(&"gate", place.GRATE_AT)
	hud.toast("Karta pana Czesława działa. Uważaj na nocny pociąg." if state.card else "Okucie podważa zamek. Uważaj na nocny pociąg.")
	main._goal(PLACE, "Przejdź wzdłuż torów. Dzwonek ostrzega przed pociągiem")
	return true


func _pocket_photo() -> void:
	state.photo = true
	place.photo.hide()
	main.world.process_mode = Node.PROCESS_MODE_PAUSABLE
	main.mode = &"play"
	main._save(&"market")


func _on_swept(who: Node3D) -> void:
	hud.popup(who.global_position + Vector3.UP * 1.9, "ŁUP!", GOLD, 40)
	if who == player:
		hud.bark(Lines.BARKS[&"train"].pick_random())
