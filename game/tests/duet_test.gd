extends "res://tests/fight_fixture.gd"
## S15: Danka and Baśka. Every blow can be read without sound, the bell calls a joint attack
## which can be called off, baskets keep them apart and the last one fights on alone.
## Pass "-- 73 dzwonek" or another name from PARTS to run only that part.

const Settings := preload("res://core/settings.gd")
const Tell := preload("res://combat/tell.gd")
const Duet := preload("res://enemies/duet.gd")
const Sister := preload("res://enemies/sister.gd")
const Baskets := preload("res://world/baskets.gd")
## Reach together with the lunge, as promised in docs/KAMPANIA.md.
const REACH := {&"danka": [2.2, 3.0], &"baska": [2.5, 3.5]}
const JOINT_REACH := 3.0
const REFLEX := 0.25
const PARTS := ["ciosy", "dzwonek", "przerwanie", "upadek", "sama", "koszyki", "danka", "baska", "zkoszykami", "garda"]


func _run() -> void:
	await _setup()
	var ground: Node3D = arena.get_child(0)
	squad.queue_free()
	squad = Duet.new()
	arena.add_child(squad)
	squad.prepare(ground, player)
	await _ticks(4)
	combat.parry_window = Settings.DIFFICULTY[1].parry
	var args := OS.get_cmdline_user_args()
	var part := args[1] if args.size() > 1 else ""
	_check(part == "" or part in PARTS, "Nieznana część: " + part)
	for each: String in PARTS:
		if part == "" or part == each:
			match each:
				"ciosy":
					await _every_blow_shows()
				"dzwonek":
					await _bell_calls_both()
				"przerwanie":
					await _bell_can_be_stopped()
				"upadek":
					await _fallen_sister_ends_it()
				"sama":
					await _last_one_never_rings()
				"koszyki":
					await _baskets_part_them()
				"danka":
					await _duels("od Danki", &"danka", false)
				"baska":
					await _duels("od Baśki", &"baska", false)
				"zkoszykami":
					await _duels("z koszykami", &"baska", true)
				"garda":
					await _duels("z samą gardą", &"danka", false, 0.0)
	quit(1 if failed else 0)


func _report(what: String) -> void:
	if not failed:
		print("OK: " + what)


func _meet(gienia := Vector3(0, 0, 4), danka := Vector3(-1.5, 0, -1), baska := Vector3(1.5, 0, -1), awake := true) -> void:
	squad.clear()
	if is_instance_valid(squad.barrier):
		squad.barrier.free()
	await _ticks(2)
	combat.reset()
	player.place(gienia, 0.0, Vector2(0, -0.2))
	squad.watching = awake
	squad.add(&"danka", danka, PI)
	squad.add(&"baska", baska, PI)
	await _ticks(2)
	if awake:
		squad.alert()


## Each blow announces itself on the screen, flashes in time and lands as far as promised.
func _every_blow_shows() -> void:
	for kind: StringName in [&"danka", &"baska"]:
		var blows: Array = Sister.BLOWS[kind] + [Sister.TOGETHER[kind]]
		for i in blows.size():
			var far: float = JOINT_REACH if i == 2 else REACH[kind][i]
			for hits: bool in [true, false]:
				await _meet(Vector3.ZERO, Vector3(9, 0, -9), Vector3(-9, 0, -9), false)
				var foe: CharacterBody3D = squad.danka if kind == &"danka" else squad.baska
				foe.position = Vector3(0, 0, -(far - 0.2 if hits else far + 0.5))
				foe.figure.rotation.y = PI
				foe.awake = true
				await _ticks(2)
				var label := "%s, cios %d" % [kind, i + 1]
				foe.begin(blows[i])
				var shown := 0
				var flash := 0
				while foe.state == foe.State.WINDUP:
					shown += int(foe.tell._mark.visible)
					flash += int(foe.cue)
					await _ticks(1)
				await _wait(30, func(): return foe.state != foe.State.STRIKE)
				_check(shown >= 30 and shown >= (blows[i].windup - 0.05) * 60, "%s: wykrzyknik przez %d klatek" % [label, shown])
				_check(flash >= 22, "%s: błysk %d klatek przed ciosem" % [label, flash])
				_check((combat.health < 100.0) == hits, "%s: zasięg %.1f m, zdrowie %.0f, miał trafić: %s" % [label, far, combat.health, hits])
	_report("sześć ciosów widać na czas, zasięgi zgodne z planem")


## The bell brings Danka to the front and Baśka to the side. Their blows come one after another.
func _bell_calls_both() -> void:
	var done := 0
	var answered := 0
	for i in 5:
		await _meet()
		await _ticks(20)
		squad.call_bell()
		if not await _wait(600, func(): return squad.act == Duet.Act.BELL):
			_check(false, "Dzwonek %d" % i)
			return
		var baska: CharacterBody3D = squad.baska
		var health: float = combat.health
		_check(baska.calling and not baska.threat and baska.signs_visible(), "Podniesiony dzwonek i trzy okręgi")
		var rang := frames
		await _wait(120, func(): return squad.act != Duet.Act.BELL)
		_check(frames - rang >= 52, "Dzwonek trwa %d klatek" % (frames - rang))
		_check(combat.health == health, "Sam dzwonek nie rani")
		if not await _wait(200, func(): return squad.act == Duet.Act.TOGETHER or squad.act == Duet.Act.NONE) or squad.act == Duet.Act.NONE:
			continue
		done += 1
		var front: Vector3 = squad.danka.global_position - player.global_position
		var side: Vector3 = baska.global_position - player.global_position
		_check(front.angle_to(side) > deg_to_rad(50), "Baśka z boku: %.0f°" % rad_to_deg(front.angle_to(side)))
		_check(squad.danka.threat and baska.threat, "Obie zapowiadają wspólny atak")
		combat.reset()
		answered += int(await _answer_both())
	_check(done >= 4, "Wspólne ataki po dzwonku: %d/5" % done)
	_check(answered >= 3, "Obie kontry w jednym ataku przy refleksie %.2f s: %d/%d" % [REFLEX, answered, done])
	_report("dzwonek → wspólny atak %d/5, obie kontry %d" % [done, answered])


## Answers each flash like a person. True if both blows were turned away.
func _answer_both() -> bool:
	var landed := {}
	var parried := [0]
	var count := func(_amount, result): parried[0] += int(result == &"parried")
	combat.hurt.connect(count)
	var seen := 0.0
	var held := {}
	for i in 200:
		var flash := false
		for foe in [squad.danka, squad.baska]:
			flash = flash or (foe.cue and foe.state == foe.State.WINDUP)
			if foe.struck and not landed.has(foe):
				landed[foe] = frames
		seen = seen + 1.0 / 60.0 if flash else 0.0
		_hold(held, MOUSE_BUTTON_RIGHT, seen >= REFLEX)
		if squad.act != Duet.Act.TOGETHER:
			break
		await _ticks(1)
	_hold(held, MOUSE_BUTTON_RIGHT, false)
	combat.hurt.disconnect(count)
	if landed.size() == 2:
		var gap: int = landed[squad.baska] - landed[squad.danka]
		_check(gap >= 20, "Cios po ciosie: %d klatek" % gap)
	return parried[0] == 2


## A hit on Baśka while she rings calls everything off. A person has time to run up to her.
func _bell_can_be_stopped() -> void:
	var stopped := 0
	for i in 6:
		await _meet()
		await _ticks(20)
		squad.call_bell()
		_check(await _wait(600, func(): return squad.act == Duet.Act.BELL), "Dzwonek do przerwania")
		_check(not combat.reeling(), "Baśka nie dzwoni, gdy Gienia nie może ruszyć")
		var off := [0]
		var note := func(): off[0] += 1
		squad.called_off.connect(note)
		var held := {}
		await _ticks(int(REFLEX * 60))
		for step in 60:
			if squad.act != Duet.Act.BELL:
				break
			var offset: Vector3 = squad.baska.global_position - player.global_position
			player.camera.yaw = atan2(-offset.x, -offset.z)
			_hold(held, KEY_SHIFT, offset.length() > 1.8)
			_hold(held, KEY_W, offset.length() > 1.3)
			_hold(held, MOUSE_BUTTON_LEFT, offset.length() < 2.0 and step % 6 < 3)
			await _ticks(1)
		for input in held:
			_hold(held, input, false)
		squad.called_off.disconnect(note)
		if off[0] == 0:
			continue
		stopped += 1
		combat.enabled = false
		for step in 240:
			_check(squad.act == Duet.Act.NONE and not squad.baska.calling, "Po przerwanym dzwonku nie ma wspólnego ataku")
			await _ticks(1)
		combat.enabled = true
	_check(stopped >= 4, "Człowiek zdąży przerwać dzwonek: %d/6" % stopped)
	_report("przerwany dzwonek odwołuje atak, udało się %d/6 razy" % stopped)


## Whenever one of them goes down, the other one gives up the joint attack at once.
func _fallen_sister_ends_it() -> void:
	for when: int in [Duet.Act.BELL, Duet.Act.PLACES, Duet.Act.TOGETHER]:
		for kind: StringName in [&"danka", &"baska"]:
			var caught := false
			for attempt in 4:
				await _meet()
				await _ticks(20)
				squad.call_bell()
				await _wait(900, func(): return squad.act == when)
				if squad.act == when:
					caught = true
					break
			_check(caught, "Etap wspólnego ataku %d" % when)
			var foe: CharacterBody3D = squad.danka if kind == &"danka" else squad.baska
			var other: CharacterBody3D = squad.baska if kind == &"danka" else squad.danka
			foe.health = 1.0
			foe.take_hit({"damage": 50.0, "push": 1.0, "from": player.position, "heavy": true, "counter": true})
			await _ticks(2)
			_check(foe.health <= 0.0 and squad.act == Duet.Act.NONE, "Wspólny atak kończy się z upadkiem: %s, etap %d" % [kind, when])
			_check(other.alone and not other.calling and other.state != other.State.GATHER, "Druga siostra walczy dalej sama")
			_check(other.health == other.max_health, "Ostatnia siostra zachowuje swoje zdrowie")
	_report("powalenie jednej siostry kończy wspólny atak na każdym etapie")


func _last_one_never_rings() -> void:
	for kind: StringName in [&"danka", &"baska"]:
		await _meet()
		var last: CharacterBody3D = squad.danka if kind == &"danka" else squad.baska
		var first: CharacterBody3D = squad.baska if kind == &"danka" else squad.danka
		first.health = 1.0
		first.take_hit({"damage": 50.0, "push": 1.0, "from": player.position, "heavy": true, "counter": true})
		squad.call_bell()
		var blows := 0
		var stumbles := 0
		var before := -1
		for i in 60 * 25:
			combat.health = 100.0
			# Walk away from every blow of Baśka, so she misses.
			_key(KEY_S, last.threat and last.time_to_impact() < 0.3)
			_check(squad.act == Duet.Act.NONE and not last.calling, "Ostatnia siostra nie dzwoni: %s" % kind)
			if last.state != before:
				blows += int(last.state == last.State.STRIKE)
				stumbles += int(last.stumbled and last.state == last.State.STAGGER)
				before = last.state
			await _ticks(1)
		_key(KEY_S, false)
		_check(blows >= 6, "%s sama atakuje dalej: %d" % [kind, blows])
		_check(kind == &"danka" or stumbles >= 1, "Baśka potyka się po chybieniu: %d" % stumbles)
	_report("ostatnia siostra nie dzwoni przez 25 s i walczy dalej")


## Danka has to clear the baskets away, Baśka hops over, Gienia walks through.
func _baskets_part_them() -> void:
	await _meet(Vector3(0, 0, 3), Vector3(0, 0, -1.5), Vector3(1.8, 0, -2.0))
	combat.enabled = false
	Baskets.spill(arena, squad, Vector3(0.6, 0, 3), player.global_position, squad.danka.global_position)
	var start := frames
	var line: Node3D = squad.barrier
	var over := {}
	var hopped := false
	for i in 60 * 9:
		# Stay on the far side, but out of reach of a bag swung across.
		for foe in [squad.danka, squad.baska]:
			if not over.has(foe) and line and is_instance_valid(line) and line.side(foe.global_position) == line.side(player.global_position):
				over[foe] = (frames - start) / 60.0
			_check(foe.health == foe.max_health and not foe.state in [foe.State.STAGGER, foe.State.DOWN], "Koszyki nikogo nie ogłuszają")
		hopped = hopped or squad.baska.figure.position.y > 0.2
		_check(squad.act != Duet.Act.TOGETHER, "Rozdzielone siostry nie atakują razem")
		if over.has(squad.danka):
			break
		await _ticks(1)
	_check(over.has(squad.danka) or not is_instance_valid(line), "Danka w końcu przechodzi")
	var danka_time: float = over.get(squad.danka, (frames - start) / 60.0)
	var baska_time: float = over.get(squad.baska, 99.0)
	_check(danka_time > 4.5 and danka_time < 8.5, "Koszyki zatrzymują Dankę na ok. 5 s: %.1f" % danka_time)
	_check(baska_time < 3.0 and hopped, "Baśka przeskakuje pojedynczy koszyk: %.1f s" % baska_time)

	# Neither walking nor running does the row stop Gienia.
	await _meet(Vector3(0, 0, 3), Vector3(-9, 0, -9), Vector3(9, 0, -9), false)
	Baskets.spill(arena, squad, Vector3(0.6, 0, 3), player.global_position, Vector3(0, 0, -1))
	await _ticks(40)
	player.camera.yaw = 0.0
	_key(KEY_W, true)
	await _ticks(75)
	_key(KEY_W, false)
	_check(player.global_position.z < -0.4, "Gienia przechodzi nad koszykami: z = %.1f" % player.global_position.z)
	combat.enabled = true
	_report("koszyki: Danka %.1f s, Baśka %.1f s, Gienia bez przeszkód" % [danka_time, baska_time])


## Whole duels, played with keys and mouse at human speed. `first` is the one to beat first.
## Who goes for Danka has to hear the bell. Who never lets go of Baśka may keep it quiet.
func _duels(label: String, first: StringName, baskets: bool, reflex := REFLEX) -> void:
	var wins := 0
	var story := []
	var rung := 0
	for i in 4:
		await _meet(Vector3(0, 0, 4), Vector3(-1.5, 0, -2), Vector3(1.5, 0, -2))
		prey = squad.danka if first == &"danka" else squad.baska
		var order := []
		for foe in squad.members:
			foe.beaten.connect(func(who): order.append(who.kind))
		var bells := [0, 0]
		var ring := func(): bells[0] += 1
		var off := func(): bells[1] += 1
		squad.rang.connect(ring)
		squad.called_off.connect(off)
		var start := frames
		var cleared := [0]
		var clear := func(): cleared[0] += 1
		squad.cleared.connect(clear)
		var over := func(): return squad._standing() == 0
		if baskets:
			for push in 2:
				await _fight(60 * 9, over, reflex)
				if combat.health > 0.0 and squad.danka.health > 0.0:
					Baskets.spill(arena, squad, player.global_position, player.global_position, squad.danka.global_position)
		var won := await _fight(60 * 110, over, reflex)
		_check(won or combat.health <= 0.0, "Walka %s bez rozstrzygnięcia" % label)
		await _ticks(20)
		_check(cleared[0] == int(won), "Zwycięstwo zgłoszone raz")
		for link in [[squad.rang, ring], [squad.called_off, off], [squad.cleared, clear]]:
			link[0].disconnect(link[1])
		# A wide swing at one of them may well finish the other.
		wins += int(won and (order[0] == first or baskets))
		rung += bells[0]
		story.append("%s %.0f s, zdrowie %.0f, dzwonki %d, odwołane %d" % ["wygrana" if won else "przegrana", (frames - start) / 60.0, combat.health, bells[0], bells[1]])
	prey = null
	print("%s: %s" % [label, "; ".join(story)])
	_check(wins >= 2, "Walka %s: wygrane w tej kolejności %d/4" % [label, wins])
	_check(first == &"baska" or rung >= 3, "Dzwonek słychać w zwykłej walce: %d w 4 walkach" % rung)
	_report("walka %s, wygrane %d/4" % [label, wins])
