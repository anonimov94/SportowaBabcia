extends "res://player/visual/gienia_mesh.gd"
## The Beet Cartel shares Gienia's joints and clothes patterns. Faces and headgear differ.

const BEET := Color("b01f5c")
const HAIR := Color("4a2c1c")
const STUBBLE := Color("c98a62")
const STEEL_TOOL := Color("b9c3cf")
const ORANGE_TOOL := Color("ff902e")
const WHISKERS := Color("c9ccd2")
const FUCHSIA := Color("d42c7c")
const SUN := Color("ffcf33")
const PERM := Color("c2502c")
const BLONDE := Color("f2d27a")

var kind: StringName
var bare_arms := false


func _init(who: StringName) -> void:
	super()
	kind = who
	number = false
	open = false
	bare_wrists = false
	match kind:
		&"napastnik":
			_wear(Color("6b2f8f"), Color("43205f"), Color("d9d2e8"))
			shoe = CREAM
			shoe_line = Color("6b2f8f")
		&"ochroniarz":
			_wear(Color("2f3547"), Color("171b27"), Color("2f3547"))
			girth = 1.1
			shoe = Color("171b27")
			shoe_line = Color("3a4152")
		&"biegacz":
			_wear(Color("1f9e8a"), Color("14685f"), Color("ffd23f"))
			girth = 0.9
			shoe = Color("ffd23f")
			shoe_line = Color("14685f")
		&"janusz":
			_wear(Color("8d95a3"), Color("4c5361"), Color("4c5361"))
			trousers = Color("3d4659")
			bare_arms = true
			girth = 1.16
			shoe = Color("3a2c22")
			shoe_line = Color("6b5240")
		&"szewc":
			# The cobbler doesn't belong to them. He only has the same tailor.
			_wear(Color("7f96a8"), Color("4d6273"), Color("7f96a8"))
			trousers = Color("5a4a3c")
			shoe = Color("6b3f22")
			shoe_line = CREAM
		&"czeslaw":
			# Thirty years on the 73. The uniform stayed.
			_wear(Color("4a6076"), Color("2c3c4f"), Color("4a6076"))
			trousers = Color("2f3a4a")
			girth = 1.04
			shoe = Color("23202a")
			shoe_line = Color("2c3c4f")
		&"krol":
			# A dressing gown worn like ermine.
			_wear(Color("7a2f6f"), Color("f4ead2"), Color("f4ead2"))
			trousers = Color("5f7f4a")
			girth = 1.12
			shoe = Color("2f6b3a")
			shoe_line = Color("ffc93a")
		&"cwaniak":
			_wear(Color("7a5a3e"), Color("50382a"), Color("7a5a3e"))
			trousers = Color("46424c")
			shoe = Color("33261e")
			shoe_line = Color("50382a")
		&"spryciarz":
			_wear(Color("44618a"), Color("2b3f5e"), Color("44618a"))
			trousers = Color("4b4238")
			girth = 0.92
			shoe = Color("33261e")
			shoe_line = Color("2b3f5e")
		&"kierownik":
			_wear(Color("5a5f6b"), Color("383c47"), Color("5a5f6b"))
			trousers = Color("383c47")
			girth = 1.1
			shoe = Color("23202a")
			shoe_line = Color("383c47")
		&"sebix":
			_wear(Color("2a2f7a"), Color("ff3f9a"), Color("45e0ff"))
			trousers = Color("23264f")
			shoe = WHITE
			shoe_line = Color("ff3f9a")
		&"trener":
			_wear(Color("2f6a9a"), Color("1c4568"), CREAM)
			shoe = CREAM
			shoe_line = Color("2f6a9a")
		&"skarbnik":
			_wear(Color("7a7568"), Color("4e4a40"), Color("7a7568"))
			girth = 0.94
			shoe = Color("33261e")
			shoe_line = Color("4e4a40")
		&"danka":
			# The Promocja sisters wear the same tracksuit with the colours swapped.
			_wear(FUCHSIA, FUCHSIA.darkened(0.4), SUN)
			girth = 1.17
			shoe = SUN
			shoe_line = FUCHSIA
		&"baska":
			_wear(SUN, SUN.darkened(0.35), FUCHSIA)
			girth = 0.86
			shoe = FUCHSIA
			shoe_line = SUN
	_begin(kind)


func _sister() -> bool:
	return kind == &"danka" or kind == &"baska"


func _wear(main: Color, dark: Color, line: Color) -> void:
	cloth = main
	trousers = main
	trim = dark
	stripe = line


func jacket(parent: Node3D) -> MeshInstance3D:
	var body := _wide(TORSO)
	var badge := 300.0
	if kind == &"ochroniarz":
		# A high-visibility vest over the bomber jacket.
		_skin(Color("d7f03a"), [[36, 217, 169], [120, 226, 174], [215, 240, 180], [300, 244, 168], [352, 222, 148]].map(func(row): return [row[0], row[1] * girth, row[2] * girth]),
				Vector2(0.08, 0.3), Vector2(TAU - 0.08, TAU - 0.3), 8)
		for y in [84, 196]:
			_stroke(Color("e8ecf2"), body, range(17).map(func(i): return Vector2(TAU * i / 16.0, y)), 17, 7, 0.3)
	elif kind == &"janusz":
		# A quilted waistcoat, a proud belly and a gold chain.
		_ball(cloth, Vector3(0, 330, 0), Vector3(600, 330, 384))
		_ball(cloth, Vector3(0, 120, -58), Vector3(470, 330, 330))
		for y in [60, 130, 200, 270]:
			_stroke(trim, body, range(13).map(func(i): return Vector2(PI * 0.42 + PI * 1.16 * i / 12.0, y)), 6, 1, 0.5)
		for i in 11:
			var angle := PI * i / 10.0
			_ball(GOLD, Vector3(132 * cos(angle), 440 - 150 * sin(angle), -150 - 58 * sin(angle)), Vector3.ONE * 36)
		badge = 226.0
	elif kind == &"szewc":
		# A leather apron with a pocket full of tools.
		_skin(Color("8a5a34"), [[36, 217, 169], [120, 226, 174], [215, 240, 180], [300, 244, 168], [352, 222, 148]].map(func(row): return [row[0], row[1], row[2]]),
				Vector2(-1.1, -0.7), Vector2(1.1, 0.7), 9)
		var pocket := _spot(body, 0.3, 130.0, 20)
		_box(Color("6b4326"), pocket, Vector3(96, 70, 26), 0.05)
		for i in 3:
			_box([STEEL_TOOL, ORANGE_TOOL, CREAM][i], pocket + Vector3(-28 + 28 * i, 46, 0), Vector3(12, 60, 12), 0.1 * (i - 1))
		return super(parent)
	elif kind == &"krol":
		# A round belly, a fur collar and a garden hose for a sash.
		_ball(cloth, Vector3(0, 130, -44), Vector3(462, 350, 330))
		for i in 13:
			var angle := TAU * i / 13.0
			_ball(CREAM, Vector3(176 * cos(angle), 404 + 16 * sin(angle * 3.0), -24 + 128 * sin(angle)), Vector3(100, 74, 90))
			if i % 2:
				_ball(Color("2b2430"), Vector3(188 * cos(angle), 398, -26 + 150 * sin(angle)), Vector3(18, 34, 18))
		_stroke(Color("3f9a4e"), body, range(11).map(func(i): return Vector2(-0.95 + 1.9 * i / 10.0, 350 - 28.0 * i)), 17, 28, 0.9)
		_ball(GOLD, _spot(body, 0.95, 84, 34), Vector3(60, 60, 60))
		return super(parent)
	elif kind == &"sebix":
		# A chain with a vinyl record and an equaliser across the chest.
		for i in 15:
			var angle := PI * i / 14.0
			_ball(GOLD, Vector3(124 * cos(angle), 436 - 186 * sin(angle), -132 - 70 * sin(angle)), Vector3.ONE * 26)
		_ball(Color("15121f"), Vector3(0, 236, -212), Vector3(118, 118, 20))
		_ball(Color("ff3f9a"), Vector3(0, 236, -222), Vector3(40, 40, 14))
		for side: float in [0.0, PI]:
			for i in 7:
				var high: float = [40, 84, 60, 110, 72, 96, 48][i]
				_stroke([Color("45e0ff"), Color("ff3f9a"), Color("ffd23f")][i % 3], body, [Vector2(side - 0.42 + i * 0.14, 80), Vector2(side - 0.42 + i * 0.14, 80 + high * (1.6 if side else 0.7))], 11, 5, 0.5)
		return super(parent)
	elif kind == &"trener":
		# A whistle on a cord.
		_tube(CREAM, [Vector3(-90, 404, -120), Vector3(-40, 300, -186), Vector3(0, 232, -196), Vector3(40, 300, -186), Vector3(90, 404, -120)], 6)
		_ball(STEEL_TOOL, Vector3(0, 214, -200), Vector3(46, 40, 30))
		return super(parent)
	elif kind == &"cwaniak" or kind == &"spryciarz":
		# A winter coat: two rows of buttons and a scarf.
		for y in [96, 178, 260]:
			for side in [-1, 1]:
				_ball(CREAM if kind == &"spryciarz" else Color("3a2a20"), _spot(body, side * 0.24, y, 8), Vector3(26, 26, 14))
		var scarf := Color("b8514a") if kind == &"cwaniak" else Color("d9a54a")
		_tube(scarf, range(13).map(func(i): return Vector3(136 * cos(TAU * i / 12.0), 414 + 10 * sin(TAU * i / 6.0), -14 + 118 * sin(TAU * i / 12.0))), 40, Vector3(0, 414, 0), 0.8, 7, 2)
		_tube(scarf, [Vector3(56, 402, -130), _spot(body, -0.3, 320, 22), _spot(body, -0.28, 214, 24)], [32, 38, 34], Vector3(0, 300, 0), 0.4)
		return super(parent)
	elif kind == &"czeslaw":
		# A shirt, a tie, brass buttons and a conductor's bag on a strap.
		_skin(WHITE, [[250, 238, 170], [300, 236, 162], [352, 210, 142], [400, 160, 124]], Vector2(-0.3, -0.46), Vector2(0.3, 0.46), 7)
		_tube(Color("a3323c"), [_spot(body, 0.0, 398, 14), _spot(body, 0.0, 330, 18), _spot(body, 0.0, 262, 16)], [15, 20, 26], Vector3(0, 300, 0), 0.4)
		for y in [90, 150, 210]:
			for side in [-1, 1]:
				_ball(GOLD, _spot(body, side * 0.2, y, 8), Vector3(24, 24, 14))
		_stroke(Color("6b3f22"), body, range(9).map(func(i): return Vector2(lerpf(-1.3, 1.15, i / 8.0), lerpf(392, 30, i / 8.0))), 14, 14, 0.4)
		_box(Color("7c4a28"), _spot(body, 1.2, 6, 60), Vector3(70, 130, 170))
		_box(GOLD, _spot(body, 1.12, 20, 100), Vector3(16, 26, 40))
		return super(parent)
	elif kind == &"skarbnik" or kind == &"kierownik":
		# A shirt front, a tie and a pen for every occasion.
		_skin(WHITE, [[210, 232, 176], [300, 236, 162], [352, 210, 142], [400, 160, 124]], Vector2(-0.34, -0.5), Vector2(0.34, 0.5), 7)
		_tube(BEET.darkened(0.2), [_spot(body, 0.0, 398, 14), _spot(body, 0.0, 320, 18), _spot(body, 0.0, 226, 16)], [15, 20, 28], Vector3(0, 300, 0), 0.4)
		for i in 3:
			_box([BLUE, RED, GOLD][i], _spot(body, -0.62 - i * 0.08, 300, 14), Vector3(11, 54, 11))
		return super(parent)
	elif _sister():
		# A percent sign on the back and on the chest: everything is on offer.
		for side: float in [0.0, PI]:
			var big := 1.0 if side else 0.55
			var middle: float = 262.0 if side else 290.0
			var off := side - (0.0 if side else 0.45)
			_stroke(stripe, body, range(7).map(func(i): return Vector2(off, middle) + Vector2(0.3, 72) * big * (i / 3.0 - 1.0)), 15 * big, 2, 0.6)
			for end in [-1, 1]:
				_ball(stripe, _spot(body, off + end * -0.26 * big, middle + end * 48 * big, 4), Vector3(66, 66, 30) * big)
		return super(parent)
	# Cartel badge: a beetroot with two leaves.
	var at := _spot(body, -0.42, badge, 16 if kind != &"janusz" else 46)
	_ball(BEET, at, Vector3(82, 76, 40))
	for side in [-1, 1]:
		_ball(Color("4fbf57"), at + Vector3(side * 16, 50, 2), Vector3(24, 54, 22), -side * 0.5)
	return super(parent)


func head(parent: Node3D) -> MeshInstance3D:
	var jaw: float = {&"napastnik": 1.0, &"ochroniarz": 1.13, &"biegacz": 0.9, &"janusz": 1.16, &"krol": 1.08, &"szewc": 1.0, &"danka": 1.1, &"baska": 0.88}.get(kind, 1.0)
	var tone: Color = SKIN if kind != &"janusz" else Color("ee9668")
	var face := FACE.map(func(row): return [row[0], row[1] * (jaw if row[0] < 30 else 1.0), row[2] * (lerpf(1.0, jaw, 0.6) if row[0] < 30 else 1.0), 0, row[4]])
	_skin(tone, face)
	for side in [-1, 1]:
		_ball(tone, Vector3(side * 152, -24, 0), Vector3(46, 86, 58))
	match kind:
		&"napastnik":
			_skin(STUBBLE, face.slice(5, 9), Vector2(-1.5, -1.3), Vector2(1.5, 1.3), 1.5)
			_eyes(-0.34, 0.5)
			_nose(tone, 58, 0.22)
			_tube(Color("5b1a1a"), [Vector3(-46, -112, -146), Vector3(0, -106, -160), Vector3(50, -96, -146)], [4, 9, 4], Vector3(0, -100, 0), 0.6)
			_box(WHITE, Vector3(16, -103, -162), Vector3(18, 12, 10), 0.15)
			# A sticking plaster from the last argument with a grandmother.
			_stroke(CREAM.darkened(0.08), face, [Vector2(0.62, -34), Vector2(0.92, -62)], 17, 0, 0.4)
			_beanie()
		&"ochroniarz":
			_eyes(-0.2, 0.35)
			_nose(tone, 74, 0.0)
			_moustache(HAIR, 92, -112, 30)
			_ball(tone, Vector3(0, -166, -96), Vector3(186, 70, 116))
			_peaked_cap()
			_tube(WHITE, [Vector3(166, -10, 16), Vector3(176, -60, 26), Vector3(150, -110, 40), Vector3(150, -170, 50)], 6)
			_ball(Color("171b27"), Vector3(166, -10, 4), Vector3(40, 54, 42))
		&"biegacz":
			_nose(tone, 50, 0.0)
			_shades()
			_tube(Color("5b1a1a"), [Vector3(-34, -112, -138), Vector3(8, -112, -148), Vector3(48, -92, -134)], [4, 8, 3], Vector3(0, -100, 0), 0.6)
			_cap_backwards()
		&"szewc":
			_eyes(0.16, 0.45)
			_nose(tone, 66, 0.0)
			_moustache(WHISKERS, 84, -106, 34)
			_flat_cap()
		&"czeslaw":
			_eyes(0.12, 0.4)
			_nose(Color("e8926a"), 72, 0.0)
			_moustache(WHISKERS, 102, -106, 38)
			_skin(WHISKERS, [[-40, 158, 160], [20, 162, 166], [60, 160, 164]], Vector2(1.7, 1.5), Vector2(TAU - 1.7, TAU - 1.5), 6)
			_peaked_cap(Color("c8323c"))
		&"janusz":
			_skin(STUBBLE.darkened(0.1), face.slice(6, 9), Vector2(-1.5, -1.3), Vector2(1.5, 1.3), 1.5)
			_eyes(-0.42, 0.35)
			_nose(Color("e07a55"), 80, 0.0)
			_moustache(HAIR, 104, -100, 36)
			for side in [-1, 1]:
				_tube(HAIR, [Vector3(side * 96, -104, -136), Vector3(side * 112, -140, -126), Vector3(side * 104, -178, -112)], [26, 24, 8], Vector3.ZERO, 0.7)
			_box(GOLD, Vector3(18, -128, -166), Vector3(20, 16, 10))
			_mullet()
		&"krol":
			_eyes(-0.2, 0.42)
			_nose(Color("e0805c"), 78, 0.0)
			_moustache(WHISKERS, 118, -100, 34)
			for side in [-1, 1]:
				_tube(WHISKERS, [Vector3(side * 104, -100, -140), Vector3(side * 148, -84, -128), Vector3(side * 162, -44, -116)], [20, 14, 5], Vector3.ZERO, 0.8)
			_ball(WHISKERS, Vector3(0, -182, -112), Vector3(120, 96, 80))
			_pepper_crown()
		&"cwaniak":
			_eyes(-0.1, 0.45)
			_nose(tone, 66, 0.15)
			_moustache(HAIR, 90, -106, 30)
			_flat_cap()
		&"spryciarz":
			_eyes(0.18, 0.2)
			_nose(Color("e0805c"), 58, 0.0)
			_tube(Color("5b1a1a"), [Vector3(-34, -112, -138), Vector3(8, -112, -148), Vector3(48, -92, -134)], [4, 8, 3], Vector3(0, -100, 0), 0.6)
			_ushanka()
		&"kierownik":
			_eyes(-0.25, 0.4)
			_nose(tone, 74, 0.0)
			_moustache(HAIR, 70, -108, 24)
			_ball(tone, Vector3(0, -166, -96), Vector3(176, 64, 110))
			_office_glasses()
			_comb_over()
		&"sebix":
			_nose(tone, 52, 0.0)
			_shades()
			_tube(Color("5b1a1a"), [Vector3(-46, -100, -138), Vector3(0, -118, -152), Vector3(50, -96, -138)], [4, 10, 4], Vector3(0, -100, 0), 0.6)
			_box(HAIR, Vector3(0, -152, -134), Vector3(40, 30, 14))
			_cap_backwards()
			_headphones()
		&"trener":
			_eyes(0.1, 0.25)
			_nose(tone, 70, 0.1)
			_moustache(HAIR, 96, -106, 32)
			_flat_cap()
		&"skarbnik":
			_eyes(-0.18, 0.55)
			_nose(tone, 78, 0.0)
			_moustache(HAIR, 44, -108, 16)
			_office_glasses()
			_comb_over()
		&"danka":
			_eyes(-0.12, 0.2, 15.0)
			_nose(tone, 62, 0.0)
			_lipstick(74)
			_perm()
		&"baska":
			_eyes(0.12, 0.12)
			_nose(tone, 46, 0.0)
			_lipstick(58)
			_ponytail()
	return _joint(parent, "Head", Vector3(0, 618, -18))


## A wide red smile, eye shadow and earrings the size of price tags.
func _lipstick(wide: float) -> void:
	var smile := [Vector3(-wide, -92, -134), Vector3(-wide * 0.4, -112, -154), Vector3(wide * 0.4, -112, -154), Vector3(wide, -92, -134)]
	_tube(BEET.lightened(0.1), smile, [5, 16, 16, 5], Vector3(0, -106, 0), 0.6)
	_tube(WHITE, smile.slice(1, 3).map(func(at): return at + Vector3(0, 1, -6)), [7, 7], Vector3(0, -106, 0), 0.6)
	for side in [-1, 1]:
		_ball(Color("4aa8c9") if kind == &"danka" else FUCHSIA, Vector3(side * 58, 27, -138 - (15 if kind == &"danka" else 0)), Vector3(74, 24, 42), -side * 0.2)
		_tube(GOLD, range(9).map(func(i): return Vector3(side * 168, -112 + 36 * cos(TAU * i / 8.0), -8 + 36 * sin(TAU * i / 8.0))), 7, Vector3(side * 400, -112, 0), 1.0, 6, 2)


## Danka's perm has not moved since 1988.
func _perm() -> void:
	_skin(PERM.darkened(0.3), FACE.map(func(row): return [row[0] + 10, row[1] + 16, row[2] + 18, 0, row[4] + 10]).slice(0, 8), Vector2(0.95, 1.6), Vector2(TAU - 0.95, TAU - 1.6))
	for row in [[206, 60, 5, 0.0, TAU], [170, 128, 9, 0.2, TAU], [112, 176, 12, 0.0, TAU], [48, 192, 9, 1.0, TAU - 1.0], [-20, 192, 8, 1.25, TAU - 1.25], [-84, 176, 7, 1.5, TAU - 1.5]]:
		for i in row[2]:
			var turn: float = lerpf(row[3], row[4], i / float(row[2] if row[4] == TAU else row[2] - 1))
			var at := Vector3(-sin(turn) * row[1], row[0], -cos(turn) * row[1] * 0.98 + 14)
			_ball(PERM if i % 2 else PERM.lightened(0.14), at, Vector3(106, 98, 104))


## Baśka's hair stands up in one fountain and flies behind her.
func _ponytail() -> void:
	var scalp := FACE.map(func(row): return [row[0], row[1] + 12, row[2] + 14, 0, row[4] + 6])
	_skin(BLONDE, scalp.slice(0, 7), Vector2(0.75, 1.6), Vector2(TAU - 0.75, TAU - 1.6))
	_skin(BLONDE, scalp.slice(0, 4), Vector2.ZERO, Vector2(TAU, TAU), 3)
	for i in 11:
		var turn := TAU * i / 11.0
		_stroke(BLONDE.darkened(0.18), scalp, [Vector2(turn, 96), Vector2(turn, 140), Vector2(turn, 172)], [3, 8, 4], 2, 0.5)
	var band := [[62, 160, 164], [70, 170, 176], [98, 166, 172], [106, 154, 160]]
	_skin(FUCHSIA, band)
	_ball(FUCHSIA, Vector3(0, 206, 52), Vector3(92, 60, 92))
	for i in 6:
		var turn := TAU * i / 6.0
		var out := Vector3(sin(turn) * 46, 0, cos(turn) * 40)
		_tube(BLONDE if i % 2 else BLONDE.darkened(0.14), [Vector3(0, 210, 54) + out * 0.3, Vector3(0, 304, 96) + out, Vector3(0, 272, 208) + out * 1.3, Vector3(0, 130, 268) + out * 1.1, Vector3(0, 24, 262) + out * 0.4],
				[22, 40, 44, 34, 5], Vector3(0, 150, 100), 0.7, 7, 4)


## Small eyes under heavy brows. `anger` tilts the brows, `lid` closes the eyes.
func _eyes(anger: float, lid: float, out := 0.0) -> void:
	for side in [-1, 1]:
		_ball(WHITE, Vector3(side * 58, 2, -134 - out), Vector3(66, 54, 38))
		_ball(BLUE, Vector3(side * 52, -2, -152 - out), Vector3(26, 28, 14))
		_ball(BLUSH, Vector3(side * 58, 26 - 14 * lid, -136 - out), Vector3(76, 34, 42), side * anger * 0.5)
		_tube(HAIR, [Vector3(side * 20, 44 + anger * 34, -158 - out), Vector3(side * 62, 52, -156 - out), Vector3(side * 108, 48 - anger * 30, -132 - out)], [10, 14, 6], Vector3.ZERO, 0.7)


func _nose(tone: Color, size: float, bent: float) -> void:
	_tube(tone, [Vector3(0, 20, -150), Vector3(bent * 60, -14, -168), Vector3(0, -44, -176)], [size * 0.24, size * 0.32, size * 0.42], Vector3.ZERO)
	_ball(tone.lerp(BLUSH, 0.5), Vector3(0, -48, -178), Vector3(size, size * 0.78, size * 0.86))


func _moustache(tint: Color, wide: float, y: float, thick: float) -> void:
	for side in [-1, 1]:
		_tube(tint, [Vector3(0, y + 16, -168), Vector3(side * wide * 0.5, y + 8, -166), Vector3(side * wide, y - 12, -138)], [thick * 0.7, thick, 6], Vector3(0, y, 0), 0.7)


func _beanie() -> void:
	_skin(BEET, [[66, 160, 162], [130, 160, 164], [186, 122, 126], [214, 52, 54], [220, 2, 2]])
	var cuff := [[46, 160, 162], [52, 172, 174], [96, 172, 174], [104, 160, 162]]
	_skin(BEET.darkened(0.3), cuff)
	for i in 20:
		_stroke(BEET.darkened(0.5), cuff, [Vector2(TAU * i / 20.0, 56), Vector2(TAU * i / 20.0, 92)], 4, 0, 0.6)
	_ball(CREAM, Vector3(0, 236, 0), Vector3(88, 84, 88))


## A visor is a strip that leaves the cap at this angle, with a rim and an underside.
func _visor(tint: Color, turned: float) -> void:
	var strip := [[74, 156, 158, 0, 0], [66, 166, 202, 0, 0], [50, 158, 246, 0, 0]]
	var lay := Transform3D(Basis(Vector3.UP, turned), Vector3.ZERO)
	_skin(tint, strip, Vector2(-1.05, -0.86), Vector2(1.05, 0.86), 0, lay)
	_skin(tint.darkened(0.4), strip, Vector2(-1.05, -0.86), Vector2(1.05, 0.86), -4, lay, true)
	_tube(tint, range(9).map(func(i): return lay * _spot(strip, lerpf(-0.86, 0.86, i / 8.0), 51)), 7, Vector3(0, 400, 0), 0.8, 6, 2)


func _peaked_cap(badge := BEET) -> void:
	_skin(trim, [[58, 156, 158], [62, 163, 166], [104, 163, 166], [110, 156, 158]])
	_skin(cloth, [[100, 158, 160], [140, 186, 190], [166, 184, 188], [186, 130, 134], [192, 2, 2]])
	_visor(trim, 0.0)
	_stroke(GOLD, [[80, 164, 167], [90, 164, 167]], range(9).map(func(i): return Vector2(lerpf(-1.1, 1.1, i / 8.0), 84)), 6, 0, 0.7)
	_ball(GOLD, Vector3(0, 134, -188), Vector3(62, 56, 26))
	_ball(badge, Vector3(0, 132, -200), Vector3(28, 28, 14))


## A tweed cap, pulled down to the ears. Grey hair shows at the back.
func _flat_cap() -> void:
	var tweed := Color("6d6250")
	_skin(WHISKERS, [[-40, 158, 160], [20, 162, 166], [60, 160, 164]], Vector2(1.7, 1.5), Vector2(TAU - 1.7, TAU - 1.5), 6)
	_skin(tweed, [[56, 160, 164], [66, 172, 182], [116, 184, 198], [166, 170, 184], [200, 112, 124], [212, 2, 2]])
	_visor(tweed.darkened(0.12), 0.0)
	_ball(tweed.darkened(0.2), Vector3(0, 211, 0), Vector3(34, 16, 34))


func _cap_backwards() -> void:
	_skin(stripe, [[56, 156, 158], [66, 162, 165], [130, 158, 162], [180, 116, 120], [204, 40, 42], [208, 2, 2]])
	_visor(stripe.darkened(0.12), PI)
	for i in 6:
		_stroke(stripe.darkened(0.3), [[60, 162, 165], [130, 158, 162], [180, 116, 120], [206, 30, 32]], [Vector2(TAU * i / 6.0, 70), Vector2(TAU * i / 6.0, 140), Vector2(TAU * i / 6.0, 196)], 3, 1, 0.6)
	_ball(stripe.darkened(0.2), Vector3(0, 208, 0), Vector3(26, 14, 26))


## Wraparound sports glasses with a sunset in the glass.
func _shades() -> void:
	var lens := PackedVector2Array([Vector2(-150, 26), Vector2(-60, 34), Vector2(0, 26), Vector2(60, 34), Vector2(150, 26), Vector2(140, -14),
			Vector2(84, -34), Vector2(30, -24), Vector2(0, -2), Vector2(-30, -24), Vector2(-84, -34), Vector2(-140, -14)])
	_plate(BLUE, lens, _bend, 18)
	var glass := PackedVector2Array()
	for point in lens:
		glass.append(point * Vector2(0.9, 0.7) + Vector2(0, 2))
	_plate(Color("ff8a2c"), glass, func(point): return _bend(point) - 5, 8)
	_plate(Color("ffd98a"), PackedVector2Array([Vector2(44, 22), Vector2(66, 22), Vector2(46, -16), Vector2(28, -14)]), func(point): return _bend(point) - 8, 4)
	for side in [-1, 1]:
		_tube(BLUE, [Vector3(side * 142, 10, -122), Vector3(side * 162, 8, -60), Vector3(side * 158, 0, 10)], 9, Vector3.ZERO)


func _headphones() -> void:
	_tube(Color("ff3f9a"), range(13).map(func(i): return Vector3(192 * cos(PI * i / 12.0), 20 + 214 * sin(PI * i / 12.0), 6)), 19, Vector3(0, 20, 0), 0.7)
	for side in [-1, 1]:
		_ball(Color("15121f"), Vector3(side * 188, -14, 4), Vector3(74, 140, 132))
		_ball(Color("45e0ff"), Vector3(side * 218, -14, 4), Vector3(30, 84, 80))


## A fur hat with the flaps down. It has seen every queue since 1974.
func _ushanka() -> void:
	var fur := Color("6e4f38")
	_ball(fur.darkened(0.2), Vector3(0, 132, 6), Vector3(330, 210, 320))
	for i in 9:
		var angle := PI * (0.06 + 0.88 * i / 8.0)
		_ball(fur, Vector3(142 * cos(angle), 108, -140 * sin(angle)), Vector3(84, 104, 74))
	for side in [-1, 1]:
		_ball(fur, Vector3(side * 164, 0, 8), Vector3(56, 210, 124))


## Red and yellow peppers on a wire ring. Leczo in waiting.
func _pepper_crown() -> void:
	_tube(Color("8a9a4a"), range(17).map(func(i): return Vector3(158 * cos(TAU * i / 16.0), 124, 150 * sin(TAU * i / 16.0))), 17, Vector3(0, 124, 0), 1.0, 6, 2)
	for i in 9:
		var angle := TAU * i / 9.0
		var tint: Color = [RED, Color("ffc93a"), Color("4fae4a")][i % 3]
		var out := Vector3(cos(angle), 0, sin(angle))
		_ball(tint, out * 154 + Vector3(0, 178, 0), Vector3(86, 118, 86))
		_ball(tint, out * 162 + Vector3(0, 236, 0), Vector3(48, 66, 48))
		_tube(Color("5d8a3a"), [out * 154 + Vector3(0, 120, 0), out * 150 + Vector3(0, 96, 0)], [14, 9])


func _office_glasses() -> void:
	for side in [-1, 1]:
		_tube(BLUE, range(13).map(func(i): return Vector3(side * 62 + 48 * cos(TAU * i / 12.0), 2 + 40 * sin(TAU * i / 12.0), -172)), 7, Vector3(0, 0, 9000), 1.0, 6, 2)
		_tube(BLUE, [Vector3(side * 110, 6, -166), Vector3(side * 158, 6, -80), Vector3(side * 158, 0, 0)], 6, Vector3.ZERO)
	_tube(BLUE, [Vector3(-16, 8, -176), Vector3(0, 14, -180), Vector3(16, 8, -176)], 6)


## Seven hairs, each with its own duty.
func _comb_over() -> void:
	var scalp := FACE.map(func(row): return [row[0], row[1] + 11, row[2] + 13, 0, row[4] + 6])
	_skin(HAIR, scalp.slice(3, 8), Vector2(1.7, 1.45), Vector2(TAU - 1.7, TAU - 1.45))
	for i in 7:
		_tube(HAIR, [Vector3(-150, 92, 30 - i * 18), Vector3(-70, 172, 10 - i * 22), Vector3(30, 192, 0 - i * 20), Vector3(128, 124, 10 - i * 12)], [5, 6, 6, 3], Vector3.ZERO, 0.7, 6, 3)


## Bald on top, all business. Long at the back.
func _mullet() -> void:
	var scalp := FACE.map(func(row): return [row[0], row[1] + 12, row[2] + 14, 0, row[4] + 6])
	_skin(HAIR, scalp.slice(2, 8), Vector2(2.0, 1.45), Vector2(TAU - 2.0, TAU - 1.45))
	for i in 7:
		var angle := lerpf(1.9, TAU - 1.9, i / 6.0)
		_stroke(HAIR if i % 2 else HAIR.lightened(0.12), scalp, [Vector2(angle, 84), Vector2(angle, 10), Vector2(angle, -90), Vector2(lerpf(angle, PI, 0.2), -150)], [12, 30, 34, 14], 4, 0.6)
	for i in 5:
		var x := lerpf(-104, 104, i / 4.0)
		_tube(HAIR if i % 2 else HAIR.lightened(0.12), [Vector3(x, -90, 128), Vector3(x * 1.05, -170, 150), Vector3(x * 1.1, -236, 176)], [30, 32, 6], Vector3(0, -150, -100), 0.6)
	_ball(Color("fbc09a"), Vector3(-46, 156, -56), Vector3(64, 26, 44), 0.5)


func arm(parent: Node3D, side: int) -> MeshInstance3D:
	if not bare_arms:
		return super(parent, side)
	var shirt := cloth
	var cuffs := trim
	var line := stripe
	cloth = Color("ee9668")
	trim = GOLD
	stripe = cloth
	var limb := super(parent, side)
	cloth = shirt
	trim = cuffs
	stripe = line
	return limb


func weapons(parent: Node3D) -> Dictionary:
	match kind:
		&"krol":
			_rake()
			return {&"rake": _joint(parent, "Rake")}
		&"sebix":
			_mic()
			return {&"mic": _joint(parent, "Mic")}
		&"danka":
			_tote()
			return {&"tote": _joint(parent, "Tote")}
		&"baska":
			_handbell()
			return {&"handbell": _joint(parent, "Handbell")}
	return {}


func _mic() -> void:
	_tube(Color("23202f"), [Vector3(0, 60, 0), Vector3(0, -60, 0), Vector3(0, -190, 0)], [19, 23, 29])
	_ball(STEEL_TOOL, Vector3(0, -236, 0), Vector3(104, 116, 104))
	_tube(Color("ff3f9a"), range(9).map(func(i): return Vector3(50 * cos(TAU * i / 8.0), -204, 50 * sin(TAU * i / 8.0))), 9, Vector3(0, -204, 0), 1.0, 6, 2)


func _rake() -> void:
	_tube(WOOD, [Vector3(0, 260, 0), Vector3(0, -200, 0), Vector3(0, -760, 0)], [17, 19, 19])
	_tube(STEEL_TOOL, [Vector3(-210, -776, 0), Vector3(0, -760, 0), Vector3(210, -776, 0)], 17)
	for i in 8:
		_tube(STEEL_TOOL, [Vector3(-203 + i * 58, -776, 0), Vector3(-203 + i * 58, -800, -30), Vector3(-203 + i * 58, -806, -86)], [11, 11, 6])


## The checked market bag every family has in the cellar. Size XXL.
func _tote() -> void:
	var blue := Color("2f5fb0")
	_box(WHITE, Vector3(0, -400, 0), Vector3(460, 340, 210))
	for x in [-168, -56, 56, 168]:
		_box(blue if x in [-168, 56] else RED, Vector3(x, -400, 0), Vector3(40, 344, 214))
	for y in [-520, -440, -360, -280]:
		_box(RED if y in [-520, -360] else blue, Vector3(0, y, 0), Vector3(464, 26, 216))
	for side in [-1, 1]:
		var z: float = side * 60.0
		_tube(blue.darkened(0.3), [Vector3(-110, -236, z), Vector3(-90, -110, z * 0.7), Vector3(0, -14, z * 0.2), Vector3(90, -110, z * 0.7), Vector3(110, -236, z)], 13)


## A brass bell with a wooden handle. It hangs mouth down and is raised over her head.
func _handbell() -> void:
	_tube(WOOD, [Vector3(0, 50, 0), Vector3(0, -40, 0), Vector3(0, -110, 0)], [17, 21, 15])
	_skin(GOLD, [[-104, 24, 24], [-126, 52, 52], [-180, 66, 66], [-232, 84, 84], [-256, 108, 108], [-266, 108, 108], [-262, 88, 88], [-200, 2, 2]])
	_ball(Color("8a5a18"), Vector3(0, -262, 0), Vector3(48, 48, 48))
