extends Node

## Adaptive Audio Manager using Godot 4.8 native AudioStreamInteractive (ADR-013, ADR-016).
## Seamlessly crossfades dark ambient Exploration <-> minimalist Industrial Combat beds,
## drives a dynamic Mind Vice Heartbeat layer (CRACKED / FRACTURED / COLLAPSE), and plays layered SFX.

const MUSIC_EXPLORATION_PATH: String = "res://assets/audio/music/bgm_exploration.ogg"
const MUSIC_COMBAT_PATH: String = "res://assets/audio/music/bgm_combat.ogg"
const HEARTBEAT_SILENT_DB: float = -80.0

const SFX_PATHS: Dictionary = {
	&"step": "res://assets/audio/sfx/sfx_step.wav",
	&"ui_click": "res://assets/audio/sfx/sfx_ui_click.wav",
	&"etcher_save": "res://assets/audio/sfx/sfx_etcher_save.wav",
	&"hit_flesh": "res://assets/audio/sfx/sfx_hit_flesh.wav",
	&"part_break": "res://assets/audio/sfx/sfx_part_break.wav",
	&"overcast_burn": "res://assets/audio/sfx/sfx_overcast_burn.wav",
	&"dialogue_blip": "res://assets/audio/sfx/sfx_dialogue_blip.wav",
	&"heartbeat": "res://assets/audio/sfx/sfx_heartbeat.wav",
	&"miss": "res://assets/audio/sfx/sfx_miss.wav",
}

signal music_state_changed(new_state: StringName)
signal distortion_changed(intensity: float)

var _interactive_stream: AudioStreamInteractive = null
var _music_player: AudioStreamPlayer = null
var _heartbeat_player: AudioStreamPlayer = null
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cache: Dictionary = {}
var _current_music_state: StringName = &"exploration"
var _mind_vice_distortion: float = 0.0
var _heartbeat_volume_db: float = HEARTBEAT_SILENT_DB
var _is_headless: bool = false


func _ready() -> void:
	_is_headless = (DisplayServer.get_name() == "headless")
	_setup_interactive_music()
	_setup_sfx_pool()
	_setup_heartbeat_layer()
	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)


func _setup_interactive_music() -> void:
	_interactive_stream = AudioStreamInteractive.new()
	_interactive_stream.clip_count = 2

	var exp_stream: AudioStream = _load_audio_stream(MUSIC_EXPLORATION_PATH, true)
	var cbt_stream: AudioStream = _load_audio_stream(MUSIC_COMBAT_PATH, true)

	_interactive_stream.set_clip_name(0, &"exploration")
	if exp_stream != null:
		_interactive_stream.set_clip_stream(0, exp_stream)
	_interactive_stream.set_clip_auto_advance(0, AudioStreamInteractive.AUTO_ADVANCE_DISABLED)

	_interactive_stream.set_clip_name(1, &"combat")
	if cbt_stream != null:
		_interactive_stream.set_clip_stream(1, cbt_stream)
	_interactive_stream.set_clip_auto_advance(1, AudioStreamInteractive.AUTO_ADVANCE_DISABLED)

	_interactive_stream.initial_clip = 0
	# Synchronized crossfade between Exploration <-> Combat (0.8s, zero clicks).
	# External OST .ogg drop-in files at MUSIC_COMBAT_PATH work automatically without code changes.
	_interactive_stream.add_transition(
		0, 1,
		AudioStreamInteractive.TRANSITION_FROM_TIME_IMMEDIATE,
		AudioStreamInteractive.TRANSITION_TO_TIME_SAME_POSITION,
		AudioStreamInteractive.FADE_CROSS,
		0.8
	)
	_interactive_stream.add_transition(
		1, 0,
		AudioStreamInteractive.TRANSITION_FROM_TIME_IMMEDIATE,
		AudioStreamInteractive.TRANSITION_TO_TIME_SAME_POSITION,
		AudioStreamInteractive.FADE_CROSS,
		0.8
	)

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "InteractiveMusicPlayer"
	_music_player.stream = _interactive_stream
	_music_player.volume_db = -4.0
	add_child(_music_player)


func _setup_sfx_pool() -> void:
	for sfx_key: Variant in SFX_PATHS.keys():
		var path: String = String(SFX_PATHS[sfx_key])
		var stream: AudioStream = _load_audio_stream(path, false)
		if stream != null:
			_sfx_cache[sfx_key] = stream

	for i: int in range(6):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.name = "SfxPlayer_%d" % i
		p.volume_db = -2.0
		add_child(p)
		_sfx_players.append(p)


func _setup_heartbeat_layer() -> void:
	_heartbeat_player = AudioStreamPlayer.new()
	_heartbeat_player.name = "MindViceHeartbeatPlayer"
	_heartbeat_player.volume_db = HEARTBEAT_SILENT_DB
	var hb_stream: AudioStream = _sfx_cache.get(&"heartbeat", null) as AudioStream
	if hb_stream is AudioStreamWAV:
		var wav_copy: AudioStreamWAV = hb_stream.duplicate() as AudioStreamWAV
		wav_copy.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav_copy.loop_begin = 0
		var bytes_per_sample: int = 2 if wav_copy.format == AudioStreamWAV.FORMAT_16_BITS else 1
		var ch_count: int = 2 if wav_copy.stereo else 1
		wav_copy.loop_end = int(wav_copy.data.size() / maxi(1, bytes_per_sample * ch_count))
		_heartbeat_player.stream = wav_copy
	elif hb_stream != null:
		_heartbeat_player.stream = hb_stream
	add_child(_heartbeat_player)
	if not _is_headless and _heartbeat_player.stream != null:
		_heartbeat_player.play()


func _load_audio_stream(path: String, enable_loop: bool) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = ResourceLoader.load(path) as AudioStream
	if enable_loop and stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	return stream


func play_music_state(state_name: StringName) -> void:
	if state_name != &"exploration" and state_name != &"combat":
		return
	_current_music_state = state_name

	if _music_player != null and not _is_headless:
		if not _music_player.playing:
			_music_player.play()
		var playback: AudioStreamPlayback = _music_player.get_stream_playback()
		if playback is AudioStreamPlaybackInteractive:
			(playback as AudioStreamPlaybackInteractive).switch_to_clip_by_name(state_name)

	music_state_changed.emit(_current_music_state)


func get_current_music_state() -> StringName:
	return _current_music_state


func get_interactive_stream() -> AudioStreamInteractive:
	return _interactive_stream


func play_sfx(sfx_id: StringName, pitch_variance: float = 0.06) -> bool:
	if not _sfx_cache.has(sfx_id):
		return false
	if _is_headless:
		return true

	for p: AudioStreamPlayer in _sfx_players:
		if not p.playing:
			p.stream = _sfx_cache[sfx_id] as AudioStream
			p.pitch_scale = 1.0 + randf_range(-pitch_variance, pitch_variance)
			p.play()
			return true
	return false


func set_mind_vice_distortion(intensity: float) -> void:
	_mind_vice_distortion = clampf(intensity, 0.0, 1.0)
	if _music_player != null:
		_music_player.pitch_scale = 1.0 - (_mind_vice_distortion * 0.08)
		_music_player.volume_db = -4.0 - (_mind_vice_distortion * 2.5)
	_update_heartbeat_from_intensity(_mind_vice_distortion)
	distortion_changed.emit(_mind_vice_distortion)


func _on_mind_vice_updated(_l: float, lucidity: float, _f: float, threshold: MindViceManager.ThresholdState) -> void:
	if threshold == MindViceManager.ThresholdState.LUCID:
		_update_heartbeat_from_intensity(0.0)
	else:
		var hb_intensity: float = clampf((60.0 - lucidity) / 60.0, 0.12, 1.0)
		_update_heartbeat_from_intensity(hb_intensity)


func _update_heartbeat_from_intensity(intensity: float) -> void:
	var clamped: float = clampf(intensity, 0.0, 1.0)
	if clamped <= 0.01:
		_heartbeat_volume_db = HEARTBEAT_SILENT_DB
	else:
		# Smoothly emerges from -22 dB (CRACKED) up to -3 dB (FRACTURED / COLLAPSE)
		_heartbeat_volume_db = lerpf(-22.0, -3.0, clamped)
	if _heartbeat_player != null:
		_heartbeat_player.volume_db = _heartbeat_volume_db
		_heartbeat_player.pitch_scale = lerpf(1.0, 1.38, clamped)
		if not _is_headless and clamped > 0.01 and not _heartbeat_player.playing and _heartbeat_player.stream != null:
			_heartbeat_player.play()


func get_mind_vice_distortion() -> float:
	return _mind_vice_distortion


func get_heartbeat_volume_db() -> float:
	return _heartbeat_volume_db


func is_heartbeat_audible() -> bool:
	return _heartbeat_volume_db > -60.0
