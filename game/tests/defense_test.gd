extends "res://tests/course_fixture.gd"
## S03: the same blow against no defence, a guard, a dodge and a parry.

const BLOW := {"damage": 20.0, "push": 3.0}

var dummy: Node3D
var combat: Node


func _run() -> void:
	await _setup()
	await _tap(KEY_T)
	dummy = course.get_node("Dummy")
	combat = player.get_node("Combat")

	await _ready_up()
	_check(_blow(Vector3.RIGHT) == &"hit", "Cios bez obrony")
	_check(is_equal_approx(combat.health, 80), "Zdrowie bez obrony %s" % combat.health)
	_check(combat.state == combat.State.STAGGER, "Zachwianie")

	await _ready_up()
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _ticks(30)
	_check(_blow(Vector3.RIGHT) == &"blocked", "Blok")
	_check(combat.health == 100.0 and combat.stamina < 90, "Blok kosztuje wytrzymałość, nie zdrowie")
	await _ticks(2)
	_check(_blow(Vector3.LEFT) == &"hit" and combat.health < 100, "Blok nie chroni pleców")
	_mouse(MOUSE_BUTTON_RIGHT, false)

	await _ready_up()
	var place := player.position
	_key(KEY_S, true)
	_key(KEY_SPACE, true)
	await _ticks(6)
	_check(_blow(Vector3.RIGHT) == &"dodged", "Unik")
	_key(KEY_SPACE, false)
	await _ticks(30)
	_key(KEY_S, false)
	_check(combat.health == 100.0 and combat.stamina < 100, "Unik kosztuje tylko wytrzymałość")
	_check(player.position.distance_to(place) > 1.2, "Odskok")

	# A counter after a well-timed guard lands twice as hard.
	await _ready_up()
	var normal: float = dummy.damage
	await _swing()
	normal = dummy.damage - normal
	await _ready_up()
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _ticks(5)
	_check(_blow(Vector3.RIGHT) == &"parried" and combat.health == 100.0, "Parowanie")
	_mouse(MOUSE_BUTTON_RIGHT, false)
	await _ticks(2)
	var counter: float = dummy.damage
	await _swing()
	_check(is_equal_approx(dummy.damage - counter, normal * 2.0), "Kontra x2")
	if not failed:
		print("OK: brak obrony, blok, unik i kontra")

	await _ready_up()
	combat.stamina = 5.0
	place = player.position
	await _tap(KEY_SPACE)
	_check(combat.state != combat.State.DODGE, "Unik bez wytrzymałości")
	_check(player.position.distance_to(place) < 0.05, "Brak odskoku bez wytrzymałości")
	await _ticks(240)
	_check(combat.stamina == 100.0, "Regeneracja wytrzymałości")
	combat.stamina = 8.0
	_mouse(MOUSE_BUTTON_RIGHT, true)
	await _ticks(30)
	_check(_blow(Vector3.RIGHT) == &"broken" and combat.state == combat.State.STAGGER, "Przełamanie bloku")
	_mouse(MOUSE_BUTTON_RIGHT, false)

	await _ready_up()
	var fallen := [0]
	combat.defeated.connect(func(): fallen[0] += 1)
	combat.health = 15.0
	_blow(Vector3.RIGHT)
	await _ticks(30)
	_blow(Vector3.RIGHT)
	_check(combat.health == 0.0 and combat.state == combat.State.DOWN and fallen[0] == 1, "Porażka zgłoszona raz")
	place = player.position
	_key(KEY_W, true)
	await _ticks(60)
	_key(KEY_W, false)
	_check(player.position.distance_to(place) < 1.0, "Brak ruchu po porażce")
	if not failed:
		print("OK: wyczerpanie, regeneracja, przełamanie bloku i porażka")
	quit(1 if failed else 0)


## The blow comes from this side of Gienia, who faces the dummy on her right (+X).
func _blow(side: Vector3) -> StringName:
	var hit := BLOW.duplicate()
	hit.from = player.position + side
	return player.take_hit(hit)


func _swing() -> void:
	_mouse(MOUSE_BUTTON_LEFT, true)
	await _ticks(2)
	_mouse(MOUSE_BUTTON_LEFT, false)
	await _settle()


func _settle() -> void:
	for i in 240:
		if combat.state == combat.State.FREE:
			return
		await _ticks(1)


func _ready_up() -> void:
	await _settle()
	await _ticks(40)
	player.place(dummy.position + Vector3.LEFT, -PI / 2, Vector2(-PI / 2, -0.2))
	combat.health = 100.0
	combat.stamina = 100.0
	await _ticks(20)
