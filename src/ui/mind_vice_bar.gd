class_name MindViceBar
extends Control

## Graybox 640x360 crisp pixel widget displaying The Mind Vice 3-force bar (ADR-013).
## Left: Corruption/Dissociation (crimson-violet), Center: Lucidity (amber/ivory), Right: Void/Oblivion (obsidian).

const COLOR_CORRUPTION: Color = Color(0.56, 0.08, 0.24, 1.0)
const COLOR_LUCID: Color = Color(0.87, 0.75, 0.44, 1.0)
const COLOR_CRACKED: Color = Color(0.76, 0.56, 0.24, 1.0)
const COLOR_FRACTURED: Color = Color(0.74, 0.26, 0.16, 1.0)
const COLOR_COLLAPSE: Color = Color(0.28, 0.16, 0.18, 1.0)
const COLOR_STRESS_BG: Color = Color(0.18, 0.15, 0.16, 1.0)
const COLOR_OBLIVION: Color = Color(0.03, 0.03, 0.04, 1.0)

@onready var _bar_track: Control = $VBox/BarFrame/BarTrack
@onready var _corruption_rect: ColorRect = $VBox/BarFrame/BarTrack/CorruptionRect
@onready var _lucidity_rect: ColorRect = $VBox/BarFrame/BarTrack/LucidityRect
@onready var _oblivion_rect: ColorRect = $VBox/BarFrame/BarTrack/OblivionRect
@onready var _status_label: Label = $VBox/StatusLabel

var _last_left: float = 0.0
var _last_lucidity: float = 100.0
var _last_forgetfulness: float = 0.0
var _last_threshold: int = MindViceManager.ThresholdState.LUCID


func _ready() -> void:
	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)
	if not resized.is_connected(_refresh_geometry):
		resized.connect(_refresh_geometry)
	apply_vice_state(
		MindViceManager.get_left_pressure(),
		MindViceManager.get_current_lucidity(),
		MindViceManager.cap_dimenticanza,
		MindViceManager.get_threshold()
	)


func _on_mind_vice_updated(
	left_pressure: float,
	lucidity: float,
	forgetfulness: float,
	threshold: MindViceManager.ThresholdState
) -> void:
	apply_vice_state(left_pressure, lucidity, forgetfulness, threshold)


func apply_vice_state(
	left_pressure: float,
	lucidity: float,
	forgetfulness: float,
	threshold: int
) -> void:
	_last_left = clampf(left_pressure, 0.0, 100.0)
	_last_lucidity = clampf(lucidity, 0.0, 100.0)
	_last_forgetfulness = clampf(forgetfulness, 0.0, 100.0)
	_last_threshold = threshold

	if _status_label != null:
		var state_text: String = MindViceManager.get_threshold_label(threshold as MindViceManager.ThresholdState)
		_status_label.text = "MIND VICE [%s]  COR:%d%% | LUC:%d%% | VOID:%d%%" % [
			state_text,
			int(round(_last_left)),
			int(round(_last_lucidity)),
			int(round(_last_forgetfulness)),
		]

	if _corruption_rect != null:
		_corruption_rect.color = COLOR_CORRUPTION
	if _oblivion_rect != null:
		_oblivion_rect.color = COLOR_OBLIVION
	if _lucidity_rect != null:
		match threshold:
			MindViceManager.ThresholdState.LUCID:
				_lucidity_rect.color = COLOR_LUCID
			MindViceManager.ThresholdState.CRACKED:
				_lucidity_rect.color = COLOR_CRACKED
			MindViceManager.ThresholdState.FRACTURED:
				_lucidity_rect.color = COLOR_FRACTURED
			_:
				_lucidity_rect.color = COLOR_COLLAPSE

	_refresh_geometry()


func _refresh_geometry() -> void:
	if _bar_track == null or _corruption_rect == null or _lucidity_rect == null or _oblivion_rect == null:
		return

	var track_w: float = _bar_track.size.x
	if track_w <= 0.0:
		track_w = maxf(260.0, custom_minimum_size.x - 4.0)
	var track_h: float = _bar_track.size.y
	if track_h <= 0.0:
		track_h = 12.0

	var left_w: float = floorf(track_w * (_last_left / 100.0))
	var right_w: float = floorf(track_w * (_last_forgetfulness / 100.0))
	var luc_w: float = floorf(track_w * (_last_lucidity / 100.0))
	var max_luc_w: float = maxf(0.0, track_w - left_w - right_w)
	luc_w = minf(luc_w, max_luc_w)

	_corruption_rect.position = Vector2(0.0, 0.0)
	_corruption_rect.size = Vector2(left_w, track_h)

	_lucidity_rect.position = Vector2(left_w, 0.0)
	_lucidity_rect.size = Vector2(luc_w, track_h)

	_oblivion_rect.position = Vector2(track_w - right_w, 0.0)
	_oblivion_rect.size = Vector2(right_w, track_h)


func get_status_text() -> String:
	return _status_label.text if _status_label != null else ""


func get_segment_ratios() -> Dictionary:
	return {
		"left_pressure": _last_left,
		"lucidity": _last_lucidity,
		"forgetfulness": _last_forgetfulness,
		"threshold": _last_threshold,
	}
