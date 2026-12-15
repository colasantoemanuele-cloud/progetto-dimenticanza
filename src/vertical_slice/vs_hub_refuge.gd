class_name VsHubRefuge
extends Node2D

## Week 08-C Playable Vertical Slice — The Refuge (640x360).
## Non-repeating gothic floor & wall tileset, recessed steel-and-stone arch portal,
## bio-punk horror props with collisions & LightOccluder2D, 3-tier WorldInteractables,
## Readable 2D Normal-Map Lighting + Zero-HUD + StatusMenu + Elena trust/erasure payoff.

const BELOVED_DIALOGUE_PATH: String = "res://dialogue/vs_beloved_test.dialogue"
const CORRIDOR_SCENE_PATH: String = "res://scenes/vertical_slice/vs_sector1_corridor.tscn"
const BALLOON_SCENE: PackedScene = preload("res://scenes/ui/dialogue_balloon.tscn")

@onready var player: PlayerController = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var tile_grid_root: Node2D = $TileGridRoot
@onready var beloved_area: Area2D = $BelovedNpc
@onready var beloved_sprite: Sprite2D = $BelovedNpc/Sprite2D
@onready var door_area: Area2D = $DoorToCorridor
@onready var gaslamp_light: PointLight2D = $GaslampLight
@onready var glitch_rect: ColorRect = $GlitchLayer/GlitchRect
@onready var fade_rect: ColorRect = $FadeLayer/FadeRect
@onready var prompt_label: Label = $HudLayer/PromptLabel
@onready var inspect_hint_label: Label = get_node_or_null("HudLayer/InspectHintLabel") as Label
@onready var inspect_panel: PanelContainer = $HudLayer/InspectPanel
@onready var inspect_title_label: Label = $HudLayer/InspectPanel/InspectVBox/InspectTitleLabel
@onready var inspect_body_label: Label = $HudLayer/InspectPanel/InspectVBox/InspectBodyLabel
@onready var status_menu: StatusMenu = $StatusMenuLayer/StatusMenu

var _active_balloon: DimenticanzaDialogueBalloon = null
var _last_portrait_material: ShaderMaterial = null
var _lamp_time: float = 0.0
var _transitioning: bool = false
var _inspect_open: bool = false
var _intro_hint_timer: float = 0.0


func _ready() -> void:
	VerticalSliceBootstrap.ensure_initialized()
	_setup_visual_textures()

	player.add_to_group("player")
	player.interacted_with.connect(_on_player_interacted)
	player.step_taken.connect(_on_player_step)
	beloved_area.add_to_group("interactable")
	door_area.add_to_group("interactable")

	if status_menu != null:
		status_menu.menu_opened.connect(_on_status_menu_opened)
		status_menu.menu_closed.connect(_on_status_menu_closed)

	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)

	AudioManager.play_music_state(&"exploration")
	if inspect_hint_label != null and DisplayServer.get_name() != "headless" and not bool(GameState.get_narrative_flag(&"refuge_inspect_hint_shown", false)):
		GameState.set_narrative_flag(&"refuge_inspect_hint_shown", true)
		inspect_hint_label.visible = true
		_intro_hint_timer = 4.0
	_refresh_atmosphere()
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
	VsRoomBuilder.build_tile_grid(tile_grid_root, tiles_ct, VsRoomBuilder.get_refuge_tile_grid())

	var props_ct: CanvasTexture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/props/sector1_props.png",
		"res://assets/art/props/sector1_props_n.png"
	)
	_apply_props_normal_map(self, props_ct)


func _apply_props_normal_map(node: Node, props_ct: CanvasTexture) -> void:
	if node is Sprite2D:
		var sp: Sprite2D = node as Sprite2D
		if sp.texture != null and sp.texture.resource_path.ends_with("sector1_props.png"):
			sp.texture = props_ct
	for child: Node in node.get_children():
		_apply_props_normal_map(child, props_ct)


func _process(delta: float) -> void:
	_lamp_time += delta
	if gaslamp_light != null:
		gaslamp_light.energy = 1.35 + sin(_lamp_time * 5.2) * 0.06 + cos(_lamp_time * 11.7) * 0.03
	if _intro_hint_timer > 0.0 and inspect_hint_label != null:
		_intro_hint_timer -= delta
		if _intro_hint_timer <= 0.0:
			inspect_hint_label.visible = false
	_update_context_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if _inspect_open:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
			close_inspect_panel()
			get_viewport().set_input_as_handled()
		return
	if _transitioning or _active_balloon != null:
		return
	if event.is_action_pressed("toggle_status_menu") and status_menu != null:
		status_menu.toggle_menu()
		get_viewport().set_input_as_handled()


func _on_status_menu_opened() -> void:
	player.set_movement_enabled(false)


func _on_status_menu_closed() -> void:
	if _active_balloon == null and not _transitioning and not _inspect_open:
		player.set_movement_enabled(true)


func _update_context_prompt() -> void:
	if prompt_label == null:
		return
	if _active_balloon != null or _transitioning or _inspect_open or (status_menu != null and status_menu.is_menu_open()):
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
	elif target is WorldInteractable:
		prompt_label.text = (target as WorldInteractable).get_prompt_text()
		prompt_label.visible = true
	else:
		prompt_label.visible = false


func _on_player_step() -> void:
	# W08-D: Exploration footsteps silenced to preserve desolate dark ambient immersion.
	pass


func _on_player_interacted(target: Node) -> void:
	if _transitioning or _active_balloon != null or _inspect_open or (status_menu != null and status_menu.is_menu_open()):
		return
	if target == beloved_area:
		await interact_with_beloved()
	elif target == door_area:
		_enter_sector1_corridor()
	elif target is WorldInteractable:
		interact_with_world_interactable(target as WorldInteractable)


func interact_with_world_interactable(target: WorldInteractable) -> Dictionary:
	if target == null:
		return {}
	var res: Dictionary = target.interact()
	if inspect_panel != null and not String(res.get("text", "")).is_empty():
		inspect_title_label.text = String(res.get("title", ""))
		inspect_body_label.text = String(res.get("text", ""))
		inspect_panel.visible = true
		if DisplayServer.get_name() != "headless":
			_inspect_open = true
			player.set_movement_enabled(false)
	_refresh_atmosphere()
	return res


func close_inspect_panel() -> void:
	_inspect_open = false
	if inspect_panel != null:
		inspect_panel.visible = false
	if _active_balloon == null and not _transitioning and (status_menu == null or not status_menu.is_menu_open()):
		player.set_movement_enabled(true)


func get_world_interactables() -> Array[WorldInteractable]:
	var out: Array[WorldInteractable] = []
	for child: Node in get_children():
		if child is WorldInteractable:
			out.append(child as WorldInteractable)
	return out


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
	_refresh_atmosphere()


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
	_refresh_atmosphere()


func _refresh_atmosphere() -> void:
	var intensity: float = VerticalSliceBootstrap.compute_glitch_intensity()
	AudioManager.set_mind_vice_distortion(intensity)
	if glitch_rect != null and glitch_rect.material is ShaderMaterial:
		(glitch_rect.material as ShaderMaterial).set_shader_parameter("intensity", intensity)


func get_last_portrait_material() -> ShaderMaterial:
	return _last_portrait_material


func get_status_menu() -> StatusMenu:
	return status_menu
