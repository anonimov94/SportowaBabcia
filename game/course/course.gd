extends Node3D

const Settings := preload("res://core/settings.gd")
const Sound := preload("res://core/sound.gd")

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
var training := false
var _track_position: Vector3
var _track_heading: float
var _track_view: Vector2


func _ready() -> void:
	if Settings.values.is_empty():
		Settings.load_file()
	Settings.apply(get_window())
	player.camera.sensitivity = Settings.get_value(&"sensitivity")
	Sound.music(&"day")
	$Dummy.hit_taken.connect(func(damage: float):
		hud.last_hit = damage
		player.camera.shake(0.3))
	if not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_update_goal()


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.25):
		hud.gamepad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		hud.gamepad = false

	if event.is_action_pressed("pause"):
		_pause(not get_tree().paused)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if get_tree().paused or (OS.has_feature("web") and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED):
			_pause(false)
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed("restart_course"):
		_pause(false)
		get_tree().reload_current_scene()
	elif event.is_action_pressed("leave_course") and get_tree().paused:
		get_viewport().set_input_as_handled()
		get_tree().paused = false
		get_tree().change_scene_to_file("res://main/main.tscn")
	elif event.is_action_pressed("toggle_training") and not get_tree().paused:
		_toggle_training()


func _toggle_training() -> void:
	training = not training
	if training:
		_track_position = player.position
		_track_heading = player.gienia.rotation.y
		_track_view = Vector2(player.camera.yaw, player.camera.pitch)
		# View the dummy from an angle so Gienia doesn't hide the target.
		player.place($Dummy.position + Vector3.LEFT * 0.98, -PI / 2, Vector2(-0.74, -0.28))
	else:
		player.place(_track_position, _track_heading, _track_view)
	hud.training = training
	_update_goal()


func _pause(paused: bool) -> void:
	get_tree().paused = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if training:
		hud.range_m = player.position.distance_to($Dummy.position)
		return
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
	target.visible = completed < LAPS and not training
	target.position = start if returning else end
	hud.lap = mini(completed + 1, LAPS)
	hud.total = LAPS
	if completed == LAPS:
		hud.objective = "Rozgrzewka ukończona!"
	elif returning:
		hud.objective = "Wróć na start"
	else:
		hud.objective = "Dobiegnij za bramę"
