class_name VsHubRefuge
extends Node2D

## Week 08 Playable Vertical Slice — The Refuge (640x360, 2D Normal Maps + Shadows + Dynamic Beloved Erasure).
## ADR-001, ADR-009, ADR-016, ADR-030 (zero free Lucidity recovery from Elena).

const BELOVED_DIALOGUE_PATH: String = "res://dialogue/vs_beloved_test.dialogue"
const CORRIDOR_SCENE_PATH: String = "res://scenes/vertical_slice/vs_sector1_corridor.tscn"
const BALLOON_SCENE: PackedScene = preload("res://scenes/ui/dialogue_balloon.tscn")

@onready var player: PlayerController = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var beloved_area: Area2D = $BelovedNpc
@onready var beloved_sprite: Sprite2D = $BelovedNpc/Sprite2D
@onready var door_area: Area2D = $DoorToCorridor
@onready var gaslamp_light: PointLight2D = $GaslampLight
@onready var glitch_rect: ColorRect = $GlitchLayer/GlitchRect
@onready var fade_rect: ColorRect = $FadeLayer/FadeRect
@onready var obols_label: Label = $HudLayer/TopBar/ObolsLabel
@onready var objective_label: Label = $HudLayer/ObjectiveLabel
@onready var prompt_label: Label = $HudLayer/PromptLabel

var _active_balloon: DimenticanzaDialogueBalloon = null
var _last_portrait_material: ShaderMaterial = null
var _lamp_time: float = 0.0
var _transitioning: bool = false


func _ready() -> void:
	VerticalSliceBootstrap.ensure_initialized()
	_setup_visual_textures()

	player.add_to_group("player")
	player.interacted_with.connect(_on_player_interacted)
	player.step_taken.connect(_on_player_step)
	beloved_area.add_to_group("interactable")
	door_area.add_to_group("interactable")

	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)
	if not GameState.obols_changed.is_connected(_on_obols_changed):
		GameState.obols_changed.connect(_on_obols_changed)

	AudioManager.play_music_state(&"exploration")
	_refresh_hud_and_shaders()
	_fade_in()


func _setup_visual_textures() -> void:
	player_sprite.texture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/sprites/player_sheet.png",
		"res://assets/art/sprites/player_sheet_n.png"
	)
	beloved_sprite.texture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/sprites/beloved_npc.png",
		"res://assets/art/sprites/beloved_npc_n.png"
	)

	var tiles_ct: CanvasTexture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/tiles/sector1_tileset.png",
		"res://assets/art/tiles/sector1_tileset_n.png"
	)
	var floor_sprite: Sprite2D = get_node_or_null("FloorTiles") as Sprite2D
	if floor_sprite != null:
		floor_sprite.texture = tiles_ct
	var wall_sprite: Sprite2D = get_node_or_null("TopWallTiles") as Sprite2D
	if wall_sprite != null:
		wall_sprite.texture = tiles_ct


func _process(delta: float) -> void:
	_lamp_time += delta
	if gaslamp_light != null:
		gaslamp_light.energy = 1.42 + sin(_lamp_time * 5.2) * 0.07 + cos(_lamp_time * 11.7) * 0.04
	_update_context_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_L:
			var next_loc: String = "it" if LocalizationManager.get_current_locale() == "en" else "en"
			LocalizationManager.set_locale(next_loc)
			AudioManager.play_sfx(&"ui_click", 0.04)
			_refresh_hud_and_shaders()


func _update_context_prompt() -> void:
	if prompt_label == null:
		return
	if _active_balloon != null or _transitioning:
		prompt_label.visible = false
		return
	var target: Node = player.get_nearest_interactable()
	if target == beloved_area:
		var speaker_name: String = DialogueFilter.filter_speaker_name("beloved", "SPEAKER_BELOVED")
		var clean_name: String = "???" if DialogueFilter.is_speaker_forgotten("beloved") else speaker_name
		prompt_label.text = "%s  (%s)" % [LocalizationManager.translate_key("UI_INTERACT_PROMPT"), clean_name]
		prompt_label.visible = true
	elif target == door_area:
		prompt_label.text = LocalizationManager.translate_key("UI_DOOR_TO_CORRIDOR")
		prompt_label.visible = true
	else:
		prompt_label.visible = false


func _on_player_step() -> void:
	AudioManager.play_sfx(&"step", 0.08)


func _on_player_interacted(target: Node) -> void:
	if _transitioning or _active_balloon != null:
		return
	if target == beloved_area:
		await interact_with_beloved()
	elif target == door_area:
		_enter_sector1_corridor()


func interact_with_beloved() -> DimenticanzaDialogueBalloon:
	if _active_balloon != null:
		return _active_balloon

	player.set_movement_enabled(false)
	AudioManager.play_sfx(&"dialogue_blip", 0.04)

	var balloon: DimenticanzaDialogueBalloon = BALLOON_SCENE.instantiate() as DimenticanzaDialogueBalloon
	add_child(balloon)
	_active_balloon = balloon

	var forgotten: bool = DialogueFilter.is_speaker_forgotten("beloved")
	var erasure_val: float = 1.0 if forgotten else 0.0
	_last_portrait_material = VerticalSliceBootstrap.make_erasure_material(erasure_val)
	var portrait_tex: Texture2D = ResourceLoader.load("res://assets/art/portraits/portrait_beloved.png") as Texture2D
	balloon.set_portrait_texture(portrait_tex, _last_portrait_material)
	balloon.dialogue_finished.connect(_on_beloved_dialogue_finished)

	var dlg: DialogueResource = ResourceLoader.load(BELOVED_DIALOGUE_PATH) as DialogueResource
	await balloon.start(dlg, "start")
	return balloon


func _on_beloved_dialogue_finished() -> void:
	if _active_balloon != null and is_instance_valid(_active_balloon):
		_active_balloon.queue_free()
	_active_balloon = null
	player.set_movement_enabled(true)
	_refresh_hud_and_shaders()


func _enter_sector1_corridor() -> void:
	if _transitioning:
		return
	_transitioning = true
	player.set_movement_enabled(false)
	AudioManager.play_sfx(&"ui_click", 0.05)

	if fade_rect != null and DisplayServer.get_name() != "headless":
		var tw: Tween = create_tween()
		tw.tween_property(fade_rect, "color:a", 1.0, 0.28)
		await tw.finished
	get_tree().change_scene_to_file(CORRIDOR_SCENE_PATH)


func _fade_in() -> void:
	if fade_rect == null:
		return
	if DisplayServer.get_name() == "headless":
		fade_rect.color.a = 0.0
		return
	fade_rect.color.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, 0.35)


func _on_mind_vice_updated(_l: float, _luc: float, _f: float, _t: MindViceManager.ThresholdState) -> void:
	_refresh_hud_and_shaders()


func _on_obols_changed(_amount: int) -> void:
	_refresh_hud_and_shaders()


func _refresh_hud_and_shaders() -> void:
	if obols_label != null:
		obols_label.text = "OBOLS: %d  |  [L] %s" % [GameState.obols, LocalizationManager.get_current_locale().to_upper()]
	if objective_label != null:
		var obj_key: String = "UI_HUD_REFUGE_HOLLOW" if DialogueFilter.is_speaker_forgotten("beloved") else "UI_HUD_REFUGE"
		objective_label.text = LocalizationManager.translate_key(obj_key)

	var intensity: float = VerticalSliceBootstrap.compute_glitch_intensity()
	AudioManager.set_mind_vice_distortion(intensity)
	if glitch_rect != null and glitch_rect.material is ShaderMaterial:
		(glitch_rect.material as ShaderMaterial).set_shader_parameter("intensity", intensity)


func get_last_portrait_material() -> ShaderMaterial:
	return _last_portrait_material
