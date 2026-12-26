extends Node3D

const LAPS := 3
const RADIUS := 1.45

@onready var player := $Player
@onready var target := $Target
@onready var hud := $HUD
@onready var start: Vector3 = player.position
@onready var end: Vector3 = target.position

var completed := 0
var returning := false
var elapsed := 0.0
var started := false


func _ready() -> void:
	if not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_goal()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_pause(not get_tree().paused)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_pause(false)
	elif event.is_action_pressed("restart_course"):
		_pause(false)
		get_tree().reload_current_scene()
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.25):
		hud.gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		hud.gamepad = false


func _pause(paused: bool) -> void:
	get_tree().paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if get_tree().paused or completed == LAPS:
		return
	if not started:
		started = player.position.distance_to(start) > 0.01
		if not started:
			return
	elapsed += delta
	hud.seconds = elapsed
	if player.position.distance_to(target.position) < RADIUS:
		if returning:
			completed += 1
		returning = not returning
		_update_goal()


func _update_goal() -> void:
	target.visible = completed < LAPS
	target.position = start if returning else end
	hud.lap = mini(completed + 1, LAPS)
	hud.total = LAPS
	if completed == LAPS:
		hud.objective = "Rozgrzewka ukończona!"
	elif returning:
		hud.objective = "Wróć na start"
	else:
		hud.objective = "Dobiegnij za bramę"
