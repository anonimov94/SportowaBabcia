extends "res://player/visual/mesh_kit.gd"
## The walker from the clinic, after Zenek the locksmith was done with it: holders for
## weapons, a wire basket, a bicycle bell and the number plate of bus 73. Faces -Z.

const STEEL := Color("c3ccd6")
const RED := Color("d93a1c")
const CREAM := Color("fbeccb")
const GOLD := Color("f0a933")
const DARK := Color("2a3148")
const WIDE := 250.0


func _init() -> void:
	super()
	_begin("walker")


func frame(parent: Node3D) -> Node3D:
	for side in [-1, 1]:
		var x: float = side * WIDE
		# Front and back legs meet at the handle.
		_tube(STEEL, [Vector3(x, 90, -230), Vector3(x, 420, -190), Vector3(x, 780, -110), Vector3(x, 900, 40), Vector3(x, 905, 170)], 17, Vector3(0, 400, 0), 1.0, 8, 4)
		_tube(STEEL, [Vector3(x, 90, 250), Vector3(x, 420, 180), Vector3(x, 740, 70), Vector3(x, 860, -20)], 17, Vector3(0, 400, 0), 1.0, 8, 4)
		_tube(DARK, [Vector3(x, 905, 60), Vector3(x, 906, 200)], 28)
		_tube(STEEL, [Vector3(x, 440, -190), Vector3(x, 430, 180)], 13)
		# Zenek's holders: short pipes, welded on with more care than beauty.
		for z in [-120.0, 90.0]:
			_tube(GOLD.darkened(0.25), [Vector3(x + side * 48, 330, z), Vector3(x + side * 48, 470, z)], 34)
			_box(DARK, Vector3(x + side * 20, 400, z), Vector3(50, 40, 30))
	for y in [440.0, 760.0]:
		_tube(STEEL, [Vector3(-WIDE, y, -190 if y < 500 else -115), Vector3(WIDE, y, -190 if y < 500 else -115)], 14)
	# The seat, for when the bus is late.
	_box(RED, Vector3(0, 470, 20), Vector3(430, 56, 300))
	_box(RED.darkened(0.3), Vector3(0, 440, 20), Vector3(440, 16, 310))
	# A basket in front with a jar and a loaf.
	for i in 7:
		var x := -180.0 + i * 60.0
		_tube(STEEL.darkened(0.15), [Vector3(x, 760, -390), Vector3(x, 560, -370), Vector3(x, 560, -210), Vector3(x, 760, -190)], 6, Vector3(0, 600, -290), 1.0, 5, 2)
	for y in [600.0, 680.0, 760.0]:
		_tube(STEEL.darkened(0.15), [Vector3(-190, y, -200), Vector3(-190, y, -388), Vector3(190, y, -388), Vector3(190, y, -200), Vector3(-190, y, -200)], 7, Vector3(0, 660, -290), 1.0, 5, 2)
	_tube(Color("e9a63a"), [Vector3(-90, 570, -290), Vector3(-90, 700, -290)], 58, Vector3(0, 0, 9000), 1.0, 12, 2)
	_tube(CREAM, [Vector3(-90, 702, -290), Vector3(-90, 728, -290)], 60, Vector3(0, 0, 9000), 1.0, 12, 2)
	_ball(Color("b9793a"), Vector3(80, 640, -290), Vector3(190, 120, 150), 0.2)
	# The plate off the bus.
	_box(CREAM, Vector3(0, 660, -404), Vector3(230, 150, 14))
	_box(RED, Vector3(0, 660, -400), Vector3(250, 170, 10))
	# Read from the front, so right to left here.
	for line in [[Vector3(78, 710, -414), Vector3(20, 710, -414), Vector3(52, 612, -414)],
			[Vector3(-18, 706, -414), Vector3(-70, 700, -414), Vector3(-44, 664, -414), Vector3(-74, 634, -414), Vector3(-16, 616, -414)]]:
		_tube(RED, line, 11, Vector3(0, 660, 9000), 0.6, 6, 2)
	_ball(GOLD, Vector3(WIDE - 4, 940, 20), Vector3(74, 50, 74))
	_ball(GOLD.lightened(0.3), Vector3(WIDE - 4, 968, 20), Vector3(22, 18, 22))
	return _joint(parent, "Frame")


## Four small wheels, so she can send it ahead of her.
func wheel(parent: Node3D, at: Vector3) -> Node3D:
	_tube(DARK, range(13).map(func(i): return Vector3(0, 62 * sin(TAU * i / 12.0), 62 * cos(TAU * i / 12.0))), 21, Vector3(9000, 0, 0), 1.0, 8, 2)
	for i in 3:
		var way := Vector3(0, sin(PI * i / 3.0), cos(PI * i / 3.0)) * 56.0
		_tube(STEEL, [-way, way], 9)
	return _joint(parent, "Wheel", at)
