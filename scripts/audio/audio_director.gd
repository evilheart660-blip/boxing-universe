class_name BxAudio
extends Node
## Dynamic audio director. No commentary channel exists by design:
## only SFX, crowd, music, and voice/referee buses.
## All sounds are synthesized in code (original, license-free) unless
## an audio file is present under res://assets/audio/.

const BUSES := ["Music", "SFX", "Crowd", "Voice"]

var sfx_players: Array = []
var crowd_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var _crowd_energy: float = 0.35
var _crowd_target: float = 0.35
var _sfx_streams: Dictionary = {}
var _crowd_stream: AudioStream
var _music_stream: AudioStream
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 4242
	_ensure_buses()
	for i in range(6):
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		sfx_players.append(p)
	crowd_player = AudioStreamPlayer.new()
	crowd_player.bus = "Crowd"
	add_child(crowd_player)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	add_child(music_player)
	_sfx_streams["punch_light"] = _make_tone(180.0, 0.08, 0.55, "noise")
	_sfx_streams["punch_heavy"] = _make_tone(110.0, 0.16, 0.85, "noise")
	_sfx_streams["block"] = _make_tone(320.0, 0.06, 0.35, "noise")
	_sfx_streams["miss"] = _make_tone(700.0, 0.05, 0.18, "noise")
	_sfx_streams["bell"] = _make_tone(880.0, 0.9, 0.7, "bell")
	_sfx_streams["down"] = _make_tone(70.0, 0.5, 0.9, "thud")
	_sfx_streams["ui"] = _make_tone(520.0, 0.05, 0.25, "bell")
	_crowd_stream = _make_crowd(2.0)
	_music_stream = _make_music(4.0)
	crowd_player.stream = _crowd_stream
	crowd_player.volume_db = -12.0
	crowd_player.play()
	music_player.stream = _music_stream
	music_player.volume_db = -16.0
	music_player.play()


func _ensure_buses() -> void:
	for b in BUSES:
		if AudioServer.get_bus_index(b) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)


func _make_tone(freq: float, dur: float, amp: float, kind: String) -> AudioStreamWAV:
	var sr := 22050
	var n := int(sr * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / sr
		var env := exp(-t * (6.0 / max(0.02, dur)))
		var s := 0.0
		match kind:
			"noise":
				s = _rng.randf_range(-1.0, 1.0) * 0.6 + sin(TAU * freq * t) * 0.4
			"bell":
				s = sin(TAU * freq * t) * 0.6 + sin(TAU * freq * 2.76 * t) * 0.3 + sin(TAU * freq * 5.4 * t) * 0.1
			"thud":
				s = sin(TAU * (freq + 30.0 * exp(-t * 8.0)) * t)
			_:
				s = sin(TAU * freq * t)
		var v := clampf(s * amp * env, -1.0, 1.0)
		var iv := int(v * 32767.0)
		data.encode_s16(i * 2, iv)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.stereo = false
	w.data = data
	return w


func _make_crowd(dur: float) -> AudioStreamWAV:
	var sr := 11025
	var n := int(sr * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var lp := 0.0
	for i in range(n):
		var nz := _rng.randf_range(-1.0, 1.0)
		lp = lp * 0.92 + nz * 0.08
		var s := clampf(lp * 1.6, -1.0, 1.0)
		data.encode_s16(i * 2, int(s * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w


func _make_music(dur: float) -> AudioStreamWAV:
	var sr := 11025
	var n := int(sr * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var notes := [110.0, 146.83, 164.81, 130.81]
	for i in range(n):
		var t := float(i) / sr
		var beat := fmod(t, dur / 8.0) / (dur / 8.0)
		var idx := int(t / (dur / 4.0)) % notes.size()
		var env := exp(-beat * 3.0)
		var s := sin(TAU * notes[idx] * t) * 0.4 * env + sin(TAU * notes[idx] * 2.0 * t) * 0.15 * env
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = sr
	w.stereo = false
	w.data = data
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w


func play_sfx(name: String, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	var s: AudioStream = _sfx_streams.get(name, null)
	if s == null:
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = s
			p.pitch_scale = pitch
			p.volume_db = vol_db
			p.play()
			return
	var first: AudioStreamPlayer = sfx_players[0]
	first.stream = s
	first.pitch_scale = pitch
	first.volume_db = vol_db
	first.play()


func on_punch(punch: Dictionary, blocked: bool, hit: bool) -> void:
	var dmg: float = punch.get("damage", 5.0)
	if blocked:
		play_sfx("block", 1.0 + _rng.randf_range(-0.08, 0.08), -2.0)
	elif hit:
		play_sfx("punch_heavy" if dmg >= 10.0 else "punch_light", 1.0 + _rng.randf_range(-0.1, 0.1), 0.0)
	else:
		play_sfx("miss", 1.0, -4.0)
	_crowd_target = 0.55 if hit and dmg >= 10.0 else 0.4


func on_knockdown() -> void:
	play_sfx("down", 1.0, 2.0)
	_crowd_target = 1.0


func on_bell() -> void:
	play_sfx("bell", 1.0, 0.0)
	_crowd_target = 0.6


func on_ui() -> void:
	play_sfx("ui", 1.0, -6.0)


func set_crowd_energy(v: float) -> void:
	_crowd_target = clampf(v, 0.0, 1.0)


func apply_volumes(settings: Dictionary) -> void:
	_set_bus("Music", float(settings.get("music", 0.8)))
	_set_bus("SFX", float(settings.get("sfx", 1.0)))
	_set_bus("Crowd", float(settings.get("crowd", 0.8)))
	_set_bus("Voice", float(settings.get("voice", 1.0)))


func _set_bus(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, linear <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(clampf(linear, 0.001, 1.0)))


func _process(delta: float) -> void:
	_t += delta
	_crowd_energy = lerpf(_crowd_energy, _crowd_target, clampf(delta * 1.5, 0.0, 1.0))
	if crowd_player:
		crowd_player.volume_db = lerpf(-30.0, -6.0, _crowd_energy)
	if music_player:
		music_player.volume_db = -16.0 + sin(_t * 0.25) * 1.5
