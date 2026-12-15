class_name CombatScene
extends Control

## Categorized 640x360 frontal anatomical combat arena (ADR-010, ADR-013, ADR-023, ADR-027 v2).
## Zero explicit enemy intents, zero numeric limb HP (descriptive states + Fractured hallucination),
## direct sprite aiming on EnemyAnatomicalRig, 2-tier Command Dock, and Multi-Spell Kinesis Grimoire.

const DEFAULT_ENEMY_PATH: String = "res://data/enemies/test_rat_mutant.tres"

const COLOR_IVORY: Color = Color(0.922, 0.890, 0.824, 1.0)
const COLOR_BRASS: Color = Color(0.78, 0.65, 0.36, 1.0)
const COLOR_CRIMSON: Color = Color(0.84, 0.24, 0.24, 1.0)
const COLOR_MUTED: Color = Color(0.58, 0.56, 0.62, 1.0)
const COLOR_AP_FULL: Color = Color(0.92, 0.76, 0.34, 1.0)
const COLOR_AP_EMPTY: Color = Color(0.20, 0.18, 0.24, 1.0)

const AIM_SLOT_ORDER: Array[GameEnums.AnatomicalSlot] = [
	GameEnums.AnatomicalSlot.HEAD,
	GameEnums.AnatomicalSlot.UPPER_LIMBS,
	GameEnums.AnatomicalSlot.TORSO,
	GameEnums.AnatomicalSlot.LOWER_LIMBS,
]

@export var default_enemy: EnemyData = null
@export var auto_start_demo: bool = true

@onready var combat_manager: CombatManager = $CombatManager
@onready var enemy_rig: EnemyAnatomicalRig = $CenterStage/EnemyAnatomicalRig

@onready var _hp_label: Label = $TopBar/LeftStats/HpLabel
@onready var _ap_gem_1: ColorRect = $TopBar/CenterStats/ApGem1
@onready var _ap_gem_2: ColorRect = $TopBar/CenterStats/ApGem2
@onready var _ap_gem_3: ColorRect = $TopBar/CenterStats/ApGem3
@onready var _break_badge: Label = $TopBar/CenterStats/BreakBadge
@onready var _dist_label: Label = $TopBar/RightStats/DistLabel
@onready var _mind_badge: Label = $TopBar/RightStats/MindBadge

@onready var _enemy_title_label: Label = $CenterStage/EnemyTitleLabel
@onready var _aim_hint_label: Label = $CenterStage/AimHintLabel
@onready var _aim_tooltip_panel: PanelContainer = $CenterStage/AimTooltipPanel
@onready var _aim_tooltip_label: Label = $CenterStage/AimTooltipPanel/AimTooltipLabel

@onready var _log_prev_label: Label = $CompactLog/LogPrevLabel
@onready var _log_curr_label: Label = $CompactLog/LogCurrLabel

@onready var _sub_panel: PanelContainer = $SubMenuPanel
@onready var _sub_title_label: Label = $SubMenuPanel/SubVBox/SubHeaderRow/SubTitleLabel
@onready var _sub_switch_btn: Button = $SubMenuPanel/SubVBox/SubHeaderRow/SubSwitchButton
@onready var _sub_close_btn: Button = $SubMenuPanel/SubVBox/SubHeaderRow/SubCloseButton
@onready var _sub_items_list: VBoxContainer = $SubMenuPanel/SubVBox/SubItemsList

@onready var _cat_physical_btn: Button = $CommandDock/DockRow/PhysicalButton
@onready var _cat_kinesis_btn: Button = $CommandDock/DockRow/KinesisButton
@onready var _cat_extract_btn: Button = $CommandDock/DockRow/ExtractButton
@onready var _cat_items_btn: Button = $CommandDock/DockRow/ItemsButton
@onready var _cat_tactics_btn: Button = $CommandDock/DockRow/TacticsButton
@onready var _cat_overcast_btn: Button = $CommandDock/DockRow/OvercastButton
@onready var _cat_end_turn_btn: Button = $CommandDock/DockRow/EndTurnButton

@onready var _overcast_modal: PanelContainer = $OvercastModal
@onready var _overcast_list: VBoxContainer = $OvercastModal/ModalVBox/MemoryList
@onready var _overcast_cancel_btn: Button = $OvercastModal/ModalVBox/CancelButton

@onready var _result_banner: PanelContainer = $ResultBanner
@onready var _result_label: Label = $ResultBanner/ResultVBox/ResultLabel
@onready var _restart_btn: Button = $ResultBanner/ResultVBox/RestartButton
@onready var _glitch_rect: ColorRect = get_node_or_null("GlitchLayer/GlitchRect") as ColorRect

var _active_category: StringName = &""
var _active_kinesis_index: int = 0
var _aim_mode: bool = false
var _focused_slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
var _pending_action: Dictionary = {}
var _log_history: Array[String] = []


func _ready() -> void:
	_connect_signals()
	if auto_start_demo:
		VerticalSliceBootstrap.ensure_initialized()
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

	enemy_rig.part_hovered.connect(_on_rig_part_hovered)
	enemy_rig.part_clicked.connect(_on_rig_part_clicked)

	_cat_physical_btn.pressed.connect(_on_category_pressed.bind(&"physical"))
	_cat_kinesis_btn.pressed.connect(_on_category_pressed.bind(&"kinesis"))
	_cat_extract_btn.pressed.connect(_on_extract_category_pressed)
	_cat_items_btn.pressed.connect(_on_category_pressed.bind(&"items"))
	_cat_tactics_btn.pressed.connect(_on_category_pressed.bind(&"tactics"))
	_cat_overcast_btn.pressed.connect(_on_overcast_open_pressed)
	_cat_end_turn_btn.pressed.connect(_on_end_turn_pressed)

	_sub_switch_btn.pressed.connect(_on_kinesis_switch_pressed)
	_sub_close_btn.pressed.connect(_close_sub_menu)
	_overcast_cancel_btn.pressed.connect(_close_overcast_modal)
	_restart_btn.pressed.connect(_on_restart_pressed)


func get_combat_manager() -> CombatManager:
	return combat_manager


func get_enemy_rig() -> EnemyAnatomicalRig:
	return enemy_rig


func is_aim_mode_active() -> bool:
	return _aim_mode


func get_aim_tooltip_text() -> String:
	return _aim_tooltip_label.text if _aim_tooltip_label != null else ""


func start_encounter(enemy: EnemyData) -> void:
	_log_history.clear()
	_active_category = &""
	_aim_mode = false
	_pending_action.clear()
	_focused_slot = GameEnums.AnatomicalSlot.TORSO
	_sub_panel.visible = false
	_overcast_modal.visible = false
	_result_banner.visible = false
	_aim_tooltip_panel.visible = false

	enemy_rig.reset_rig()
	enemy_rig.set_aim_mode(false, _focused_slot)

	AudioManager.play_music_state(&"combat")
	combat_manager.start_combat(enemy, GameState.player_hp if GameState.player_hp > 0 else CombatManager.DEFAULT_PLAYER_MAX_HP)
	_refresh_all_ui()


func _unhandled_input(event: InputEvent) -> void:
	if combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
		return

	if _aim_mode:
		if event is InputEventMouseButton:
			var mb: InputEventMouseButton = event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
				_cancel_aim_mode()
				get_viewport().set_input_as_handled()
				return
		if event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
			_cancel_aim_mode()
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up") or event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
			_cycle_aim_slot(-1)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("move_down") or event.is_action_pressed("ui_down") or event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
			_cycle_aim_slot(1)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			_confirm_aim_on_slot(_focused_slot)
			get_viewport().set_input_as_handled()
			return
	elif _overcast_modal.visible:
		if event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
			_close_overcast_modal()
			get_viewport().set_input_as_handled()
	elif _sub_panel.visible:
		if event.is_action_pressed("cancel") or event.is_action_pressed("ui_cancel"):
			_close_sub_menu()
			get_viewport().set_input_as_handled()


func _cycle_aim_slot(step: int) -> void:
	var idx: int = AIM_SLOT_ORDER.find(_focused_slot)
	if idx < 0:
		idx = 0
	for _attempt: int in range(AIM_SLOT_ORDER.size()):
		idx = posmod(idx + step, AIM_SLOT_ORDER.size())
		var candidate: GameEnums.AnatomicalSlot = AIM_SLOT_ORDER[idx]
		if combat_manager.is_part_alive(candidate):
			_focused_slot = candidate
			enemy_rig.set_focused_slot(_focused_slot)
			AudioManager.play_sfx(&"ui_click", 0.04)
			_refresh_aim_tooltip(_focused_slot)
			return


func _get_active_kinesis() -> KinesisData:
	if GameState.unlocked_kinesis.is_empty():
		return null
	var idx: int = _active_kinesis_index % GameState.unlocked_kinesis.size()
	return GameState.unlocked_kinesis[idx]


func _ensure_valid_focused_slot() -> void:
	if combat_manager.is_part_alive(_focused_slot):
		return
	for slot: GameEnums.AnatomicalSlot in AIM_SLOT_ORDER:
		if combat_manager.is_part_alive(slot):
			_focused_slot = slot
			return


func open_category(category: StringName) -> void:
	if combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
		return
	_cancel_aim_mode(false)
	_overcast_modal.visible = false
	if _active_category == category and _sub_panel.visible:
		_close_sub_menu()
		return
	_active_category = category
	_populate_sub_menu(category)
	_sub_panel.visible = true
	AudioManager.play_sfx(&"ui_click", 0.04)


func _on_category_pressed(category: StringName) -> void:
	open_category(category)


func _on_extract_category_pressed() -> void:
	if combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
		return
	_close_sub_menu()
	_overcast_modal.visible = false
	_enter_aim_mode({ "type": &"extract" })


func _close_sub_menu() -> void:
	_sub_panel.visible = false
	_active_category = &""


func _on_kinesis_switch_pressed() -> void:
	if GameState.unlocked_kinesis.size() <= 1:
		return
	_active_kinesis_index = (_active_kinesis_index + 1) % GameState.unlocked_kinesis.size()
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _active_category == &"kinesis":
		_populate_sub_menu(&"kinesis")
	_refresh_all_ui()


func _populate_sub_menu(category: StringName) -> void:
	for child: Node in _sub_items_list.get_children():
		child.queue_free()

	_sub_switch_btn.visible = false
	var ap: int = combat_manager.current_ap

	match category:
		&"physical":
			_sub_title_label.text = LocalizationManager.translate_key("COMBAT_CAT_PHYSICAL")
			_add_sub_action_btn(
				"%s [1 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_SLASH"), LocalizationManager.translate_key("COMBAT_ACT_SLASH_DESC")],
				ap < 1,
				func() -> void: _enter_aim_mode({ "type": &"light_attack" })
			)
			_add_sub_action_btn(
				"%s [1 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_SEVER"), LocalizationManager.translate_key("COMBAT_ACT_SEVER_DESC")],
				ap < 1,
				func() -> void: _enter_aim_mode({ "type": &"severing_cut" })
			)
			_add_sub_action_btn(
				"%s [2 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_SNP"), LocalizationManager.translate_key("COMBAT_ACT_SNP_DESC")],
				ap < 2,
				func() -> void: _enter_aim_mode({ "type": &"charged_snp" })
			)

		&"kinesis":
			var kin: KinesisData = _get_active_kinesis()
			if kin == null:
				_sub_title_label.text = "KINESIS — NONE"
				return
			_sub_title_label.text = "%s [%s]  |  Buf:%d  Exo:%d" % [
				kin.name_key,
				_tag_label(kin.resonance_tag),
				GameState.get_experience(kin.resonance_tag),
				GameState.get_exo_memory(kin.resonance_tag),
			]
			if GameState.unlocked_kinesis.size() > 1:
				_sub_switch_btn.visible = true
				_sub_switch_btn.text = "Switch"

			if not kin.spells.is_empty():
				for sp: KinesisSpellData in kin.spells:
					if sp == null:
						continue
					var sp_name: String = LocalizationManager.translate_key(sp.name_key)
					var sp_desc: String = LocalizationManager.translate_key(sp.description_key)
					var cor_str: String = " | +%d Cor" % int(sp.corruption_cost) if sp.corruption_cost > 0.0 else ""
					var label: String = "%s [%d AP | Buf %d%s] — %s" % [sp_name, sp.ap_cost, sp.buffer_cost, cor_str, sp_desc]
					var disabled: bool = (ap < sp.ap_cost)
					_add_sub_action_btn(label, disabled, _on_spell_selected.bind(kin, sp))
			else:
				_add_sub_action_btn(
					"%s [1 AP]" % kin.name_key,
					ap < 1,
					func() -> void: _enter_aim_mode({ "type": &"legacy_kinesis", "kinesis": kin, "heavy": false })
				)
				_add_sub_action_btn(
					"Heavy %s [2 AP]" % kin.name_key,
					ap < 2,
					func() -> void: _enter_aim_mode({ "type": &"legacy_kinesis", "kinesis": kin, "heavy": true })
				)

		&"items":
			_sub_title_label.text = LocalizationManager.translate_key("COMBAT_CAT_ITEMS")
			var catalog: Array[Dictionary] = [
				{ "id": &"bandage", "name": "ITEM_BANDAGE", "desc": "ITEM_BANDAGE_DESC" },
				{ "id": &"sedative", "name": "ITEM_SEDATIVE", "desc": "ITEM_SEDATIVE_DESC" },
				{ "id": &"neuro_suppressor", "name": "ITEM_NEURO_SUPPRESSOR", "desc": "ITEM_NEURO_SUPPRESSOR_DESC" },
			]
			for entry: Dictionary in catalog:
				var item_id: StringName = entry["id"] as StringName
				var qty: int = GameState.get_consumable_count(item_id)
				var label: String = "%s (x%d) [1 AP] — %s" % [
					LocalizationManager.translate_key(String(entry["name"])),
					qty,
					LocalizationManager.translate_key(String(entry["desc"])),
				]
				_add_sub_action_btn(label, ap < 1 or qty <= 0, _on_consumable_chosen.bind(item_id))

		&"tactics":
			_sub_title_label.text = LocalizationManager.translate_key("COMBAT_CAT_TACTICS")
			_add_sub_action_btn(
				"%s [1 AP] — %s" % [LocalizationManager.translate_key("COMBAT_ACT_GUARD"), LocalizationManager.translate_key("COMBAT_ACT_GUARD_DESC")],
				ap < 1,
				_on_guard_pressed
			)
			var next_dist: GameEnums.CombatDistance = ((int(combat_manager.current_distance) + 1) % 3) as GameEnums.CombatDistance
			_add_sub_action_btn(
				"%s -> %s [1 AP] — %s" % [
					LocalizationManager.translate_key("COMBAT_ACT_DISTANCE"),
					CombatManager._distance_label(next_dist),
					LocalizationManager.translate_key("COMBAT_ACT_DISTANCE_DESC"),
				],
				ap < 1,
				_on_distance_pressed
			)
			var is_boss: bool = combat_manager.enemy_data != null and combat_manager.enemy_data.is_boss
			_add_sub_action_btn(
				"%s [1 AP] — %s" % [LocalizationManager.translate_key("COMBAT_ACT_FLEE"), LocalizationManager.translate_key("COMBAT_ACT_FLEE_DESC")],
				ap < 1 or is_boss,
				_on_flee_pressed
			)


func _add_sub_action_btn(text: String, is_disabled: bool, callback: Callable) -> void:
	var btn: Button = Button.new()
	btn.add_theme_font_size_override("font_size", 8)
	btn.add_theme_color_override("font_color", COLOR_MUTED if is_disabled else COLOR_IVORY)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.text = text
	btn.disabled = is_disabled
	btn.pressed.connect(callback)
	_sub_items_list.add_child(btn)


func _on_spell_selected(kin: KinesisData, spell: KinesisSpellData) -> void:
	_close_sub_menu()
	if not spell.requires_target:
		combat_manager.perform_kinesis_spell(kin, spell, _focused_slot)
		AudioManager.play_sfx(&"ui_click", 0.05)
		_refresh_all_ui()
		return
	_enter_aim_mode({ "type": &"kinesis_spell", "kinesis": kin, "spell": spell })


func _on_consumable_chosen(item_id: StringName) -> void:
	_close_sub_menu()
	combat_manager.perform_use_consumable(item_id)
	AudioManager.play_sfx(&"ui_click", 0.05)
	_refresh_all_ui()


func _on_guard_pressed() -> void:
	_close_sub_menu()
	combat_manager.perform_guard()
	AudioManager.play_sfx(&"ui_click", 0.05)
	_refresh_all_ui()


func _on_distance_pressed() -> void:
	_close_sub_menu()
	var next_dist: GameEnums.CombatDistance = ((int(combat_manager.current_distance) + 1) % 3) as GameEnums.CombatDistance
	combat_manager.perform_change_distance(next_dist)
	AudioManager.play_sfx(&"step", 0.05)
	_refresh_all_ui()


func _on_flee_pressed() -> void:
	_close_sub_menu()
	combat_manager.perform_flee()
	_refresh_all_ui()


func _enter_aim_mode(action_payload: Dictionary) -> void:
	_close_sub_menu()
	_pending_action = action_payload
	_aim_mode = true
	_ensure_valid_focused_slot()
	enemy_rig.set_aim_mode(true, _focused_slot)
	_aim_hint_label.text = LocalizationManager.translate_key("MENU_AIM_HINT")
	_aim_hint_label.visible = true
	_refresh_aim_tooltip(_focused_slot)


func _cancel_aim_mode(play_sound: bool = true) -> void:
	_aim_mode = false
	_pending_action.clear()
	enemy_rig.set_aim_mode(false, _focused_slot)
	_aim_hint_label.visible = false
	_aim_tooltip_panel.visible = false
	if play_sound:
		AudioManager.play_sfx(&"ui_click", 0.04)


func _on_rig_part_hovered(slot: GameEnums.AnatomicalSlot) -> void:
	_focused_slot = slot
	_refresh_aim_tooltip(slot)


func _on_rig_part_clicked(slot: GameEnums.AnatomicalSlot) -> void:
	_focused_slot = slot
	if _aim_mode:
		_confirm_aim_on_slot(slot)
	else:
		_refresh_aim_tooltip(slot)


func _confirm_aim_on_slot(slot: GameEnums.AnatomicalSlot) -> void:
	if not _aim_mode or _pending_action.is_empty():
		return

	var act_type: StringName = _pending_action.get("type", &"") as StringName
	if act_type != &"extract" and not combat_manager.is_part_alive(slot):
		AudioManager.play_sfx(&"ui_click", 0.08)
		return

	var payload: Dictionary = _pending_action.duplicate()
	_cancel_aim_mode(false)

	match act_type:
		&"light_attack":
			combat_manager.perform_light_attack(slot)
		&"severing_cut":
			combat_manager.perform_severing_cut(slot)
		&"charged_snp":
			combat_manager.perform_charged_snp_strike(slot)
		&"kinesis_spell":
			combat_manager.perform_kinesis_spell(
				payload["kinesis"] as KinesisData,
				payload["spell"] as KinesisSpellData,
				slot
			)
		&"legacy_kinesis":
			combat_manager.perform_kinesis(
				payload["kinesis"] as KinesisData,
				slot,
				bool(payload.get("heavy", false))
			)
		&"extract":
			combat_manager.perform_extract()
		&"overcast":
			combat_manager.perform_overcast(
				payload["memory"] as CoreMemoryData,
				payload["kinesis"] as KinesisData,
				slot
			)
	_refresh_all_ui()


func _refresh_aim_tooltip(slot: GameEnums.AnatomicalSlot) -> void:
	var part: AnatomicalPartData = combat_manager.get_part(slot)
	if part == null:
		_aim_tooltip_panel.visible = false
		return

	var obs_name: String = combat_manager.get_observed_part_name(slot)
	var obs_state: String = combat_manager.get_observed_part_state(slot)
	var extra_note: String = ""
	if part.is_brain_housing and not combat_manager.is_enemy_brain_intact():
		extra_note = " %s" % LocalizationManager.translate_key("COMBAT_NO_EXTRACT_TAG")
	elif _aim_mode and (_pending_action.get("type", &"") as StringName) == &"extract":
		var ex_check: Dictionary = ExtractionSystem.can_extract_from(
			GameState.extraction_band,
			combat_manager.enemy_data.biology_state,
			combat_manager.is_enemy_brain_intact()
		)
		extra_note = " [BAND MATCH]" if bool(ex_check["allowed"]) else " [%s]" % String(ex_check["reason"])

	_aim_tooltip_label.text = "%s — %s%s" % [obs_name, obs_state, extra_note]
	_aim_tooltip_panel.visible = true


func _on_overcast_open_pressed() -> void:
	if combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
		return
	_close_sub_menu()
	_cancel_aim_mode(false)
	_populate_overcast_modal()
	_overcast_modal.visible = true
	AudioManager.play_sfx(&"ui_click", 0.04)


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
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tag_str: String = _tag_label(mem.resonance_tag)
		if mem.is_burned:
			btn.text = "[ERASED] ??? [%s]" % tag_str
			btn.add_theme_color_override("font_color", COLOR_CRIMSON)
			btn.disabled = true
		else:
			var resonance_note: String = "RESONANT" if (kin != null and kin.resonance_tag == mem.resonance_tag) else "DISSONANT (+Cor/Stress)"
			btn.text = "SACRIFICE '%s' [%s] — %s" % [mem.title_key, tag_str, resonance_note]
			btn.add_theme_color_override("font_color", COLOR_IVORY)
			btn.pressed.connect(_on_overcast_memory_chosen.bind(mem))
		_overcast_list.add_child(btn)


func _on_overcast_memory_chosen(memory: CoreMemoryData) -> void:
	_overcast_modal.visible = false
	var kin: KinesisData = _get_active_kinesis()
	if kin == null:
		return
	_enter_aim_mode({ "type": &"overcast", "memory": memory, "kinesis": kin })


func _on_end_turn_pressed() -> void:
	_close_sub_menu()
	_close_overcast_modal()
	_cancel_aim_mode(false)
	combat_manager.end_player_turn()
	_refresh_all_ui()


func _on_restart_pressed() -> void:
	MindViceManager.reset_for_new_run()
	GameState.reset_state()
	VerticalSliceBootstrap.ensure_initialized()
	var enemy_res: EnemyData = default_enemy
	if enemy_res == null:
		enemy_res = load(DEFAULT_ENEMY_PATH) as EnemyData
	if enemy_res != null:
		start_encounter(enemy_res)


func _on_turn_started(_turn_number: int, _state: CombatManager.CombatState) -> void:
	_ensure_valid_focused_slot()
	_refresh_all_ui()


func _on_ap_changed(_cur: int, _max_ap: int) -> void:
	_refresh_all_ui()


func _on_part_damaged(slot: GameEnums.AnatomicalSlot, _dmg: int, _rem: int, _max_hp: int) -> void:
	AudioManager.play_sfx(&"hit_flesh", 0.08)
	if enemy_rig != null:
		enemy_rig.play_hit_feedback(slot)
	_refresh_all_ui()


func _on_part_destroyed(slot: GameEnums.AnatomicalSlot) -> void:
	AudioManager.play_sfx(&"part_break", 0.04)
	if enemy_rig != null:
		enemy_rig.apply_part_severed(slot)
	_ensure_valid_focused_slot()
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


func _on_combat_log_message(message: String) -> void:
	_log_history.append(message)
	if _log_history.size() > 8:
		_log_history.remove_at(0)
	_refresh_compact_log()


func _refresh_compact_log() -> void:
	if _log_curr_label == null or _log_prev_label == null:
		return
	var count: int = _log_history.size()
	_log_curr_label.text = _log_history[count - 1] if count >= 1 else ""
	_log_prev_label.text = _log_history[count - 2] if count >= 2 else ""


func _on_combat_ended(final_state: CombatManager.CombatState) -> void:
	_close_sub_menu()
	_close_overcast_modal()
	_cancel_aim_mode(false)
	_result_banner.visible = true
	match final_state:
		CombatManager.CombatState.VICTORY:
			_result_label.text = "VICTORY — TARGET NEUTRALIZED (OBOLS: %d)" % GameState.obols
		CombatManager.CombatState.FLED:
			_result_label.text = "RETREATED INTO THE CONDUIT"
		_:
			_result_label.text = "DEFEAT — CONSCIOUSNESS SEVERED"
	_refresh_all_ui()


func _refresh_all_ui() -> void:
	if not is_node_ready():
		return

	var glitch_intensity: float = VerticalSliceBootstrap.compute_glitch_intensity()
	AudioManager.set_mind_vice_distortion(glitch_intensity)
	if _glitch_rect != null and _glitch_rect.material is ShaderMaterial:
		(_glitch_rect.material as ShaderMaterial).set_shader_parameter("intensity", glitch_intensity)

	_hp_label.text = "HP %d/%d" % [combat_manager.player_hp, combat_manager.player_max_hp]
	_dist_label.text = CombatManager._distance_label(combat_manager.current_distance)

	var ap: int = combat_manager.current_ap
	_ap_gem_1.color = COLOR_AP_FULL if ap >= 1 else COLOR_AP_EMPTY
	_ap_gem_2.color = COLOR_AP_FULL if ap >= 2 else COLOR_AP_EMPTY
	_ap_gem_3.visible = (ap >= 3)
	_ap_gem_3.color = COLOR_AP_FULL

	_break_badge.visible = not combat_manager.break_refund_used_this_turn

	var thresh: MindViceManager.ThresholdState = MindViceManager.get_threshold()
	_mind_badge.text = MindViceManager.get_threshold_label(thresh)
	match thresh:
		MindViceManager.ThresholdState.LUCID:
			_mind_badge.add_theme_color_override("font_color", COLOR_IVORY)
		MindViceManager.ThresholdState.CRACKED:
			_mind_badge.add_theme_color_override("font_color", COLOR_BRASS)
		_:
			_mind_badge.add_theme_color_override("font_color", COLOR_CRIMSON)

	var enemy_name: String = combat_manager.enemy_data.name_key if combat_manager.enemy_data != null else ""
	_enemy_title_label.text = enemy_name

	# Localized Dock Labels
	_cat_physical_btn.text = LocalizationManager.translate_key("COMBAT_CAT_PHYSICAL")
	_cat_kinesis_btn.text = LocalizationManager.translate_key("COMBAT_CAT_KINESIS")
	_cat_extract_btn.text = LocalizationManager.translate_key("COMBAT_CAT_EXTRACT")
	_cat_items_btn.text = LocalizationManager.translate_key("COMBAT_CAT_ITEMS")
	_cat_tactics_btn.text = LocalizationManager.translate_key("COMBAT_CAT_TACTICS")
	_cat_overcast_btn.text = LocalizationManager.translate_key("COMBAT_CAT_OVERCAST")
	_cat_end_turn_btn.text = LocalizationManager.translate_key("COMBAT_CAT_END_TURN")

	var is_player_turn: bool = (combat_manager.state == CombatManager.CombatState.PLAYER_TURN)
	var kin: KinesisData = _get_active_kinesis()
	_cat_physical_btn.disabled = not (is_player_turn and ap >= 1)
	_cat_kinesis_btn.disabled = not (is_player_turn and ap >= 1 and kin != null)
	_cat_items_btn.disabled = not (is_player_turn and ap >= 1)
	_cat_tactics_btn.disabled = not (is_player_turn and ap >= 1)
	_cat_end_turn_btn.disabled = not is_player_turn

	var extract_ok: bool = false
	if is_player_turn and ap >= 1 and combat_manager.enemy_data != null:
		var ex_check: Dictionary = ExtractionSystem.can_extract_from(
			GameState.extraction_band,
			combat_manager.enemy_data.biology_state,
			combat_manager.is_enemy_brain_intact()
		)
		extract_ok = bool(ex_check["allowed"])
	_cat_extract_btn.disabled = not extract_ok

	var has_unburned: bool = false
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and not mem.is_burned:
			has_unburned = true
			break
	# Overcast is 0 AP — always available while unburned Core Memories remain!
	_cat_overcast_btn.disabled = not (is_player_turn and kin != null and has_unburned)

	if _aim_tooltip_panel.visible:
		_refresh_aim_tooltip(_focused_slot)


## Diagnostic helper for automated GUT verification: collects all visible text rendered in the combat UI.
func get_visible_ui_text_snapshot() -> String:
	var parts: Array[String] = []
	_collect_visible_text(self, parts)
	return "\n".join(parts)


func _collect_visible_text(node: Node, out: Array[String]) -> void:
	if node is CanvasItem and not (node as CanvasItem).visible:
		return
	if node is Label:
		var t: String = (node as Label).text.strip_edges()
		if not t.is_empty():
			out.append(t)
	elif node is Button:
		var t: String = (node as Button).text.strip_edges()
		if not t.is_empty():
			out.append(t)
	elif node is RichTextLabel:
		var t: String = (node as RichTextLabel).text.strip_edges()
		if not t.is_empty():
			out.append(t)
	for child: Node in node.get_children():
		_collect_visible_text(child, out)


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
