class_name VsSector1Corridor
extends Node2D

## Week 08-C Playable Vertical Slice — Sector 1 Conduit Corridor (640x360).
## Non-repeating gothic conduit floor & wall tileset, recessed gothic steel portal,
## bio-punk horror props with collisions & LightOccluder2D, 3-tier WorldInteractables,
## Readable 2D Normal-Map Lighting + Zero-HUD + StatusMenu + MnemonicEtcher + Visible MapEnemy -> Combat.

const REFUGE_SCENE_PATH: String = "res://scenes/vertical_slice/vs_hub_refuge.tscn"
const COMBAT_SCENE: PackedScene = preload("res://scenes/combat/combat_scene.tscn")

signal combat_overlay_opened(combat_scene: CombatScene)
signal combat_overlay_closed(final_state: CombatManager.CombatState)

@onready var player: PlayerController = $Player
@onready var player_sprite: Sprite2D = $Player/Sprite2D
@onready var tile_grid_root: Node2D = $TileGridRoot
@onready var etcher: MnemonicEtcher = $MnemonicEtcher
@onready var etcher_sprite: Sprite2D = $MnemonicEtcher/Sprite2D
@onready var etcher_light: PointLight2D = $MnemonicEtcher/EtcherLight
@onready var map_enemy: MapEnemy = $MapEnemy
@onready var enemy_sprite: Sprite2D = $MapEnemy/Sprite2D
@onready var door_to_refuge: Area2D = $DoorToRefuge
@onready var combat_layer: CanvasLayer = $CombatOverlayLayer
@onready var glitch_rect: ColorRect = $GlitchLayer/GlitchRect
@onready var fade_rect: ColorRect = $FadeLayer/FadeRect
@onready var prompt_label: Label = $HudLayer/PromptLabel
@onready var toast_label: Label = $HudLayer/ToastLabel
@onready var inspect_panel: PanelContainer = $HudLayer/InspectPanel
@onready var inspect_title_label: Label = $HudLayer/InspectPanel/InspectVBox/InspectTitleLabel
@onready var inspect_body_label: Label = $HudLayer/InspectPanel/InspectVBox/InspectBodyLabel
@onready var status_menu: StatusMenu = $StatusMenuLayer/StatusMenu

var _active_combat_scene: CombatScene = null
var _pulse_time: float = 0.0
var _toast_timer: float = 0.0
var _transitioning: bool = false
var _inspect_open: bool = false


func _ready() -> void:
	VerticalSliceBootstrap.ensure_initialized()
	_setup_visual_textures()

	player.add_to_group("player")
	player.interacted_with.connect(_on_player_interacted)
	player.step_taken.connect(_on_player_step)
	door_to_refuge.add_to_group("interactable")
	etcher.etcher_used.connect(_on_etcher_used)
	map_enemy.encounter_triggered.connect(_on_enemy_encounter_triggered)

	if status_menu != null:
		status_menu.menu_opened.connect(_on_status_menu_opened)
		status_menu.menu_closed.connect(_on_status_menu_closed)

	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)

	AudioManager.play_music_state(&"exploration")
	_refresh_atmosphere()
	_fade_in()


func _setup_visual_textures() -> void:
	player_sprite.texture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/sprites/player_sheet.png",
		"res://assets/art/sprites/player_sheet_n.png"
	)
	etcher_sprite.texture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/sprites/mnemonic_etcher.png",
		"res://assets/art/sprites/mnemonic_etcher_n.png"
	)
	enemy_sprite.texture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/sprites/rat_mutant_map.png",
		"res://assets/art/sprites/rat_mutant_map_n.png"
	)
	var tiles_ct: CanvasTexture = VerticalSliceBootstrap.make_canvas_texture(
		"res://assets/art/tiles/sector1_tileset.png",
		"res://assets/art/tiles/sector1_tileset_n.png"
	)
	VsRoomBuilder.build_tile_grid(tile_grid_root, tiles_ct, VsRoomBuilder.get_corridor_tile_grid())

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
	_pulse_time += delta
	if etcher_light != null:
		etcher_light.energy = 1.35 + sin(_pulse_time * 3.1) * 0.14
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and toast_label != null:
			toast_label.visible = false
	_update_context_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if _inspect_open:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
			close_inspect_panel()
			get_viewport().set_input_as_handled()
		return
	if is_in_combat() or _transitioning:
		return
	if event.is_action_pressed("toggle_status_menu") and status_menu != null:
		status_menu.toggle_menu()
		get_viewport().set_input_as_handled()


func _on_status_menu_opened() -> void:
	player.set_movement_enabled(false)


func _on_status_menu_closed() -> void:
	if not is_in_combat() and not _transitioning and not _inspect_open:
		player.set_movement_enabled(true)


func _update_context_prompt() -> void:
	if prompt_label == null:
		return
	if is_in_combat() or _transitioning or _inspect_open or (status_menu != null and status_menu.is_menu_open()):
		prompt_label.visible = false
		return
	var target: Node = player.get_nearest_interactable()
	if target == etcher:
		prompt_label.text = LocalizationManager.translate_key("UI_ETCHER_PROMPT")
		prompt_label.visible = true
	elif target == door_to_refuge:
		prompt_label.text = LocalizationManager.translate_key("UI_DOOR_TO_REFUGE")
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
	if is_in_combat() or _transitioning or _inspect_open or (status_menu != null and status_menu.is_menu_open()):
		return
	if target == etcher:
		use_mnemonic_etcher()
	elif target == door_to_refuge:
		_return_to_refuge()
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
	if not is_in_combat() and not _transitioning and (status_menu == null or not status_menu.is_menu_open()):
		player.set_movement_enabled(true)


func get_world_interactables() -> Array[WorldInteractable]:
	var out: Array[WorldInteractable] = []
	for child: Node in get_children():
		if child is WorldInteractable:
			out.append(child as WorldInteractable)
	return out


func use_mnemonic_etcher() -> bool:
	var ok: bool = etcher.interact(player.global_position, scene_file_path)
	if ok:
		AudioManager.play_sfx(&"etcher_save", 0.03)
	return ok


func _on_etcher_used(_etcher_id: StringName, _slot_id: int) -> void:
	if toast_label != null:
		toast_label.text = LocalizationManager.translate_key("UI_ETCHER_SAVED")
		toast_label.visible = true
		_toast_timer = 3.0
	_refresh_atmosphere()


func _on_enemy_encounter_triggered(enemy_id: StringName, enemy_data: EnemyData) -> void:
	start_combat_overlay(enemy_id, enemy_data)


func start_combat_overlay(enemy_id: StringName, enemy_data: EnemyData) -> CombatScene:
	if _active_combat_scene != null:
		return _active_combat_scene

	if status_menu != null and status_menu.is_menu_open():
		status_menu.close_menu()
	if _inspect_open:
		close_inspect_panel()

	player.set_movement_enabled(false)
	map_enemy.set_active(false)

	var instance: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	instance.auto_start_demo = false
	instance.default_enemy = enemy_data
	combat_layer.add_child(instance)
	instance.start_encounter(enemy_data)

	_active_combat_scene = instance
	instance.get_combat_manager().combat_ended.connect(_on_combat_ended.bind(enemy_id))
	combat_overlay_opened.emit(instance)
	return instance


func _on_combat_ended(final_state: CombatManager.CombatState, enemy_id: StringName) -> void:
	match final_state:
		CombatManager.CombatState.VICTORY:
			MetaSaveManager.mark_enemy_defeated(enemy_id)
			map_enemy.mark_defeated()
		CombatManager.CombatState.SPARED_INCAPACITATED:
			# W08-D Fix 1: Permanently neutralize spared enemy (saved in GameState.narrative_flags)
			GameState.set_narrative_flag(MapEnemy.spared_flag_for(enemy_id), true)
			map_enemy.mark_incapacitated_spared()
		CombatManager.CombatState.FLED:
			# W08-D Fix 1: Gently separate player & enforce 2.5s aggro grace cooldown on standard Flee
			_push_player_away_from_enemy()
			map_enemy.reset_encounter_lock(MapEnemy.FLEE_GRACE_DURATION)
		CombatManager.CombatState.DEFEAT:
			MetaSaveManager.record_death()
			_push_player_away_from_enemy()
			map_enemy.reset_encounter_lock(MapEnemy.FLEE_GRACE_DURATION)
		_:
			map_enemy.reset_encounter_lock(MapEnemy.FLEE_GRACE_DURATION)

	close_combat_overlay()
	AudioManager.play_music_state(&"exploration")
	_refresh_atmosphere()
	combat_overlay_closed.emit(final_state)


func _push_player_away_from_enemy() -> void:
	if player == null or map_enemy == null:
		return
	var away: Vector2 = player.global_position - map_enemy.global_position
	if away.length_squared() < 4.0:
		away = Vector2.LEFT
	var pushed: Vector2 = player.global_position + away.normalized() * 44.0
	player.global_position = Vector2(
		clampf(roundf(pushed.x), 74.0, 566.0),
		clampf(roundf(pushed.y), 96.0, 296.0)
	)


func close_combat_overlay() -> void:
	if _active_combat_scene != null and is_instance_valid(_active_combat_scene):
		combat_layer.remove_child(_active_combat_scene)
		_active_combat_scene.queue_free()
	_active_combat_scene = null
	player.set_movement_enabled(true)


func is_in_combat() -> bool:
	return _active_combat_scene != null and is_instance_valid(_active_combat_scene)


func _return_to_refuge() -> void:
	if _transitioning:
		return
	_transitioning = true
	player.set_movement_enabled(false)
	AudioManager.play_sfx(&"ui_click", 0.05)

	if fade_rect != null and DisplayServer.get_name() != "headless":
		var tw: Tween = create_tween()
		tw.tween_property(fade_rect, "color:a", 1.0, 0.28)
		await tw.finished
	get_tree().change_scene_to_file(REFUGE_SCENE_PATH)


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


func get_status_menu() -> StatusMenu:
	return status_menu
