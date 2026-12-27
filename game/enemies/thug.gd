extends "res://player/visual/gienia.gd"

const ThugMesh := preload("res://enemies/thug_mesh.gd")

var kind := &"napastnik"


func _model() -> Model:
	return ThugMesh.new(kind)
