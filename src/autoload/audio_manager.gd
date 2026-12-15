extends Node

## Adaptive Audio Manager using Godot 4.8 native AudioStreamInteractive (ADR-013, ADR-016).
## Seamlessly crossfades synchronized 84 BPM Exploration <-> Combat scores and plays layered SFX.

const MUSIC_EXPLORATION_PATH: String = "res://assets/audio/music/bgm_exploration.ogg"
const MUSIC_COMBAT_PATH: String = "res://assets/audio/music/bgm_combat.ogg"

const SFX_PATHS: Dictionary = {
	&"step": "res://assets/audio/sfx/sfx_step.wav",
	&"ui_click": "res://assets/audio/sfx/sfx_ui_click.wav",
	&"etcher_save": "res://assets/audio/sfx/sfx_etcher_save.wav",
	&"hit_flesh": "res://assets/audio/sfx/sfx_hit_flesh.wav",
	&"part_break": "res://assets/audio/sfx/sfx_part_break.wav",
	&"overcast_burn": "res://assets/audio/sfx/sfx_overcast_burn.wav",
	&"dialogue_blip": "res://assets/audio/sfx/sfx_dialogue_blip.wav",
}

signal music_state_changed(new_state: StringName)
signal distortion_changed(intensity: float)

var _interactive_stream: AudioStreamInteractive = null
var _music_player: AudioStreamPlayer = null
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cache: Dictionary = {}
var _current_music_state: StringName = &"exploration"
var _mind_vice_distortion: float = 0.0
var _is_headless: bool = false


func _ready() -> void:
	_is_headless = (DisplayServer.get_name() == "headless")
	_setup_interactive_music()
	_setup_sfx_pool()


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
	# Synchronized crossfade between Exploration <-> Combat (0.8s, zero clicks)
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
		# Subtle uneasy detune & volume pressure as Lucidity collapses
		_music_player.pitch_scale = 1.0 - (_mind_vice_distortion * 0.08)
		_music_player.volume_db = -4.0 - (_mind_vice_distortion * 2.5)
	distortion_changed.emit(_mind_vice_distortion)


func get_mind_vice_distortion() -> float:
	return _mind_vice_distortion
