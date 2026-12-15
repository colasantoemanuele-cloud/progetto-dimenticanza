class_name DimenticanzaDialogueBalloon
extends CanvasLayer

## Custom 640x360 gothic bio-punk Dialogue Manager 4.2.0 balloon with live DialogueFilter
## degradation and 48x48 portrait shader support (ADR-009, ADR-013, ADR-022).

signal dialogue_finished()

@onready var _panel: PanelContainer = $RootControl/BalloonPanel
@onready var _portrait_rect: TextureRect = $RootControl/BalloonPanel/HBox/PortraitFrame/PortraitRect
@onready var _speaker_label: RichTextLabel = $RootControl/BalloonPanel/HBox/TextVBox/SpeakerLabel
@onready var _line_label: RichTextLabel = $RootControl/BalloonPanel/HBox/TextVBox/LineLabel
@onready var _responses_box: VBoxContainer = $RootControl/BalloonPanel/HBox/TextVBox/ResponsesBox
@onready var _continue_hint: Label = $RootControl/BalloonPanel/HBox/TextVBox/ContinueHint

var _resource: DialogueResource = null
var _current_line: DialogueLine = null
var _extra_states: Array = []
var _is_active: bool = false
var _speaker_display_map: Dictionary = {
	"beloved": "SPEAKER_BELOVED",
	"self": "SPEAKER_SELF",
}


func _ready() -> void:
	visible = false


func set_portrait_texture(texture: Texture2D, portrait_material: Material = null) -> void:
	if _portrait_rect == null:
		return
	_portrait_rect.texture = texture
	_portrait_rect.material = portrait_material


func start(dialogue_resource: DialogueResource, title: String = "start", extra_game_states: Array = []) -> void:
	if dialogue_resource == null:
		return
	_resource = dialogue_resource
	_extra_states = extra_game_states
	_is_active = true
	visible = true
	await _advance_to_line(title)


func _advance_to_line(next_id: String) -> void:
	if _resource == null:
		_close()
		return
	var line: DialogueLine = await DialogueManager.get_next_dialogue_line(_resource, next_id, _extra_states)
	if line == null:
		_close()
		return
	_render_line(line)


func _render_line(line: DialogueLine) -> void:
	_current_line = line
	var speaker_id: String = line.character.strip_edges()
	var raw_speaker: String = String(_speaker_display_map.get(speaker_id.to_lower(), speaker_id))
	var filtered_speaker: String = DialogueFilter.filter_speaker_name(speaker_id, raw_speaker)
	var filtered_text: String = DialogueFilter.filter_line(
		line.text,
		{
			"speaker_id": speaker_id,
			"speaker_name": LocalizationManager.translate_key(raw_speaker),
		}
	)

	_speaker_label.text = filtered_speaker
	_line_label.text = filtered_text

	for child: Node in _responses_box.get_children():
		child.queue_free()

	if line.responses.size() > 0:
		_continue_hint.visible = false
		var first_button: Button = null
		for resp: DialogueResponse in line.responses:
			if not resp.is_allowed:
				continue
			var btn: Button = Button.new()
			btn.add_theme_font_size_override("font_size", 15)
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.text = "> " + DialogueFilter.filter_line(resp.text, { "speaker_id": speaker_id })
			btn.pressed.connect(_on_response_selected.bind(resp.next_id))
			_responses_box.add_child(btn)
			if first_button == null:
				first_button = btn
		if first_button != null:
			first_button.call_deferred("grab_focus")
	else:
		_continue_hint.visible = true


func _on_response_selected(next_id: String) -> void:
	if not _is_active:
		return
	_play_blip_if_available()
	await _advance_to_line(next_id)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_active or _current_line == null:
		return
	if _current_line.responses.is_empty() and (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		get_viewport().set_input_as_handled()
		_play_blip_if_available()
		_advance_to_line(_current_line.next_id)
	elif event.is_action_pressed("cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _play_blip_if_available() -> void:
	var audio_mgr: Node = get_node_or_null("/root/AudioManager")
	if audio_mgr != null and audio_mgr.has_method("play_sfx"):
		audio_mgr.call("play_sfx", &"ui_click", 0.05)


func _close() -> void:
	_is_active = false
	_current_line = null
	visible = false
	dialogue_finished.emit()


func is_balloon_active() -> bool:
	return _is_active


func get_displayed_speaker() -> String:
	return _speaker_label.text if _speaker_label != null else ""


func get_displayed_line() -> String:
	return _line_label.text if _line_label != null else ""
