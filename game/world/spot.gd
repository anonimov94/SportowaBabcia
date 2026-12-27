extends Marker3D
## Something Gienia can use from close by. main.gd picks the nearest enabled one.

signal used

var label := ""
var radius := 1.4
var enabled := false


static func create(parent: Node3D, text: String, at: Vector3, reach := 1.4) -> Marker3D:
	var spot := new()
	spot.label = text
	spot.radius = reach
	spot.position = at
	parent.add_child(spot)
	return spot
