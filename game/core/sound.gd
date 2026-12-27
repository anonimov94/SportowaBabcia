extends Node
## Every sound effect and tune was synthesised for the game by tools/make_audio.py.
## Without a Sound node in the scene, calls do nothing.

const MUSIC := &"Muzyka"
const EFFECTS := &"Efekty"
const VOICES := 14

static var _live: Node

var track := &""
var _tune := AudioStreamPlayer.new()
var _flat: Array[AudioStreamPlayer] = []
var _spatial: Array[AudioStreamPlayer3D] = []
var _streams := {}
var _next := 0
var _fade: Tween


func _enter_tree() -> void:
	_live = self


func _exit_tree() -> void:
	for voice in [_tune] + _flat + _spatial:
		voice.stop()
	if _live == self:
		_live = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in [MUSIC, EFFECTS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_tune.bus = MUSIC
	add_child(_tune)
	for i in VOICES:
		var flat := AudioStreamPlayer.new()
		flat.bus = EFFECTS
		add_child(flat)
		_flat.append(flat)
		var spatial := AudioStreamPlayer3D.new()
		spatial.bus = EFFECTS
		spatial.unit_size = 5.0
		spatial.max_distance = 45.0
		add_child(spatial)
		_spatial.append(spatial)


static func play(cue: StringName, at: Variant = null, volume := 0.0, spread := 0.06) -> void:
	if _live:
		_live._play(cue, at, volume, spread)


static func music(tune: StringName) -> void:
	if _live:
		_live._music(tune)


func _play(cue: StringName, at: Variant, volume: float, spread: float) -> void:
	var stream := _stream(cue)
	if not stream:
		return
	_next = (_next + 1) % VOICES
	var voice: Node = _flat[_next] if at == null else _spatial[_next]
	if at != null:
		voice.global_position = at
	voice.stream = stream
	voice.volume_db = volume
	voice.pitch_scale = randf_range(1.0 - spread, 1.0 + spread)
	voice.play()


func _music(tune: StringName) -> void:
	if tune == track:
		return
	track = tune
	if _fade:
		_fade.kill()
	_fade = create_tween()
	if _tune.playing:
		_fade.tween_property(_tune, "volume_db", -40.0, 0.5)
	_fade.tween_callback(_start)


func _start() -> void:
	_tune.stop()
	_tune.volume_db = 0.0
	if track == &"":
		return
	var stream := _stream("music_%s" % track)
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	if stream:
		_tune.stream = stream
		_tune.play()


func _stream(file: String) -> AudioStream:
	if not _streams.has(file):
		var path := "res://audio/%s.wav" % file
		_streams[file] = load(path) if ResourceLoader.exists(path) else null
	return _streams[file]
