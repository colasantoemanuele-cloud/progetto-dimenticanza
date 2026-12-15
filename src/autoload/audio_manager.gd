extends Node

## Adaptive 3-Layer Horror Music & Generative Audio Manager (ADR-013, ADR-016, W08-E).
## Layer 1: Continuous 48s FluidSynth dark ambient music (bgm_exploration.ogg) crossfading via
##          AudioStreamInteractive with oppressive industrial combat (bgm_combat.ogg).
## Layer 2: Synchronized 48s reactive tension layer (bgm_tension_layer.ogg) scaling smoothly
##          from -40 dB (Lucid) up to -10 dB as Lucidity falls or Corruption rises.
## Layer 3: Randomized anti-repeat pool of 10 atmospheric horror cues (assets/audio/ambient/amb_01..10.ogg)
##          layered ABOVE Layer 1 + Layer 2 at unpredictable 7.0s-18.0s intervals (pitch 0.88-1.08,
##          -16..-12 dB), suspended immediately during combat.

const MUSIC_EXPLORATION_PATH: String = "res://assets/audio/music/bgm_exploration.ogg"
const MUSIC_TENSION_LAYER_PATH: String = "res://assets/audio/music/bgm_tension_layer.ogg"
const MUSIC_COMBAT_PATH: String = "res://assets/audio/music/bgm_combat.ogg"
const HEARTBEAT_SILENT_DB: float = -80.0
const TENSION_SILENT_DB: float = -40.0
const TENSION_MAX_DB: float = -10.0
const AMBIENT_MIN_WAIT_SEC: float = 7.0
const AMBIENT_MAX_WAIT_SEC: float = 18.0

const AMBIENT_CUE_PATHS: Array[String] = [
	"res://assets/audio/ambient/amb_01.ogg",
	"res://assets/audio/ambient/amb_02.ogg",
	"res://assets/audio/ambient/amb_03.ogg",
	"res://assets/audio/ambient/amb_04.ogg",
	"res://assets/audio/ambient/amb_05.ogg",
	"res://assets/audio/ambient/amb_06.ogg",
	"res://assets/audio/ambient/amb_07.ogg",
	"res://assets/audio/ambient/amb_08.ogg",
	"res://assets/audio/ambient/amb_09.ogg",
	"res://assets/audio/ambient/amb_10.ogg",
]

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
signal ambient_cue_triggered(cue_index: int)

var _interactive_stream: AudioStreamInteractive = null
var _music_player: AudioStreamPlayer = null
var _tension_stream: AudioStream = null
var _tension_player: AudioStreamPlayer = null
var _ambient_cue_player: AudioStreamPlayer = null
var _heartbeat_player: AudioStreamPlayer = null
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cache: Dictionary = {}
var _ambient_cues: Array[AudioStream] = []
var _ambient_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _last_ambient_index: int = -1
var _music_volume_pct: int = 100
var _sfx_volume_pct: int = 100
var _ambient_wait_timer: float = 8.0
var _current_music_state: StringName = &"exploration"
var _mind_vice_distortion: float = 0.0
var _tension_volume_db: float = TENSION_SILENT_DB
var _heartbeat_volume_db: float = HEARTBEAT_SILENT_DB
var _is_headless: bool = false


func _ready() -> void:
	_is_headless = (DisplayServer.get_name() == "headless")
	_ambient_rng.randomize()
	_setup_interactive_music()
	_setup_tension_layer()
	_setup_ambient_cue_pool()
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


func _setup_tension_layer() -> void:
	_tension_stream = _load_audio_stream(MUSIC_TENSION_LAYER_PATH, true)
	_tension_player = AudioStreamPlayer.new()
	_tension_player.name = "ReactiveTensionLayerPlayer"
	_tension_player.stream = _tension_stream
	_tension_player.volume_db = TENSION_SILENT_DB
	add_child(_tension_player)


func _setup_ambient_cue_pool() -> void:
	_ambient_cues.clear()
	for path: String in AMBIENT_CUE_PATHS:
		var st: AudioStream = _load_audio_stream(path, false)
		if st != null:
			_ambient_cues.append(st)

	_ambient_cue_player = AudioStreamPlayer.new()
	_ambient_cue_player.name = "GenerativeAmbientCuePlayer"
	_ambient_cue_player.volume_db = -14.0
	add_child(_ambient_cue_player)
	_ambient_wait_timer = _ambient_rng.randf_range(AMBIENT_MIN_WAIT_SEC, 11.5)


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


func _process(delta: float) -> void:
	if _is_headless or _current_music_state != &"exploration" or _ambient_cues.is_empty():
		return
	if _ambient_cue_player != null and _ambient_cue_player.playing:
		return
	_ambient_wait_timer -= delta
	if _ambient_wait_timer <= 0.0:
		play_random_ambient_cue()
		_ambient_wait_timer = _ambient_rng.randf_range(AMBIENT_MIN_WAIT_SEC, AMBIENT_MAX_WAIT_SEC)


func get_ambient_cue_count() -> int:
	return _ambient_cues.size()


func get_tension_layer_stream() -> AudioStream:
	return _tension_stream


func get_tension_volume_db() -> float:
	return _tension_volume_db


func pick_next_ambient_cue_index() -> int:
	var count: int = _ambient_cues.size()
	if count <= 0:
		return -1
	if count == 1:
		return 0
	var idx: int = _ambient_rng.randi_range(0, count - 1)
	if idx == _last_ambient_index:
		idx = (idx + 1 + _ambient_rng.randi_range(0, count - 2)) % count
	return idx


func play_random_ambient_cue() -> bool:
	if _ambient_cues.is_empty() or _current_music_state != &"exploration":
		return false
	var idx: int = pick_next_ambient_cue_index()
	if idx < 0:
		return false
	_last_ambient_index = idx
	if not _is_headless and _ambient_cue_player != null:
		_ambient_cue_player.stream = _ambient_cues[idx]
		_ambient_cue_player.pitch_scale = _ambient_rng.randf_range(0.88, 1.08)
		_ambient_cue_player.volume_db = _ambient_rng.randf_range(-16.0, -12.0)
		_ambient_cue_player.play()
	ambient_cue_triggered.emit(idx)
	return true


func _load_audio_stream(path: String, enable_loop: bool) -> AudioStream:
	if not ResourceLoader.exists(path):
		return null
	var stream: AudioStream = ResourceLoader.load(path) as AudioStream
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = enable_loop
	return stream


func play_music_state(state_name: StringName) -> void:
	if state_name != &"exploration" and state_name != &"combat":
		return
	_current_music_state = state_name

	if _current_music_state == &"combat":
		if _ambient_cue_player != null and _ambient_cue_player.playing:
			_ambient_cue_player.stop()
		if _tension_player != null and _tension_player.playing:
			_tension_player.stop()
	else:
		_ambient_wait_timer = _ambient_rng.randf_range(AMBIENT_MIN_WAIT_SEC, AMBIENT_MAX_WAIT_SEC)
		if not _is_headless and _tension_player != null and _tension_stream != null and not _tension_player.playing:
			_tension_player.play()
		_update_tension_layer_volume()

	if _music_player != null and not _is_headless:
		_music_player.volume_db = -4.0 if _current_music_state == &"exploration" else -3.5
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
		var base_db: float = -4.0 if _current_music_state == &"exploration" else -3.5
		_music_player.pitch_scale = 1.0 - (_mind_vice_distortion * 0.06)
		_music_player.volume_db = base_db - (_mind_vice_distortion * 2.0)
	_update_tension_layer_volume()
	_update_heartbeat_from_intensity(_mind_vice_distortion)
	distortion_changed.emit(_mind_vice_distortion)


func _on_mind_vice_updated(_l: float, lucidity: float, _f: float, threshold: MindViceManager.ThresholdState) -> void:
	_update_tension_layer_volume()
	if threshold == MindViceManager.ThresholdState.LUCID:
		_update_heartbeat_from_intensity(0.0)
	else:
		var hb_intensity: float = clampf((60.0 - lucidity) / 60.0, 0.12, 1.0)
		_update_heartbeat_from_intensity(hb_intensity)


func _update_tension_layer_volume() -> void:
	# Layer 2 reactive tension rises smoothly from -40 dB to -10 dB as Lucidity falls OR Corruption rises
	var luc_factor: float = clampf((100.0 - MindViceManager.get_current_lucidity()) / 100.0, 0.0, 1.0)
	var cor_factor: float = clampf(MindViceManager.livello_corruzione / 100.0, 0.0, 1.0)
	var drive: float = maxf(_mind_vice_distortion, maxf(luc_factor, cor_factor))
	_tension_volume_db = lerpf(TENSION_SILENT_DB, TENSION_MAX_DB, drive)
	if _tension_player != null:
		_tension_player.volume_db = _tension_volume_db
		if not _is_headless and _current_music_state == &"exploration" and _tension_stream != null and not _tension_player.playing:
			_tension_player.play()


func _update_heartbeat_from_intensity(intensity: float) -> void:
	var clamped: float = clampf(intensity, 0.0, 1.0)
	if clamped <= 0.01:
		_heartbeat_volume_db = HEARTBEAT_SILENT_DB
	else:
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


func set_music_volume_pct(pct: int) -> void:
	_music_volume_pct = clampi(pct, 0, 100)
	var offset_db: float = linear_to_db(maxf(0.001, float(_music_volume_pct) / 100.0)) if _music_volume_pct > 0 else -80.0
	if _music_player != null:
		var base_db: float = -4.0 if _current_music_state == &"exploration" else -3.5
		_music_player.volume_db = base_db - (_mind_vice_distortion * 2.0) + offset_db
	if _tension_player != null:
		_tension_player.volume_db = _tension_volume_db + offset_db


func get_music_volume_pct() -> int:
	return _music_volume_pct


func set_sfx_volume_pct(pct: int) -> void:
	_sfx_volume_pct = clampi(pct, 0, 100)
	var sfx_db: float = linear_to_db(maxf(0.001, float(_sfx_volume_pct) / 100.0)) if _sfx_volume_pct > 0 else -80.0
	for p: AudioStreamPlayer in _sfx_players:
		if p != null:
			p.volume_db = sfx_db


func get_sfx_volume_pct() -> int:
	return _sfx_volume_pct
