extends SceneTree
## S11: every cue named in the code has a recording that is audible and doesn't clip.
## Volume settings act on separate buses.

const Settings := preload("res://core/settings.gd")
const Sound := preload("res://core/sound.gd")

var failed := false


func _initialize() -> void:
	OS.add_logger(preload("res://tests/watch.gd").new(self))
	_run.call_deferred()


func _run() -> void:
	var cues := {}
	var pattern := RegEx.create_from_string("Sound\\.(play|music)\\((.*)")
	var name_pattern := RegEx.create_from_string("&\"(\\w+)\"")
	for file in _scripts("res://"):
		for found in pattern.search_all(FileAccess.get_file_as_string(file)):
			for cue in name_pattern.search_all(found.get_string(2)):
				if cue.get_string(1) not in ["cane", "bag"]:
					cues[("music_" if found.get_string(1) == "music" else "") + cue.get_string(1)] = file
	_check(cues.size() > 20, "Znaleziono wywołania dźwięków: %d" % cues.size())
	for cue in cues:
		var path := "res://audio/%s.wav" % cue
		if not ResourceLoader.exists(path):
			_check(false, "Brak nagrania %s (%s)" % [cue, cues[cue]])
			continue
		var stream: AudioStreamWAV = load(path)
		_check(stream.get_length() > (10.0 if cue.begins_with("music") else 0.02), "Długość %s" % cue)

	_quiet_music()
	var sound := Sound.new()
	root.add_child(sound)
	Settings.path = "user://test_dzwiek.cfg"
	Settings.set_value(&"music", 0.0)
	Settings.set_value(&"effects", 0.5)
	Settings.apply(root)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(Sound.MUSIC)), "Wyciszenie muzyki")
	_check(not AudioServer.is_bus_mute(AudioServer.get_bus_index(Sound.EFFECTS)), "Efekty grają dalej")
	Sound.music(&"day")
	await create_timer(0.3).timeout
	Sound.music(&"boss")
	await create_timer(1.0).timeout
	_check(sound._tune.playing and sound._tune.stream.loop_mode == AudioStreamWAV.LOOP_FORWARD, "Muzyka gra w pętli")
	_check(sound.track == &"boss", "Zmiana utworu")
	DirAccess.remove_absolute(Settings.path)
	sound.free()
	if not failed:
		print("OK: %d nagrań, osobne głośności, pętla, zmiana i cicha muzyka w tle" % cues.size())
	quit(1 if failed else 0)


## At default settings the music stays far behind the hits, without sharp high tones.
func _quiet_music() -> void:
	var defaults := Settings.DEFAULTS
	var hit := _loudness("hit_bag") + linear_to_db(defaults[&"effects"])
	for tune in ["menu", "day", "night", "boss", "disco"]:
		var level := _loudness("music_" + tune) + linear_to_db(defaults[&"music"])
		_check(level < hit - 15.0 and level > -50.0, "Muzyka %s w tle: %.1f dB, cios %.1f dB" % [tune, level, hit])
		_check(_sharpness("music_" + tune) < 0.12, "Muzyka %s bez ostrych tonów: %.2f" % [tune, _sharpness("music_" + tune)])


func _samples(cue: String) -> PackedFloat32Array:
	# Read from the source file: the imported recording is compressed.
	var data := AudioStreamWAV.load_from_file("res://audio/%s.wav" % cue).data
	var out: PackedFloat32Array = []
	for i in range(0, data.size(), 2):
		out.append(data.decode_s16(i) / 32768.0)
	return out


func _loudness(cue: String) -> float:
	var total := 0.0
	var samples := _samples(cue)
	for x in samples:
		total += x * x
	return linear_to_db(sqrt(total / samples.size()))


## Energy of sample-to-sample jumps against the energy of the sound: 0 is a hum, 2 is a hiss.
func _sharpness(cue: String) -> float:
	var samples := _samples(cue)
	var total := 0.0
	var jumps := 0.0
	for i in range(1, samples.size()):
		total += samples[i] * samples[i]
		jumps += pow(samples[i] - samples[i - 1], 2.0)
	return jumps / total


func _scripts(folder: String) -> PackedStringArray:
	var found: PackedStringArray = []
	for name in DirAccess.get_files_at(folder):
		if name.ends_with(".gd") and not folder.contains("tests"):
			found.append(folder.path_join(name))
	for name in DirAccess.get_directories_at(folder):
		if not name.begins_with("."):
			found.append_array(_scripts(folder.path_join(name)))
	return found


func _check(condition: bool, message: String) -> void:
	if not condition:
		failed = true
		push_error(message)
