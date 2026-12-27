extends "res://player/visual/mesh_kit.gd"
## Gienia after the logo: silver bun, flowered headscarf, cat-eye glasses, an open
## tracksuit top over a white shirt and two-tone trainers. The figure faces -Z.

const LEG_SEGMENT_MM := 343.0
const RED := Color("d93a1c")
const DARK := Color("8f2413")
const CREAM := Color("fbeccb")
const WHITE := Color("efe8da")
const GOLD := Color("f0a933")
const BLUE := Color("171d33")
const SKIN := Color("f7ad74")
const BLUSH := Color("e58754")
const SILVER := Color("ebe1cf")
const GREY := Color("9d9290")
const BROWN := Color("6b3220")
const WOOD := Color("c9782f")
const LEAF := Color("7d7a2c")
const WEAPON_LENGTH := {&"bag": 0.36, &"cane": 0.76, &"beater": 0.72, &"pin": 0.44, &"umbrella": 0.78, &"potatoes": 0.44}
## How far each weapon slides along its axis in the hand, at rest and in a swing.
const CARRY := {&"bag": 0.0, &"cane": 0.1, &"beater": 0.04, &"pin": 0.05, &"umbrella": 0.1, &"potatoes": 0.0, &"tote": 0.0, &"handbell": 0.0, &"rake": 0.12, &"mic": 0.0}
const EXTEND := {&"rake": -0.12, &"mic": 0.0, &"bag": 0.0, &"cane": -0.12, &"beater": -0.04, &"pin": 0.05, &"umbrella": -0.1, &"potatoes": 0.0, &"tote": 0.0, &"handbell": 0.0}

## Cross-sections of the body, from the hem of the jacket to the collar.
const TORSO := [[-30, 196, 150], [6, 214, 166], [50, 216, 168], [120, 226, 174], [215, 240, 180],
	[300, 244, 168], [352, 222, 148], [396, 166, 126], [428, 120, 114]]
## Other women from the album. Each one changes what is worn and leaves the figure alone.
const PLAIN := {"number": false, "open": false, "collared": false, "bare_wrists": false, "cat_eyes": false}
const LOOKS := {
	&"young": {"open": false, "youthful": true, "cloth": Color("c5381f"), "trousers": Color("c5381f"), "hair": Color("6b3d22"), "hair_shade": Color("3e2214")},
	&"niebieska": {"number": false, "open": false, "youthful": true, "cloth": Color("3a78b8"), "trousers": Color("3a78b8"), "trim": Color("24507e"), "kerchief": Color("24507e"),
		"hair": Color("e0b25a"), "hair_shade": Color("a87a34")},
	&"zolta": {"number": false, "open": false, "youthful": true, "cloth": Color("e2b33c"), "trousers": Color("e2b33c"), "trim": Color("9a6d1c"), "stripe": Color("4a3a2a"), "kerchief": Color("9a6d1c"),
		"hair": Color("3a2a22"), "hair_shade": Color("1f1612")},
	&"zielona": {"number": false, "open": false, "youthful": true, "cloth": Color("4f9a5a"), "trousers": Color("4f9a5a"), "trim": Color("2e6338"), "kerchief": Color("2e6338"),
		"hair": Color("a8502a"), "hair_shade": Color("6e2f16")},
	&"coat": {"number": false, "open": false, "youthful": true, "cloth": Color("8a5638"), "trousers": Color("39415e"), "trim": Color("f0e2c4"), "stripe": Color("8a5638"),
		"hair": Color("6b3d22"), "hair_shade": Color("3e2214"), "shoe": Color("4a3226"), "bare_wrists": false},
	&"kolejka1": {"cloth": Color("5a7288"), "stripe": Color("5a7288"), "trim": Color("d9d2c0"), "trousers": Color("3d4658"), "kerchief": Color("b8514a"), "shoe": Color("3a3030")},
	&"kolejka2": {"cloth": Color("8a4448"), "stripe": Color("8a4448"), "trim": Color("3a2a2e"), "trousers": Color("4a4452"), "kerchief": Color("d9a54a"), "shoe": Color("3a3030")},
	&"kolejka3": {"cloth": Color("66744a"), "stripe": Color("66744a"), "trim": Color("e6dcc0"), "trousers": Color("4b4238"), "kerchief": Color("5f86a8"), "shoe": Color("3a3030")},
	&"kierowniczka": {"cloth": Color("e8e4da"), "stripe": Color("e8e4da"), "trim": Color("9fb0b8"), "trousers": Color("5c6a78"), "kerchief": Color("5c6a78"), "hair": Color("c98a5a"), "hair_shade": Color("8f5a3a")},
	&"kasjerka": {"cloth": Color("1f7879"), "stripe": Color("1f7879"), "trim": Color("f5d698"), "kerchief": Color("a43132"),
		"hair": Color("9f5532"), "hair_shade": Color("542a1c"), "cat_eyes": false, "collared": true},
	&"jadwiga": {"cloth": Color("35564a"), "stripe": Color("35564a"), "trim": Color("d9a54a"), "trousers": Color("2c3550"), "kerchief": Color("d9a54a"), "cat_eyes": true, "collared": true},
	&"tancerka": {"youthful": true, "cloth": Color("e8509a"), "stripe": Color("ffd23f"), "trim": Color("8a2a6a"), "trousers": Color("3a2a5a"), "kerchief": Color("45e0ff"), "hair": Color("5a2a6a"), "hair_shade": Color("36163f"), "shoe": Color("ffd23f")},
}
const FACE := [[186, 20, 24, 0, 24], [166, 88, 92, 0, 20], [120, 132, 136, 0, 6], [60, 151, 152, 0, -4], [0, 153, 151, 0, -8],
	[-58, 146, 144, 0, -14], [-104, 128, 132, 0, -20], [-142, 96, 108, 0, -28], [-168, 58, 70, 0, -38], [-180, 14, 18, 0, -42]]
const SLEEVE := [[88, 3, 3], [80, 40, 42], [54, 78, 80], [10, 98, 98], [-60, 104, 102], [-140, 96, 96], [-210, 86, 88], [-262, 78, 80]]
const THIGH := [[62, 40, 60], [30, 108, 120], [-50, 128, 136], [-150, 124, 130], [-260, 108, 114], [-343, 98, 106], [-396, 70, 80]]
const SHIN := [[52, 40, 44], [24, 88, 96], [-40, 101, 108], [-110, 98, 102], [-180, 84, 88], [-236, 62, 66]]
const SHOE := [[-102, 2, 2, 0, 46], [-90, 44, 36, 0, 36], [-52, 56, 54, 0, 22], [0, 58, 58, 0, 18], [56, 60, 46, 0, 32],
	[112, 65, 34, 0, 44], [168, 62, 28, 0, 50], [206, 42, 22, 0, 55], [224, 2, 2, 0, 60]]

## Main fabric, its darker trim and the stripes along sleeves and legs.
var cloth := RED
var trousers := RED
var trim := DARK
var stripe := CREAM
var kerchief := RED
var hair := SILVER
var hair_shade := GREY
var apron := false
## An open jacket shows the shirt.
var open := true
var bare_wrists := true
var number := true
var collared := true
var cat_eyes := true
## No wrinkles, no glasses, a long plait.
var youthful := false
var shoe := BLUE
var shoe_line := CREAM
## Widens the body without moving the joints.
var girth := 1.0

var _knot := Vector3.ZERO


func dress(outfit: StringName) -> void:
	if outfit == &"apron" or outfit == &"halina":
		number = false
		open = false
		collared = false
		bare_wrists = outfit == &"apron"
	if outfit == &"apron":
		cloth = Color("3f8785")
		trim = Color("255058")
		stripe = cloth
		trousers = Color("35506e")
		apron = true
	elif outfit == &"halina":
		cloth = Color("8a5fb0")
		trim = Color("5d3c80")
		stripe = cloth
		trousers = Color("59466e")
		kerchief = Color("e86a92")
		hair = Color("c98a5a")
		hair_shade = Color("8f5a3a")
		cat_eyes = false
		shoe = Color("8f5a3a")
	elif LOOKS.has(outfit):
		var look: Dictionary = PLAIN.merged(LOOKS[outfit], true) if not LOOKS[outfit].has("open") else LOOKS[outfit]
		for part in look:
			set(part, look[part])
	_begin(outfit)


func _wide(rows: Array) -> Array:
	return rows if girth == 1.0 else rows.map(func(row): return [row[0], row[1] * girth, row[2] * girth] + row.slice(3))


func hips(parent: Node3D) -> MeshInstance3D:
	_ball(trousers, Vector3(0, -6, 0), Vector3(404 * girth, 200, 308 * girth))
	if apron:
		_skin(CREAM, [[60, 206, 172], [-20, 216, 184], [-120, 224, 190], [-220, 214, 184], [-232, 200, 172]], Vector2(-1.15, -1.0), Vector2(1.15, 1.0))
		_skin(Color("f08a3c"), [[-40, 214, 184], [-120, 224, 190], [-134, 224, 190]], Vector2(-0.42, -0.42), Vector2(0.42, 0.42), 5)
	return _joint(parent, "Hips")


func jacket(parent: Node3D) -> MeshInstance3D:
	var body := _wide(TORSO)
	# The opening widens from the hem to the collar.
	var gap := Vector2(0.14, 0.62) if open else Vector2.ZERO
	_skin(cloth, body, gap, Vector2(TAU, TAU) - gap)
	_skin(trim, _wide([[-50, 196, 150], [-44, 224, 170], [-10, 238, 184], [16, 234, 182], [24, 214, 166]]),
			Vector2(gap.x, gap.x), Vector2(TAU - gap.x, TAU - gap.x))
	if open:
		_skin(WHITE, [[-24, 198, 154], [50, 206, 160], [120, 216, 166], [215, 230, 172], [300, 232, 158], [352, 206, 138], [392, 158, 122]],
				Vector2(-1.0, -1.0), Vector2(1.0, 1.0))
		_blob(SKIN, Vector3(0, 402, -92), Vector3(176, 132, 86), Basis(Vector3.RIGHT, 0.5))
		_tube(CREAM.darkened(0.12), [Vector3(-96, 404, -104), Vector3(-60, 356, -140), Vector3(0, 338, -154), Vector3(60, 356, -140), Vector3(96, 404, -104)], 6)
	else:
		_stroke(stripe if stripe != cloth else trim, body, [Vector2(0, 0), Vector2(0, 140), Vector2(0, 280), Vector2(0, 410)], 8, 0)
	# Neck and a turned-up collar.
	_skin(SKIN, [[372, 120, 104], [410, 90, 90], [450, 74, 80, 0, -8], [520, 70, 76, 0, -14]])
	var collar := [[404, 142, 126], [432, 126, 124, 0, 4], [470, 128, 128, 0, 8], [498, 136, 134, 0, 12]]
	var spread := Vector2(0.58, 0.8) if open else Vector2(0.12, 0.3)
	if collared:
		_skin(cloth, collar, spread, Vector2(TAU, TAU) - spread, 5)
		_skin(trim, collar, spread, Vector2(TAU, TAU) - spread, -5, Transform3D.IDENTITY, true)
		_stroke(stripe if not open else GOLD, collar, range(9).map(func(i): return Vector2(lerpf(spread.y, TAU - spread.y, i / 8.0), 496)), 7, 0, 1.0)
	if open:
		# The zip runs up both edges of the jacket.
		for side in [-1, 1]:
			_stroke(GOLD, body, range(8).map(func(i): return Vector2(side * lerpf(gap.x, gap.y, i / 7.0), lerpf(-20, 420, i / 7.0))), 8, 1, 0.8)
			_stroke(trim, body, [Vector2(side * 0.95, 176), Vector2(side * 0.74, 150), Vector2(side * 0.5, 138)], [2, 9, 2], 0)
			_stroke(trim, body, [Vector2(side * 1.1, 112), Vector2(side * 0.8, 92), Vector2(side * 0.55, 90)], [2, 10, 2], 0)
			_stroke(trim, body, [Vector2(side * 0.92, 330), Vector2(side * 0.98, 286), Vector2(side * 1.2, 252)], [2, 10, 2], 0)
	if apron:
		_skin(CREAM, [[0, 218, 170], [120, 230, 178], [240, 246, 184], [352, 226, 152], [380, 196, 138]], Vector2(-0.95, -0.5), Vector2(0.95, 0.5), 7)
		for side in [-1, 1]:
			_stroke(CREAM, body, [Vector2(side * 0.5, 366), Vector2(side * 0.7, 412), Vector2(side * 1.6, 420), Vector2(side * 2.5, 400)], 15, 4, 0.35)
			_stroke(CREAM, body, [Vector2(side * 0.9, 34), Vector2(side * 1.8, 40), Vector2(PI * side, 44)], 15, 4, 0.35)
			_tube(CREAM, [Vector3(0, 44, 184), Vector3(side * 62, 74, 204), Vector3(side * 84, 34, 200), Vector3(0, 40, 188)], [12, 20, 20, 10], Vector3(0, 44, 0), 0.4)
			_tube(CREAM, [Vector3(0, 40, 186), Vector3(side * 34, -30, 206), Vector3(side * 52, -110, 204)], [10, 18, 24], Vector3(0, -30, 0), 0.3)
	if number:
		# Embroidered 73 on the back.
		for line in [[Vector2(-0.12, 318), Vector2(-0.36, 318), Vector2(-0.57, 318)], [Vector2(-0.12, 318), Vector2(-0.24, 258), Vector2(-0.4, 196)],
				[Vector2(0.13, 312), Vector2(0.34, 322), Vector2(0.54, 306), Vector2(0.52, 276), Vector2(0.3, 262)],
				[Vector2(0.3, 262), Vector2(0.54, 246), Vector2(0.56, 212), Vector2(0.34, 194), Vector2(0.12, 204)]]:
			_stroke(CREAM, body, line.map(func(mark): return Vector2(PI - mark.x, mark.y)), 13, 0, 0.55)
	return _joint(parent, "Jacket")


func arm(parent: Node3D, side: int) -> MeshInstance3D:
	var outer := side * PI / 2.0
	var sleeve := _wide(SLEEVE)
	_skin(cloth, sleeve)
	_stripes(sleeve, outer, 0.24)
	var shoulder := _joint(parent, "Arm", Vector3(side * 222, 363, 0))
	var lower := _wide([[42, 40, 42], [20, 78, 80], [-30, 86, 88], [-84, 82, 84], [-112, 66, 68]] if bare_wrists \
			else [[42, 40, 42], [20, 78, 80], [-40, 84, 86], [-120, 76, 78], [-180, 66, 68], [-200, 54, 56]])
	var cuff := -102.0 if bare_wrists else -192.0
	_skin(cloth, lower)
	_stripes(lower, outer, 0.24, 1)
	_skin(trim, _wide([[cuff + 14, 58, 60], [cuff + 8, 70, 72], [cuff - 22, 68, 70], [cuff - 30, 54, 56]]))
	_skin(SKIN, _wide([[-96, 56, 58], [-130, 57, 58], [-176, 47, 48], [-212, 42, 42], [-236, 42, 40]]))
	_fist(side)
	_joint(shoulder, "Elbow", Vector3(0, -233, 0))
	return shoulder


## Two lines along a sleeve or a trouser leg.
func _stripes(rows: Array, outer: float, apart: float, skip := 0) -> void:
	if stripe == cloth:
		return
	for line in [-1, 1]:
		var middle: float = outer + line * apart
		_skin(stripe, rows.slice(skip + 1, rows.size() - 1), Vector2.ONE * (middle - 0.13), Vector2.ONE * (middle + 0.13), 2.5)


## Curled fingers around whatever passes through the hand.
func _fist(side: int) -> void:
	_blob(SKIN, Vector3(side * 6, -266, -2), Vector3(92, 118, 100), Basis.IDENTITY)
	for i in 4:
		var y := -226.0 - i * 26.0
		var far: float = -62.0 - [2.0, 8.0, 6.0, 0.0][i]
		_tube(SKIN, [Vector3(side * 46, y, -8), Vector3(side * 40, y, -44), Vector3(side * 6, y - 1, far), Vector3(-side * 30, y - 2, -50), Vector3(-side * 40, y - 2, -18)],
				[13, 16, 16, 15, 12], Vector3(0, y, -10), 1.0, 7, 3)
	_tube(SKIN, [Vector3(-side * 34, -214, -6), Vector3(-side * 46, -236, -44), Vector3(-side * 22, -258, -82), Vector3(side * 4, -262, -86)], [16, 18, 16, 13], Vector3(0, -250, -10), 1.0, 7, 3)


func leg(parent: Node3D, side: int) -> MeshInstance3D:
	var outer := side * PI / 2.0
	var upper := _wide(THIGH)
	_skin(trousers, upper)
	_stripes(upper, outer, 0.2, 0)
	var hip := _joint(parent, "Thigh", Vector3(side * 104, 0, 0))
	var lower := _wide(SHIN)
	_skin(trousers, lower)
	_stripes(lower, outer, 0.2)
	_stroke(trousers.darkened(0.35), lower, [Vector2(-0.7, -20), Vector2(0, -44), Vector2(0.8, -30)], [2, 9, 2], 0)
	_stroke(trousers.darkened(0.35), lower, [Vector2(-0.4, -168), Vector2(0.3, -186), Vector2(1.0, -174)], [2, 9, 2], 0)
	_skin(trousers.darkened(0.3), _wide([[-220, 54, 58], [-226, 71, 75], [-262, 70, 74], [-272, 54, 58]]))
	_skin(SKIN, [[-258, 50, 54], [-296, 44, 50], [-346, 46, 54]])
	var knee := _joint(hip, "Knee", Vector3.DOWN * LEG_SEGMENT_MM)
	_trainer()
	_joint(knee, "Ankle", Vector3.DOWN * LEG_SEGMENT_MM)
	return hip


func _trainer() -> void:
	# Rows run from the heel to the toes. Angle zero is the top of the foot.
	var lay := Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.DOWN), Vector3.ZERO)
	_skin(shoe, SHOE, Vector2.ZERO, Vector2(TAU, TAU), 0.0, lay)
	_skin(shoe_line, SHOE.slice(5), Vector2(-1.7, -1.7), Vector2(1.7, 1.7), 4, lay)
	_skin(shoe_line, SHOE.slice(0, 3), Vector2(-1.5, -1.0), Vector2(1.5, 1.0), 3, lay)
	_bulge = 0.75
	_skin(CREAM, [[-114, 2, 9, 0, 82], [-102, 52, 15, 0, 81], [-40, 62, 15, 0, 81], [60, 70, 15, 0, 81],
			[150, 74, 15, 0, 81], [204, 56, 15, 0, 80], [236, 2, 9, 0, 78]], Vector2.ZERO, Vector2(TAU, TAU), 0.0, lay)
	_bulge = 1.0
	for side in [-1, 1]:
		for i in 3:
			var marks := [Vector2(side * 0.85, 34 + i * 26), Vector2(side * 1.3, 22 + i * 26), Vector2(side * 1.75, 8 + i * 26)]
			_tube(shoe_line, marks.map(func(mark): return lay * _spot(SHOE, mark.x, mark.y)), 7, Vector3(0, -30, -50), 0.6, 6, 3)
	for i in 4:
		var marks := [-0.75, 0.0, 0.75].map(func(angle): return lay * _spot(SHOE, angle, 34.0 + i * 24.0, 3))
		_tube(shoe_line, marks, 7, Vector3(0, -60, -50), 0.7, 6, 3)


func head(parent: Node3D) -> MeshInstance3D:
	_skin(SKIN, FACE)
	_features()
	_hairdo()
	if youthful:
		_bright_eyes()
	elif cat_eyes:
		_cat_eyes()
	else:
		_round_glasses()
	var skull := _joint(parent, "Head", Vector3(0, 611, -25))
	_loose_ends()
	_joint(skull, "Scarf", _knot)
	return skull


func _features() -> void:
	# Cheeks, chin and a proud nose.
	for side in [-1, 1]:
		_ball(SKIN, Vector3(side * 84, -76, -118), Vector3(92, 78, 70), side * 0.3)
		_ball(SKIN, Vector3(side * 152, -36, -8), Vector3(44, 92, 62))
		_ball(GOLD.lightened(0.25), Vector3(side * 162, -92, -14), Vector3(42, 42, 42))
	_ball(SKIN, Vector3(0, -148, -112), Vector3(100, 62, 60))
	_tube(SKIN, [Vector3(0, 26, -150), Vector3(0, -20, -172), Vector3(0, -58, -184)], [16, 20, 25], Vector3.ZERO)
	_ball(SKIN, Vector3(0, -62, -180), Vector3(68, 48, 58))
	# A crooked smile with teeth, higher on her left.
	var smile := [Vector3(-52, -110, -140), Vector3(-20, -122, -152), Vector3(22, -116, -153), Vector3(66, -90, -138)]
	_tube(Color("6b1a18"), smile, [5, 15, 17, 5], Vector3(0, -110, 0), 0.5)
	_tube(WHITE, smile.slice(1, 3).map(func(at): return at + Vector3(4, 1, -6)), [9, 11], Vector3(0, -110, 0), 0.5)
	if youthful:
		return
	# Lines of a face that has seen a lot.
	for side in [-1, 1]:
		_stroke(BLUSH, FACE, [Vector2(side * 0.28, -66), Vector2(side * 0.52, -88), Vector2(side * 0.6, -118)], [2, 5, 2], 11)
		_stroke(BLUSH, FACE, [Vector2(side * 0.72, -52), Vector2(side * 0.86, -72), Vector2(side * 0.88, -94)], [2, 4, 2], 8)
	_stroke(BLUSH, FACE, [Vector2(-0.4, 78), Vector2(0, 72), Vector2(0.4, 80)], [2, 4, 2], 0)
	_stroke(BLUSH, FACE, [Vector2(-0.3, 94), Vector2(0, 88), Vector2(0.3, 96)], [2, 4, 2], 0)


func _hairdo() -> void:
	# The back of the head, then thick locks swept back from the forehead.
	var scalp := FACE.map(func(row): return [row[0] * 1.02 + 6, row[1] + 13, row[2] + 15, 0, row[4] + 8])
	_skin(hair_shade, scalp.slice(0, 8), Vector2(0.9, 1.75), Vector2(TAU - 0.9, TAU - 1.75))
	var crown := [[116, 159, 159, 0, 26], [160, 146, 146, 0, 28], [196, 106, 106, 0, 36], [220, 40, 40, 0, 50], [224, 2, 2, 0, 54]]
	_skin(hair, crown)
	for i in 14:
		var angle := TAU * (i + 0.5) / 14.0
		_stroke(hair_shade, crown, [Vector2(angle, 122), Vector2(angle + 0.06, 168), Vector2(angle + 0.2, 204)], [2, 6, 3], 0, 0.5)
	for side in [-1, 1]:
		for lock in [[0.06, 126, 62], [0.16, 146, 90], [0.3, 158, 118]]:
			_stroke(hair if lock[0] != 0.16 else hair.lerp(hair_shade, 0.3), scalp, [Vector2(side * lock[0], lock[1] - 16), Vector2(side * 0.5, lock[1] - 14), Vector2(side * 1.0, lock[2] - 14), Vector2(side * 1.5, lock[2] - 62)],
					[12, 32, 34, 18], 0, 0.7)
		# Loose curl in front of the ear.
		_stroke(hair, scalp, [Vector2(side * 1.18, 18), Vector2(side * 1.12, -26), Vector2(side * 1.2, -62), Vector2(side * 1.34, -58)], [16, 15, 10, 5], 0, 0.7)
		for lock in [[2.0, 20], [2.45, 4], [2.9, -8]]:
			_stroke(hair, scalp, [Vector2(side * lock[0], lock[1] + 60), Vector2(side * lock[0], lock[1]), Vector2(side * (lock[0] + 0.12), lock[1] - 66), Vector2(side * (lock[0] + 0.3), lock[1] - 104)], [8, 28, 30, 12], 0, 0.5)
	if youthful:
		_plait()
	else:
		_bun(Vector3(0, 236, 78), 112.0)
	_headscarf(scalp)


## One thick plait down the back, tied with a ribbon.
func _plait() -> void:
	for i in 7:
		var at := Vector3(13.0 * (1 if i % 2 else -1), 96 - i * 66, 186 + 24 * sin(i * 0.5))
		_ball(hair if i % 2 else hair.lerp(hair_shade, 0.35), at, Vector3(104 - i * 5, 92, 88 - i * 4), 0.35 * (1 if i % 2 else -1))
	_ball(kerchief, Vector3(0, -346, 190), Vector3(66, 40, 62))
	_ball(hair, Vector3(0, -392, 188), Vector3(58, 86, 50))


func _bright_eyes() -> void:
	for side in [-1, 1]:
		_ball(WHITE, Vector3(side * 60, 0, -136), Vector3(70, 64, 40))
		_ball(Color("3f7a4a"), Vector3(side * 56, -2, -154), Vector3(36, 42, 14))
		_ball(BLUE, Vector3(side * 55, -2, -160), Vector3(18, 22, 8))
		_ball(WHITE, Vector3(side * 50, 8, -164), Vector3(9, 9, 5))
		_tube(BLUE, [Vector3(side * 26, 18, -154), Vector3(side * 62, 34, -152), Vector3(side * 104, 22, -128)], [4, 8, 5], Vector3.ZERO, 0.7)
		_tube(hair_shade, [Vector3(side * 26, 52, -158), Vector3(side * 66, 68, -152), Vector3(side * 108, 54, -128)], [6, 9, 4], Vector3.ZERO, 0.6)


## A round bun. Its strands twist from one pole to the other like a wound ball of wool.
func _bun(at: Vector3, radius: float) -> void:
	_blob(hair.lerp(hair_shade, 0.3), at, Vector3.ONE * radius * 1.66, Basis.IDENTITY)
	var tilt := Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.BACK, 0.35)
	for strand in 7:
		var path := []
		var thick := []
		for i in 9:
			var t := i / 8.0
			var up := lerpf(-1.35, 1.5, t)
			var turn := TAU * strand / 7.0 + t * t * 2.6
			path.append(at + tilt * (Vector3(cos(up) * sin(turn), sin(up) * 0.92, cos(up) * cos(turn)) * radius * 0.84))
			thick.append(lerpf(10 if up < 0.0 else 20, 39, pow(cos(up), 0.8)))
		_tube(hair if strand % 2 else hair.lerp(hair_shade, 0.3), path, thick, at, 0.6, 7, 3)


## A folded scarf around the head, knotted at the back.
func _headscarf(_scalp: Array) -> void:
	var lean := Transform3D(Basis(Vector3.RIGHT, 0.34), Vector3(0, 94, 16))
	var band := [[-46, 166, 170], [-38, 176, 182], [0, 177, 184], [36, 166, 172], [46, 152, 158]]
	_skin(kerchief, band, Vector2.ZERO, Vector2(TAU, TAU), 0.0, lean)
	for edge in [-38, 38]:
		_tube(kerchief.darkened(0.35), range(17).map(func(i): return lean * _spot(band, TAU * i / 16.0, edge, 1)), 5, lean.origin, 0.7, 6, 2)
	for i in 9:
		var angle := 0.3 + TAU * i / 9.0
		var at := lean * _spot(band, angle, -4 if i % 2 else 8, 0)
		_flower(at, at - lean.origin, 1.0)
		for leaf in [-1, 1]:
			var spot := lean * _spot(band, angle + 0.3 + leaf * 0.05, leaf * 20, 0)
			_blob(LEAF, spot, Vector3(26, 13, 9), Basis.looking_at((spot - lean.origin).normalized(), Vector3.UP) * Basis(Vector3.BACK, leaf * 0.7))
	_knot = lean * _spot(band, 2.55, 0, 14)
	_ball(kerchief, _knot, Vector3(76, 80, 64))
	_flower(_knot + Vector3(6, 0, 30), Vector3(0.3, 0.1, 1), 0.9)


## Two pointed ends of the scarf. They are a part of their own, so they can fly.
func _loose_ends() -> void:
	for end in [[Vector3(56, 34, 62), Vector3(116, 26, 118), Vector3(176, -14, 150)], [Vector3(26, -44, 66), Vector3(54, -104, 104), Vector3(72, -178, 116)]]:
		_tube(kerchief, [Vector3.ZERO, end[0], end[1], end[2]], [22, 46, 42, 4], Vector3(0, 0, -260), 0.2, 8, 4)
		_flower(end[0] * 0.5 + end[1] * 0.5 + Vector3(0, 0, 9), Vector3(0.2, 0.1, 1), 0.9)


func _flower(at: Vector3, outward: Vector3, size: float) -> void:
	var face := Basis.looking_at(outward.normalized(), Vector3.UP)
	for i in 5:
		var petal := Vector3.UP.rotated(Vector3.BACK, TAU * i / 5.0)
		_blob(CREAM, at + face * petal * 15.0 * size, Vector3(22, 25, 11) * size, face * Basis(Vector3.BACK, TAU * i / 5.0))
	_blob(GOLD, at, Vector3(17, 17, 17) * size, face)


func _bend(point: Vector2) -> float:
	return -186.0 + point.x * point.x * 0.0032


func _cat_eyes() -> void:
	for side in [-1, 1]:
		var frame := PackedVector2Array()
		var lens := PackedVector2Array()
		var middle := Vector2(82, -8)
		for corner in [Vector2(12, 2), Vector2(20, 18), Vector2(70, 24), Vector2(122, 38), Vector2(184, 62), Vector2(172, 30), Vector2(156, -10), Vector2(128, -42),
				Vector2(86, -54), Vector2(46, -46), Vector2(20, -20)]:
			frame.append(corner * Vector2(side, 1))
			lens.append((middle + (corner - middle) * Vector2(0.8, 0.74)) * Vector2(side, 1))
		_plate(Color("0b0f1e"), frame, _bend, 20)
		_plate(Color("1a2340"), lens, func(point): return _bend(point) - 5, 8)
		# The logo's lightning in each lens.
		var bolt := PackedVector2Array()
		for corner in [Vector2(94, 16), Vector2(72, -10), Vector2(84, -10), Vector2(70, -38), Vector2(102, -4), Vector2(88, -4), Vector2(106, 16)]:
			bolt.append(corner * Vector2(side, 1))
		_plate(Color.WHITE, bolt, func(point): return _bend(point) - 9, 5)
		_tube(Color("0b0f1e"), [Vector3(side * 162, 34, -104), Vector3(side * 166, 18, -50), Vector3(side * 160, 0, 6)], 9, Vector3.ZERO)
		# Brows drawn down in the middle.
		_tube(Color("4a4048"), [Vector3(side * 24, 34, -160), Vector3(side * 74, 54, -156), Vector3(side * 126, 74, -124)], [7, 9, 4], Vector3.ZERO, 0.6)
	_tube(Color("0b0f1e"), [Vector3(-16, 6, -184), Vector3(0, 12, -188), Vector3(16, 6, -184)], 9)


func _round_glasses() -> void:
	for side in [-1, 1]:
		_ball(WHITE, Vector3(side * 62, -4, -140), Vector3(66, 58, 44))
		_ball(Color("5b7a3a"), Vector3(side * 58, -6, -160), Vector3(28, 32, 18))
		_tube(GOLD, range(13).map(func(i): return Vector3(side * 64 + 46 * cos(TAU * i / 12.0), -6 + 44 * sin(TAU * i / 12.0), -166)), 6, Vector3(0, 0, 9000), 1.0, 6, 2)
		_tube(GOLD, [Vector3(side * 110, 0, -160), Vector3(side * 156, 0, -70), Vector3(side * 156, -6, 0)], 6, Vector3.ZERO)
		_tube(hair_shade, [Vector3(side * 30, 52, -152), Vector3(side * 64, 64, -146), Vector3(side * 102, 52, -128)], [6, 9, 4], Vector3.ZERO, 0.6)
	_tube(GOLD, [Vector3(-20, 2, -168), Vector3(0, 8, -172), Vector3(20, 2, -168)], 6)


## Both weapons start at the hand and point down their own -Y axis.
func weapons(parent: Node3D) -> Dictionary:
	_handbag()
	var bag := _joint(parent, "Bag")
	_walking_stick()
	var cane := _joint(parent, "Cane")
	_carpet_beater()
	var beater := _joint(parent, "Beater")
	_rolling_pin()
	var pin := _joint(parent, "Pin")
	_umbrella_grip()
	var umbrella := _joint(parent, "Umbrella")
	_umbrella_folded()
	_joint(umbrella, "Folded")
	_umbrella_open()
	_joint(umbrella, "Canopy").visible = false
	_string_bag()
	var potatoes := _joint(parent, "Potatoes")
	return {&"bag": bag, &"cane": cane, &"beater": beater, &"pin": pin, &"umbrella": umbrella, &"potatoes": potatoes}


func _handbag() -> void:
	_bulge = 0.62
	var body := [[-206, 96, 20], [-216, 122, 36], [-280, 142, 62], [-370, 164, 82], [-436, 168, 86], [-470, 150, 72], [-482, 90, 40], [-486, 2, 2]]
	_skin(BROWN, body)
	for side in [-1, 1]:
		# Shine on both faces and a seam down each edge.
		_stroke(BROWN.lightened(0.22), body, [Vector2(-0.55 + (PI if side > 0 else 0.0), -262), Vector2(-0.6 + (PI if side > 0 else 0.0), -330), Vector2(-0.66 + (PI if side > 0 else 0.0), -404)], [3, 16, 5], 0, 0.3)
		_stroke(BROWN.darkened(0.4), body, [Vector2(side * PI / 2, -226), Vector2(side * PI / 2, -340), Vector2(side * PI / 2, -456)], 8, 0)
	var rim := range(17).map(func(i): return _spot(body, TAU * i / 16.0, -220, 3))
	_tube(GOLD, rim, 11, Vector3(0, -220, 0), 1.0, 8, 2)
	_bulge = 1.0
	_ball(GOLD.lightened(0.15), Vector3(-12, -192, 0), Vector3(36, 36, 36))
	_ball(GOLD.lightened(0.15), Vector3(14, -190, 0), Vector3(36, 36, 36))
	for side in [-1, 1]:
		var z: float = side * 26.0
		_tube(BROWN.darkened(0.3), [Vector3(-84, -214, z), Vector3(-82, -140, z), Vector3(-52, -52, z * 0.7), Vector3(0, -14, z * 0.3), Vector3(52, -52, z * 0.7), Vector3(82, -140, z), Vector3(84, -214, z)], 11)
		for x in [-84, 84]:
			_ball(GOLD, Vector3(x, -212, z), Vector3(34, 40, 28))


func _walking_stick() -> void:
	_tube(WOOD, [Vector3(0, -736, 0), Vector3(0, -400, 0), Vector3(0, -40, 0), Vector3(0, 78, 0), Vector3(0, 140, -14), Vector3(0, 172, -62),
			Vector3(0, 158, -114), Vector3(0, 112, -138), Vector3(0, 74, -134)], [15, 17, 19, 19, 20, 21, 21, 20, 18], Vector3(4000, 0, 0), 1.0, 10, 5)
	_tube(WOOD.lightened(0.35), [Vector3(13, -600, -9), Vector3(14, -300, -10), Vector3(15, 40, -10), Vector3(16, 150, -40)], [2, 5, 5, 2])
	_tube(GOLD, [Vector3(0, 24, 0), Vector3(0, 48, 0)], 24)
	_tube(BLUE, [Vector3(0, -756, 0), Vector3(0, -716, 0)], 21)


## Wicker, plaited into three loops. Every courtyard had one, every child knew it.
func _carpet_beater() -> void:
	var straw := Color("d9a24e")
	_tube(straw.darkened(0.12), [Vector3(0, 96, 0), Vector3(0, -80, 0), Vector3(0, -330, 0)], [15, 17, 13])
	for i in 6:
		_tube(straw.darkened(0.35), [Vector3(0, 80 - i * 34, 0), Vector3(0, 66 - i * 34, 0)], 19)
	for strand in 2:
		var path := []
		for i in 41:
			var turn := TAU * i / 40.0
			# A trefoil: wide loops left, right and far.
			var x := sin(turn) + 2.0 * sin(2.0 * turn)
			var y := cos(turn) - 2.0 * cos(2.0 * turn)
			path.append(Vector3(x * 46.0, -510.0 - y * 56.0, (14.0 if strand else -14.0) * sin(3.0 * turn)))
		_tube(straw if strand else straw.lightened(0.16), path, 11, Vector3(0, 0, 9000), 1.0, 6, 2)
	_tube(straw.darkened(0.2), [Vector3(0, -320, 0), Vector3(0, -430, 0), Vector3(0, -520, 0)], [14, 12, 8])


## Beech, with flour on it. Sixty years of dumplings.
func _rolling_pin() -> void:
	_tube(WOOD, [Vector3(0, 74, 0), Vector3(0, 60, 0), Vector3(0, 0, 0), Vector3(0, -76, 0)], [14, 21, 23, 16], Vector3(0, 0, 9000), 1.0, 10, 3)
	_tube(WOOD.lightened(0.3), [Vector3(0, -78, 0), Vector3(0, -84, 0), Vector3(0, -240, 0), Vector3(0, -396, 0), Vector3(0, -402, 0)], [38, 46, 48, 46, 38], Vector3(0, 0, 9000), 1.0, 14, 3)
	_tube(WOOD, [Vector3(0, -404, 0), Vector3(0, -440, 0), Vector3(0, -486, 0), Vector3(0, -496, 0)], [16, 22, 20, 12], Vector3(0, 0, 9000), 1.0, 10, 3)
	for y in [-130, -230, -330]:
		_ball(WHITE, Vector3(26, y, -30), Vector3(34, 70, 26))


func _umbrella_grip() -> void:
	_tube(BROWN, [Vector3(0, -30, 0), Vector3(0, 66, 0), Vector3(0, 116, -12), Vector3(0, 142, -52), Vector3(0, 126, -92), Vector3(0, 90, -100)], [19, 20, 20, 20, 19, 17], Vector3(4000, 0, 0), 1.0, 9, 4)
	_tube(GOLD, [Vector3(0, -30, 0), Vector3(0, -50, 0)], 22)
	_tube(BLUE, [Vector3(0, -40, 0), Vector3(0, -400, 0), Vector3(0, -760, 0)], [9, 9, 8])
	_tube(GOLD, [Vector3(0, -740, 0), Vector3(0, -800, 0)], [12, 5])


func _umbrella_folded() -> void:
	_skin(RED, [[-160, 30, 30], [-170, 44, 44], [-300, 52, 52], [-460, 44, 44], [-640, 28, 28], [-740, 12, 12], [-744, 2, 2]])
	for i in 8:
		var turn := TAU * i / 8.0
		_tube(RED.darkened(0.3), range(5).map(func(j): return Vector3(sin(turn + j * 0.35) * lerpf(50, 14, j / 4.0), lerpf(-175, -730, j / 4.0), cos(turn + j * 0.35) * lerpf(50, 14, j / 4.0))), 7, Vector3(0, -400, 0), 0.7, 5, 1)
	_tube(CREAM, range(9).map(func(i): return Vector3(56 * sin(TAU * i / 8.0), -330, 56 * cos(TAU * i / 8.0))), 9, Vector3(0, -330, 0), 1.0, 6, 2)


## Eight panels, red and cream, with flowers to match the scarf.
func _umbrella_open() -> void:
	var dome := [[-748, 4, 4], [-742, 70, 70], [-716, 200, 200], [-668, 330, 330], [-600, 440, 440], [-540, 500, 500]]
	for i in 8:
		var from := TAU * i / 8.0
		var tint := RED if i % 2 else CREAM
		_skin(tint, dome, Vector2.ONE * from, Vector2.ONE * (from + TAU / 8.0))
		_skin(tint.darkened(0.25), dome, Vector2.ONE * from, Vector2.ONE * (from + TAU / 8.0), -4, Transform3D.IDENTITY, true)
		_tube(BLUE, range(6).map(func(j): return Vector3(sin(from) * dome[j][1], dome[j][0] - 6, cos(from) * dome[j][1])), 5, Vector3(0, -600, 0), 1.0, 4, 1)
		_tube(BLUE, [Vector3(0, -470, 0), Vector3(sin(from) * 330, -662, cos(from) * 330)], 4, Vector3(0, -600, 0), 1.0, 4, 1)
		if i % 2:
			var spot := Vector3(sin(from + TAU / 16.0) * 330, -684, cos(from + TAU / 16.0) * 330)
			_flower(spot, Vector3(spot.x, -500, spot.z), 3.0)


## A string bag from 1981. Two kilos inside, and an argument.
func _string_bag() -> void:
	var twine := Color("7fb2a0")
	for side in [-1, 1]:
		_tube(twine, [Vector3(-70, -200, side * 34), Vector3(-44, -90, side * 20), Vector3(0, -14, side * 5), Vector3(44, -90, side * 20), Vector3(70, -200, side * 34)], 9)
	var spuds := [Vector3(-70, -300, 20), Vector3(10, -286, -46), Vector3(76, -306, 26), Vector3(-36, -384, -50), Vector3(44, -392, 40), Vector3(-80, -396, 30),
			Vector3(88, -404, -40), Vector3(0, -470, 0), Vector3(-10, -340, 66), Vector3(-104, -350, -44), Vector3(56, -470, -44), Vector3(-56, -476, 34)]
	for i in spuds.size():
		_ball(Color("c99a5a").darkened(0.05 * (i % 4)), spuds[i], Vector3(112 + 10 * (i % 3), 92, 96), 0.4 * (i % 5) - 0.8)
	var net := [[-190, 74, 44], [-250, 128, 96], [-340, 164, 124], [-430, 158, 120], [-510, 100, 80], [-538, 20, 20]]
	for turn in 2:
		for i in 9:
			var way := 1.0 if turn else -1.0
			_tube(twine, range(7).map(func(j): return _spot(net, TAU * i / 9.0 + way * j * 0.3, lerpf(-196, -534, j / 6.0), 4)), 6, Vector3(0, -360, 0), 1.0, 4, 1)
	_tube(twine, range(13).map(func(i): return _spot(net, TAU * i / 12.0, -196, 3)), 8, Vector3(0, -196, 0), 1.0, 6, 2)
