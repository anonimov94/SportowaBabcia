extends "res://main/chapter.gd"
## 1981. Three waves of people who only want to ask. Everyone who gets through the door
## takes one roll from those who have been waiting since four in the morning.

const Actor := preload("res://world/actor.gd")
const CAPTION := "Album Gieni · 1981 · Kolejka po papier"
const ROLLS := 8
## [seconds after the start of the wave, who, which corner]
const WAVES := [
	[[0.0, &"cwaniak", 0], [3.5, &"cwaniak", 2], [7.0, &"spryciarz", 1], [10.0, &"cwaniak", 3]],
	[[0.0, &"spryciarz", 2], [1.5, &"cwaniak", 0], [5.5, &"kierownik", 3], [8.5, &"spryciarz", 1], [11.0, &"cwaniak", 2]],
	[[0.0, &"cwaniak", 1], [1.0, &"cwaniak", 2], [4.5, &"kierownik", 0], [7.5, &"spryciarz", 3], [9.0, &"spryciarz", 2], [12.5, &"kierownik", 1]],
]
const BREAK := 3.5

var rolls := ROLLS
var wave := -1
var stopped := 0
var over := false

var _clock := -BREAK
var _next := 0
var _ladies: Array[Node3D] = []


func enter() -> void:
	Sound.music(&"day")
	hud.memory = true
	hud.hints = true
	main._show_till(false)
	main._goal("1981 · Kolejka pod Społem", "Nie wpuszczaj nikogo bokiem")
	main.menu.defeat = "PAPIER WYSZEDŁ"
	squad.watching = false
	# The bag of potatoes belongs to this story. What she carries today stays on the walker.
	player.combat.weapon = &"potatoes"
	player.combat.spare = &"bag"
	player.gienia.hold(&"potatoes", &"bag")
	player.combat.reset()
	for row in place.LINE:
		_ladies.append(Actor.create(place, row[0], row[1], PI / 2))
	Actor.create(place, &"kierowniczka", Vector3(-1.75, 0, -4.05), PI)
	main.hold = true
	_show_rolls()
	if state.falls > state.falls_before:
		main._later(0.6, _begin.bind(0))
	else:
		main._later(0.4, func(): tell(CAPTION, Story.QUEUE, _begin))


func _begin(_answer: int) -> void:
	main.hold = false
	wave = 0
	squad.alert()
	hud.toast("Zatrzymaj każdego, kto idzie do drzwi. Ziemniaki przewracają.")


func _show_rolls() -> void:
	hud.gauge = ["Papier: zostało %d" % rolls, float(rolls) / ROLLS, GOLD if rolls > 3 else Color("e7253b")]


func _physics_process(delta: float) -> void:
	if wave < 0 or over or main.mode != &"play":
		return
	_clock += delta
	var plan: Array = WAVES[wave]
	while _next < plan.size() and _clock >= plan[_next][0]:
		_send(plan[_next][1], place.CORNERS[plan[_next][2]])
		_next += 1
	if _next == plan.size() and squad._standing() == 0:
		if wave + 1 == WAVES.size():
			_held()
			return
		wave += 1
		_next = 0
		_clock = -BREAK
		hud.bark(["Idą następni! Od strony kiosku!", "Pani Gieniu, teraz całym zakładem!"][wave - 1], "Kolejka")


func _send(kind: StringName, at: Vector3) -> void:
	var foe: Node3D = squad.add(kind, at, atan2(at.x, at.z + 4.0))
	foe.door = place.DOOR
	foe.slipped_in.connect(_lost_a_roll)
	foe.beaten.connect(func(_foe): stopped += 1; bark(&"stop", 0.55))
	foe.rouse()
	hud.popup(at.move_toward(Vector3.ZERO, 1.2) + Vector3.UP * 2.3, "„%s”" % Story.EXCUSES.pick_random(), Color("fff5d9"), 24)


func _lost_a_roll(foe: Node3D) -> void:
	squad.release(foe)
	squad.members.erase(foe)
	foe.remove_from_group("foes")
	foe.queue_free()
	rolls -= 1
	_show_rolls()
	Sound.play(&"bell")
	hud.popup(place.DOOR + Vector3.UP * 2.4, "−1 rolka", Color("e7253b"), 30)
	hud.bark(Story.BARKS[&"slipped"].pick_random(), "Kolejka")
	if rolls <= 0:
		_sold_out()


func _sold_out() -> void:
	over = true
	main.hold = true
	hud.gauge = []
	state.falls += 1
	main.mode = &"fallen"
	Sound.play(&"defeat")
	main._later(1.2, func():
		main.menu.open(&"fallen")
		main._grab_mouse(false))


func _held() -> void:
	over = true
	hud.gauge = []
	Sound.play(&"victory")
	Sound.play(&"cheer")
	hud.popup(player.global_position + Vector3.UP * 2.2, "KOLEJKA STOI!", GOLD, 48)
	main.hold = true
	var jadwiga := Actor.create(place, &"jadwiga", Vector3(1.6, 0, -1.6), PI / 2)
	main._later(1.8, func():
		player.place(Vector3(-0.1, 0, -1.6), -PI / 2, Vector2(PI, -0.2))
		jadwiga.position = Vector3(1.3, 0, -1.6)
		jadwiga._goal = jadwiga.position
		tell(CAPTION, Story.QUEUE_WON, func(_answer):
			if "potatoes" not in state.owned:
				state.owned.append("potatoes")
			state.outfit = &"apron"
			reward(&"queue")
			main._save(&"paper")
			main._go("shop", "start"), [
			[Vector3(-1.3, 1.6, 1.4), Vector3(-0.8, 1.55, 1.2), Vector3(0.7, 1.25, -1.6)],
			[Vector3(2.4, 1.5, 0.7), Vector3(2.0, 1.45, 0.5), Vector3(-0.1, 1.2, -1.6)],
			[Vector3(-1.0, 1.6, 0.8), Vector3(-0.6, 1.55, 0.5), Vector3(1.3, 1.3, -1.6)],
			[Vector3(-4.4, 2.6, 4.0), Vector3(-6.0, 3.6, 6.4), Vector3(1.0, 1.0, -3)]]))
