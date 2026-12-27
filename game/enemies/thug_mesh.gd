extends "res://player/visual/gienia_mesh.gd"
## The Beet Cartel shares Gienia's joints. Clothes, face and headgear differ.

const BEET := Color("a81e58")

var kind: StringName
var bare_arms := false


func _init(who: StringName) -> void:
	super()
	kind = who
	number = false
	match kind:
		&"napastnik":
			_wear(Color("6b2f8f"), Color("43205f"), Color("d9d2e8"))
		&"ochroniarz":
			_wear(Color("2a2f3d"), Color("14171f"), Color("2a2f3d"))
		&"biegacz":
			_wear(Color("1f9e8a"), Color("14685f"), Color("ffd23f"))
		&"janusz":
			_wear(Color("8d95a3"), Color("565d6b"), Color("565d6b"))
			bare_arms = true


func _wear(main: Color, dark: Color, line: Color) -> void:
	cloth = main
	trim = dark
	stripe = line


func jacket(parent: Node3D) -> MeshInstance3D:
	if kind == &"ochroniarz":
		# A high-visibility vest over the bomber jacket.
		_ball(Color("d7f03a"), Vector3(0, 214, 0), Vector3(452, 430, 366))
		_box(Color("e8ecf2"), Vector3(0, 236, -172), Vector3(330, 34, 26))
		_box(Color("e8ecf2"), Vector3(0, 236, 172), Vector3(330, 34, 26))
	elif kind == &"janusz":
		_ball(cloth, Vector3(0, 330, 0), Vector3(585, 330, 372))
		for i in 9:
			var angle := PI * i / 8.0
			_ball(GOLD, Vector3(118 * cos(angle), 440 - 128 * sin(angle), -128 - 44 * sin(angle)), Vector3.ONE * 34)
	# Cartel badge: a beetroot with two leaves.
	_ball(BEET, Vector3(-88, 330, -152), Vector3(86, 78, 44))
	for side in [-1, 1]:
		_ball(Color("4fbf57"), Vector3(-88 + side * 17, 382, -146), Vector3(24, 54, 24), -side * 0.5)
	return super(parent)


func head(parent: Node3D) -> MeshInstance3D:
	_ball(SKIN, Vector3(0, -8, -6), Vector3(292, 338, 296))
	for side in [-1, 1]:
		_ball(SKIN, Vector3(side * 143, -22, 0), Vector3(48, 82, 56))
		_ball(CREAM, Vector3(side * 58, 10, -132), Vector3(70, 58, 40))
		_ball(BLUE, Vector3(side * 52, 7, -150), Vector3(30, 34, 20))
		_box(Color("3a2620"), Vector3(side * 58, 54, -146), Vector3(88, 24, 28), -side * 0.3)
	_ball(Color("e08a5f"), Vector3(0, -30, -156), Vector3(66, 74, 74))
	match kind:
		&"napastnik":
			_ball(BEET, Vector3(0, 84, 4), Vector3(318, 226, 322))
			_box(BEET.darkened(0.3), Vector3(0, 66, -8), Vector3(292, 46, 304))
			_ball(CREAM, Vector3(0, 204, 4), Vector3(82, 78, 82))
			_box(Color("5b2b22"), Vector3(0, -98, -138), Vector3(94, 16, 24), 0.12)
		&"ochroniarz":
			_ball(trim, Vector3(0, 96, 4), Vector3(312, 180, 318))
			_box(trim, Vector3(0, 74, -168), Vector3(212, 22, 150))
			_box(GOLD, Vector3(0, 112, -146), Vector3(72, 42, 26))
			_ball(Color("3a2620"), Vector3(0, -82, -148), Vector3(176, 46, 42))
			_ball(trim, Vector3(148, -14, 12), Vector3(36, 58, 44))
		&"biegacz":
			_ball(stripe, Vector3(0, 90, 4), Vector3(314, 188, 318))
			_box(stripe, Vector3(0, 66, 168), Vector3(200, 20, 150))
			_box(BLUE, Vector3(0, 12, -154), Vector3(238, 58, 26))
			_box(Color("5b2b22"), Vector3(26, -96, -138), Vector3(74, 14, 24), -0.24)
		&"janusz":
			_ball(Color("5a3a22"), Vector3(0, 26, 82), Vector3(306, 262, 228))
			_ball(Color("5a3a22"), Vector3(0, -118, 122), Vector3(236, 240, 116))
			_ball(Color("5a3a22"), Vector3(0, -78, -150), Vector3(214, 62, 54))
			for side in [-1, 1]:
				_ball(Color("5a3a22"), Vector3(side * 92, -108, -132), Vector3(46, 92, 40))
	return _joint(parent, "Head", Vector3(0, 618, -18))


func arm(parent: Node3D, side: int) -> MeshInstance3D:
	if not bare_arms:
		return super(parent, side)
	var shirt := cloth
	var cuffs := trim
	var line := stripe
	_wear(SKIN, GOLD, SKIN)
	_ball(SKIN, Vector3(side * 18, -96, 0), Vector3(212, 224, 206))
	var limb := super(parent, side)
	_wear(shirt, cuffs, line)
	return limb


func weapons(_parent: Node3D) -> Dictionary:
	return {}
