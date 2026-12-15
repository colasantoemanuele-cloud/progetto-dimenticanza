class_name CombatScene
extends Control

## Standalone playable 640x360 graybox frontal anatomical combat arena (ADR-010, ADR-023, ADR-027).

const DEFAULT_ENEMY_PATH: String = "res://data/enemies/test_rat_mutant.tres"

@export var default_enemy: EnemyData = null
@export var auto_start_demo: bool = true

@onready var combat_manager: CombatManager = $CombatManager
@onready var _hp_label: Label = $TopBar/StatsBox/HpLabel
@onready var _ap_label: Label = $TopBar/StatsBox/ApLabel
@onready var _dist_label: Label = $TopBar/StatsBox/DistLabel
@onready var _break_label: Label = $TopBar/StatsBox/BreakLabel
@onready var _enemy_header_label: Label = $ArenaPanel/ArenaVBox/EnemyHeaderLabel
@onready var _enemy_portrait_rect: TextureRect = get_node_or_null("ArenaPanel/ArenaVBox/ArenaBody/MonsterFrame/MonsterSpriteRect") as TextureRect
@onready var _glitch_rect: ColorRect = get_node_or_null("GlitchLayer/GlitchRect") as ColorRect

@onready var _head_btn: Button = $ArenaPanel/ArenaVBox/ArenaBody/LimbsGrid/HeadButton
@onready var _upper_btn: Button = $ArenaPanel/ArenaVBox/ArenaBody/LimbsGrid/UpperLimbsButton
@onready var _torso_btn: Button = $ArenaPanel/ArenaVBox/ArenaBody/LimbsGrid/TorsoButton
@onready var _lower_btn: Button = $ArenaPanel/ArenaVBox/ArenaBody/LimbsGrid/LowerLimbsButton

@onready var _kinesis_toggle_btn: Button = $BottomDeck/ActionPanel/ActionVBox/KinesisToggleButton
@onready var _strike_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/StrikeButton
@onready var _snp_heavy_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/SnpHeavyButton
@onready var _minor_kin_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/MinorKinesisButton
@onready var _heavy_kin_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/HeavyKinesisButton
@onready var _extract_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/ExtractButton
@onready var _guard_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/GuardButton
@onready var _dist_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/DistanceButton
@onready var _overcast_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/OvercastButton
@onready var _end_turn_btn: Button = $BottomDeck/ActionPanel/ActionVBox/ActionGrid/EndTurnButton
@onready var _log_text: RichTextLabel = $BottomDeck/LogPanel/LogText

@onready var _overcast_modal: PanelContainer = $OvercastModal
@onready var _overcast_list: VBoxContainer = $OvercastModal/ModalVBox/MemoryList
@onready var _overcast_cancel_btn: Button = $OvercastModal/ModalVBox/CancelButton

@onready var _result_banner: PanelContainer = $ResultBanner
@onready var _result_label: Label = $ResultBanner/ResultVBox/ResultLabel
@onready var _restart_btn: Button = $ResultBanner/ResultVBox/RestartButton

var _selected_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
var _active_kinesis_index: int = 0
var _latest_displayed_intents: Dictionary = {}


func _ready() -> void:
	_connect_signals()
	if auto_start_demo:
		_ensure_demo_state_if_empty()
		var enemy_res: EnemyData = default_enemy
		if enemy_res == null:
			enemy_res = load(DEFAULT_ENEMY_PATH) as EnemyData
		if enemy_res != null:
			start_encounter(enemy_res)


func _connect_signals() -> void:
	combat_manager.turn_started.connect(_on_turn_started)
	combat_manager.ap_changed.connect(_on_ap_changed)
	combat_manager.part_damaged.connect(_on_part_damaged)
	combat_manager.part_destroyed.connect(_on_part_destroyed)
	combat_manager.break_refund_triggered.connect(_on_break_refund_triggered)
	combat_manager.overcast_executed.connect(_on_overcast_executed)
	combat_manager.combat_log_message.connect(_on_combat_log_message)
	combat_manager.combat_ended.connect(_on_combat_ended)
	combat_manager.player_hp_changed.connect(_on_player_hp_changed)
	combat_manager.distance_changed.connect(_on_distance_changed)
	combat_manager.intents_updated.connect(_on_intents_updated)

	_head_btn.pressed.connect(_select_slot.bind(GameEnums.AnatomicalSlot.HEAD))
	_upper_btn.pressed.connect(_select_slot.bind(GameEnums.AnatomicalSlot.UPPER_LIMBS))
	_torso_btn.pressed.connect(_select_slot.bind(GameEnums.AnatomicalSlot.TORSO))
	_lower_btn.pressed.connect(_select_slot.bind(GameEnums.AnatomicalSlot.LOWER_LIMBS))

	_kinesis_toggle_btn.pressed.connect(_on_kinesis_toggle_pressed)
	_strike_btn.pressed.connect(_on_strike_pressed)
	_snp_heavy_btn.pressed.connect(_on_snp_heavy_pressed)
	_minor_kin_btn.pressed.connect(_on_minor_kinesis_pressed)
	_heavy_kin_btn.pressed.connect(_on_heavy_kinesis_pressed)
	_extract_btn.pressed.connect(_on_extract_pressed)
	_guard_btn.pressed.connect(_on_guard_pressed)
	_dist_btn.pressed.connect(_on_distance_pressed)
	_overcast_btn.pressed.connect(_on_overcast_open_pressed)
	_end_turn_btn.pressed.connect(_on_end_turn_pressed)
	_overcast_cancel_btn.pressed.connect(_close_overcast_modal)
	_restart_btn.pressed.connect(_on_restart_pressed)


func get_combat_manager() -> CombatManager:
	return combat_manager


func start_encounter(enemy: EnemyData) -> void:
	_log_text.clear()
	_overcast_modal.visible = false
	_result_banner.visible = false
	_selected_slot = GameEnums.AnatomicalSlot.TORSO
	if _enemy_portrait_rect != null:
		_enemy_portrait_rect.texture = VerticalSliceBootstrap.make_canvas_texture(
			"res://assets/art/sprites/rat_mutant_combat.png",
			"res://assets/art/sprites/rat_mutant_combat_n.png"
		)
	AudioManager.play_music_state(&"combat")
	combat_manager.start_combat(enemy)
	_refresh_all_ui()


func _ensure_demo_state_if_empty() -> void:
	if not GameState.core_memories.is_empty():
		return

	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)

	var demo_memories: Array[Dictionary] = [
		{ "id": &"mem_space", "title": "Steps to the Old Clinic", "tag": GameEnums.ResonanceTag.SPACE, "beloved": false },
		{ "id": &"mem_affection", "title": "Warmth of the Beloved's Hand", "tag": GameEnums.ResonanceTag.AFFECTION, "beloved": true },
		{ "id": &"mem_passion", "title": "The Night the Furnace Burned", "tag": GameEnums.ResonanceTag.PASSION, "beloved": false },
		{ "id": &"mem_stillness", "title": "Rain on Cathedral Brass", "tag": GameEnums.ResonanceTag.STILLNESS, "beloved": false },
		{ "id": &"mem_knowledge", "title": "First Anatomical Diagram", "tag": GameEnums.ResonanceTag.KNOWLEDGE, "beloved": false },
		{ "id": &"mem_identity", "title": "My Own Reflection in Glass", "tag": GameEnums.ResonanceTag.IDENTITY, "beloved": false },
	]
	for entry: Dictionary in demo_memories:
		var mem: CoreMemoryData = CoreMemoryData.new()
		mem.memory_id = entry["id"] as StringName
		mem.title_key = String(entry["title"])
		mem.description_key = String(entry["title"])
		mem.resonance_tag = int(entry["tag"]) as GameEnums.ResonanceTag
		mem.is_beloved_anchor = bool(entry["beloved"])
		mem.forgetfulness_weight = 15.0
		GameState.core_memories.append(mem)

	var pyro: KinesisData = KinesisData.new()
	pyro.kinesis_id = &"demo_pyro"
	pyro.name_key = "Pyrokinesis"
	pyro.kinesis_type = GameEnums.KinesisType.PYROKINESIS
	pyro.resonance_tag = GameEnums.ResonanceTag.PASSION
	pyro.ap_cost_minor = 1
	pyro.ap_cost_heavy = 2
	pyro.buffer_cost = 8
	pyro.base_damage = 14
	pyro.can_incinerate_corpse = true
	GameState.unlock_kinesis(pyro)

	var tele: KinesisData = KinesisData.new()
	tele.kinesis_id = &"demo_tele"
	tele.name_key = "Telekinesis"
	tele.kinesis_type = GameEnums.KinesisType.TELEKINESIS
	tele.resonance_tag = GameEnums.ResonanceTag.SPACE
	tele.ap_cost_minor = 1
	tele.ap_cost_heavy = 2
	tele.buffer_cost = 6
	tele.base_damage = 12
	tele.can_incinerate_corpse = false
	GameState.unlock_kinesis(tele)

	for tag_val: int in GameEnums.ResonanceTag.values():
		GameState.add_experience(tag_val as GameEnums.ResonanceTag, 30)


func _get_active_kinesis() -> KinesisData:
	if GameState.unlocked_kinesis.is_empty():
		return null
	var idx: int = _active_kinesis_index % GameState.unlocked_kinesis.size()
	return GameState.unlocked_kinesis[idx]


func _select_slot(slot: GameEnums.AnatomicalSlot) -> void:
	if combat_manager.is_part_alive(slot):
		_selected_slot = slot
		_refresh_all_ui()


func _ensure_valid_selected_slot() -> void:
	if combat_manager.is_part_alive(_selected_slot):
		return
	for part: AnatomicalPartData in combat_manager.runtime_parts:
		if part != null and not part.is_destroyed:
			_selected_slot = part.slot
			return


func _on_kinesis_toggle_pressed() -> void:
	if GameState.unlocked_kinesis.is_empty():
		return
	_active_kinesis_index = (_active_kinesis_index + 1) % GameState.unlocked_kinesis.size()
	_refresh_all_ui()


func _on_strike_pressed() -> void:
	_ensure_valid_selected_slot()
	combat_manager.perform_light_attack(_selected_slot)
	_refresh_all_ui()


func _on_snp_heavy_pressed() -> void:
	_ensure_valid_selected_slot()
	combat_manager.perform_charged_snp_strike(_selected_slot)
	_refresh_all_ui()


func _on_minor_kinesis_pressed() -> void:
	_ensure_valid_selected_slot()
	combat_manager.perform_kinesis(_get_active_kinesis(), _selected_slot, false)
	_refresh_all_ui()


func _on_heavy_kinesis_pressed() -> void:
	_ensure_valid_selected_slot()
	combat_manager.perform_kinesis(_get_active_kinesis(), _selected_slot, true)
	_refresh_all_ui()


func _on_extract_pressed() -> void:
	combat_manager.perform_extract()
	_refresh_all_ui()


func _on_guard_pressed() -> void:
	combat_manager.perform_guard()
	_refresh_all_ui()


func _on_distance_pressed() -> void:
	var next_dist: GameEnums.CombatDistance = ((int(combat_manager.current_distance) + 1) % 3) as GameEnums.CombatDistance
	combat_manager.perform_change_distance(next_dist)
	_refresh_all_ui()


func _on_overcast_open_pressed() -> void:
	if combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
		return
	_populate_overcast_modal()
	_overcast_modal.visible = true


func _close_overcast_modal() -> void:
	_overcast_modal.visible = false


func _populate_overcast_modal() -> void:
	for child: Node in _overcast_list.get_children():
		child.queue_free()

	var kin: KinesisData = _get_active_kinesis()
	for mem: CoreMemoryData in GameState.core_memories:
		if mem == null:
			continue
		var btn: Button = Button.new()
		btn.add_theme_font_size_override("font_size", 8)
		var tag_str: String = _tag_label(mem.resonance_tag)
		if mem.is_burned:
			btn.text = "[BURNED] %s [%s]" % [mem.title_key, tag_str]
			btn.disabled = true
		else:
			var resonance_note: String = "RESONANT" if (kin != null and kin.resonance_tag == mem.resonance_tag) else "DISSONANT (+Cor/Stress)"
			btn.text = "BURN '%s' [%s] — %s" % [mem.title_key, tag_str, resonance_note]
			btn.pressed.connect(_on_overcast_memory_chosen.bind(mem))
		_overcast_list.add_child(btn)


func _on_overcast_memory_chosen(memory: CoreMemoryData) -> void:
	_overcast_modal.visible = false
	_ensure_valid_selected_slot()
	combat_manager.perform_overcast(memory, _get_active_kinesis(), _selected_slot)
	_refresh_all_ui()


func _on_end_turn_pressed() -> void:
	_overcast_modal.visible = false
	combat_manager.end_player_turn()
	_refresh_all_ui()


func _on_restart_pressed() -> void:
	MindViceManager.reset_for_new_run()
	GameState.reset_state()
	_ensure_demo_state_if_empty()
	var enemy_res: EnemyData = default_enemy
	if enemy_res == null:
		enemy_res = load(DEFAULT_ENEMY_PATH) as EnemyData
	if enemy_res != null:
		start_encounter(enemy_res)


func _on_turn_started(_turn_number: int, _state: CombatManager.CombatState) -> void:
	_ensure_valid_selected_slot()
	_refresh_all_ui()


func _on_ap_changed(_cur: int, _max_ap: int) -> void:
	_refresh_all_ui()


func _on_part_damaged(_slot: GameEnums.AnatomicalSlot, _dmg: int, _rem: int, _max_hp: int) -> void:
	AudioManager.play_sfx(&"hit_flesh", 0.08)
	_refresh_all_ui()


func _on_part_destroyed(_slot: GameEnums.AnatomicalSlot) -> void:
	AudioManager.play_sfx(&"part_break", 0.05)
	_ensure_valid_selected_slot()
	_refresh_all_ui()


func _on_break_refund_triggered(_slot: GameEnums.AnatomicalSlot, _reason: String) -> void:
	AudioManager.play_sfx(&"part_break", 0.04)
	_refresh_all_ui()


func _on_overcast_executed(_mem_id: StringName, _kin_id: StringName, _is_resonant: bool) -> void:
	AudioManager.play_sfx(&"overcast_burn", 0.03)
	_refresh_all_ui()


func _on_player_hp_changed(_cur: int, _max_hp: int) -> void:
	_refresh_all_ui()


func _on_distance_changed(_new_dist: GameEnums.CombatDistance) -> void:
	_refresh_all_ui()


func _on_intents_updated(displayed_intents: Dictionary) -> void:
	_latest_displayed_intents = displayed_intents
	_refresh_all_ui()


func _on_combat_log_message(message: String) -> void:
	if _log_text != null:
		_log_text.append_text("> %s\n" % message)


func _on_combat_ended(final_state: CombatManager.CombatState) -> void:
	_overcast_modal.visible = false
	_result_banner.visible = true
	if final_state == CombatManager.CombatState.VICTORY:
		_result_label.text = "VICTORY — TARGET NEUTRALIZED (OBOLS: %d)" % GameState.obols
	else:
		_result_label.text = "DEFEAT — CONSCIOUSNESS SEVERED"
	_refresh_all_ui()


func _refresh_all_ui() -> void:
	if not is_node_ready():
		return

	var glitch_intensity: float = VerticalSliceBootstrap.compute_glitch_intensity()
	AudioManager.set_mind_vice_distortion(glitch_intensity)
	if _glitch_rect != null and _glitch_rect.material is ShaderMaterial:
		(_glitch_rect.material as ShaderMaterial).set_shader_parameter("intensity", glitch_intensity)

	_hp_label.text = "HP:%d/%d" % [combat_manager.player_hp, combat_manager.player_max_hp]
	_ap_label.text = "AP:%d/%d" % [combat_manager.current_ap, CombatManager.MAX_AP_PER_TURN]
	_dist_label.text = "DIST:%s" % CombatManager._distance_label(combat_manager.current_distance)
	_break_label.text = "BREAK:USED" if combat_manager.break_refund_used_this_turn else "BREAK:READY"

	var enemy_name: String = combat_manager.enemy_data.name_key if combat_manager.enemy_data != null else "NONE"
	var brain_str: String = "INTACT" if combat_manager.is_enemy_brain_intact() else "RUINED (NO EXTRACT)"
	var lying_str: String = " | [INTENTS UNRELIABLE]" if MindViceManager.is_ui_lying() else ""
	_enemy_header_label.text = "%s  |  BRAIN: %s%s" % [enemy_name, brain_str, lying_str]

	_update_part_button(_head_btn, GameEnums.AnatomicalSlot.HEAD)
	_update_part_button(_upper_btn, GameEnums.AnatomicalSlot.UPPER_LIMBS)
	_update_part_button(_torso_btn, GameEnums.AnatomicalSlot.TORSO)
	_update_part_button(_lower_btn, GameEnums.AnatomicalSlot.LOWER_LIMBS)

	var kin: KinesisData = _get_active_kinesis()
	if kin != null:
		_kinesis_toggle_btn.text = "Active Kinesis: %s [%s] (Click to Switch)" % [kin.name_key, _tag_label(kin.resonance_tag)]
	else:
		_kinesis_toggle_btn.text = "Active Kinesis: NONE"

	var is_player_turn: bool = (combat_manager.state == CombatManager.CombatState.PLAYER_TURN)
	var ap: int = combat_manager.current_ap
	_strike_btn.disabled = not (is_player_turn and ap >= 1)
	_snp_heavy_btn.disabled = not (is_player_turn and ap >= 2)
	_minor_kin_btn.disabled = not (is_player_turn and ap >= 1 and kin != null)
	_heavy_kin_btn.disabled = not (is_player_turn and ap >= 2 and kin != null)
	_guard_btn.disabled = not (is_player_turn and ap >= 1)
	_dist_btn.disabled = not (is_player_turn and ap >= 1)
	_end_turn_btn.disabled = not is_player_turn

	var extract_ok: bool = false
	if is_player_turn and ap >= 1 and combat_manager.enemy_data != null:
		var ex_check: Dictionary = ExtractionSystem.can_extract_from(
			GameState.extraction_band,
			combat_manager.enemy_data.biology_state,
			combat_manager.is_enemy_brain_intact()
		)
		extract_ok = bool(ex_check["allowed"])
	_extract_btn.disabled = not extract_ok

	var has_unburned_memory: bool = false
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and not mem.is_burned:
			has_unburned_memory = true
			break
	# Overcast is 0 AP — usable even when AP == 0!
	_overcast_btn.disabled = not (is_player_turn and kin != null and has_unburned_memory)


func _update_part_button(btn: Button, slot: GameEnums.AnatomicalSlot) -> void:
	var part: AnatomicalPartData = combat_manager.get_part(slot)
	if part == null:
		btn.text = "---"
		btn.disabled = true
		return

	var hp: int = combat_manager.get_part_hp(slot)
	var intent_val: EnemyAIController.PartIntent = int(
		_latest_displayed_intents.get(slot, EnemyAIController.PartIntent.NONE)
	) as EnemyAIController.PartIntent
	var intent_text: String = EnemyAIController.intent_to_label(intent_val)
	if MindViceManager.is_ui_lying() and intent_val != EnemyAIController.PartIntent.NONE:
		intent_text = "?!%s?!" % intent_text

	var prefix: String = "[TARGET] " if slot == _selected_slot and not part.is_destroyed else ""
	if part.is_destroyed:
		btn.text = "%s\nDESTROYED" % part.name_key
		btn.disabled = true
	else:
		var weak_str: String = ""
		if part.weak_resonance_tag != AnatomicalPartData.NO_WEAKNESS:
			weak_str = " | Weak:[%s]" % _tag_label(part.weak_resonance_tag as GameEnums.ResonanceTag)
		btn.text = "%s%s (%d/%d)%s\nIntent: %s" % [prefix, part.name_key, hp, part.max_hp, weak_str, intent_text]
		btn.disabled = false


static func _tag_label(tag: GameEnums.ResonanceTag) -> String:
	match tag:
		GameEnums.ResonanceTag.SPACE:
			return "SPACE"
		GameEnums.ResonanceTag.AFFECTION:
			return "AFFECTION"
		GameEnums.ResonanceTag.PASSION:
			return "PASSION"
		GameEnums.ResonanceTag.STILLNESS:
			return "STILLNESS"
		GameEnums.ResonanceTag.KNOWLEDGE:
			return "KNOWLEDGE"
		GameEnums.ResonanceTag.IDENTITY:
			return "IDENTITY"
	return "UNKNOWN"
