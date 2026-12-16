class_name CombatScene
extends Control

## Categorized 640x360 frontal anatomical combat arena (ADR-010, ADR-013, ADR-023, ADR-027 v2, W08-C).
## 6 independent targetable limbs, separated DIST: | MIND: top bar, explicit Extractor Banner,
## qualitative accuracy tags (zero numeric enemy HP, zero explicit intents), Incapacitated final choice panel,
## and dedicated per-action CombatVFXController animations.

const DEFAULT_ENEMY_PATH: String = "res://data/enemies/test_rat_mutant.tres"

const COLOR_IVORY: Color = Color(0.922, 0.890, 0.824, 1.0)
const COLOR_BRASS: Color = Color(0.78, 0.65, 0.36, 1.0)
const COLOR_CRIMSON: Color = Color(0.84, 0.24, 0.24, 1.0)
const COLOR_EMERALD: Color = Color(0.45, 0.84, 0.62, 1.0)
const COLOR_MUTED: Color = Color(0.58, 0.56, 0.62, 1.0)
const COLOR_AP_FULL: Color = Color(0.92, 0.76, 0.34, 1.0)
const COLOR_AP_EMPTY: Color = Color(0.20, 0.18, 0.24, 1.0)

const AIM_SLOT_ORDER: Array[GameEnums.AnatomicalSlot] = [
	GameEnums.AnatomicalSlot.HEAD,
	GameEnums.AnatomicalSlot.LEFT_ARM,
	GameEnums.AnatomicalSlot.RIGHT_ARM,
	GameEnums.AnatomicalSlot.TORSO,
	GameEnums.AnatomicalSlot.LEFT_LEG,
	GameEnums.AnatomicalSlot.RIGHT_LEG,
]

@export var default_enemy: EnemyData = null
@export var auto_start_demo: bool = true

@onready var combat_manager: CombatManager = $CombatManager
@onready var enemy_rig: EnemyAnatomicalRig = $CenterStage/EnemyAnatomicalRig
@onready var vfx_controller: CombatVFXController = $CombatVFXController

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

@onready var _extract_banner: PanelContainer = $CenterStage/ExtractBanner
@onready var _extract_header_label: Label = $CenterStage/ExtractBanner/ExtractVBox/ExtractHeaderLabel
@onready var _extract_req_label: Label = $CenterStage/ExtractBanner/ExtractVBox/ExtractReqLabel
@onready var _extract_status_label: Label = $CenterStage/ExtractBanner/ExtractVBox/ExtractStatusLabel

@onready var _log_prev_label: Label = $CompactLog/LogPrevLabel
@onready var _log_curr_label: Label = $CompactLog/LogCurrLabel

@onready var _sub_panel: PanelContainer = $SubMenuPanel
@onready var _sub_title_label: Label = $SubMenuPanel/SubVBox/SubHeaderRow/SubTitleLabel
@onready var _sub_switch_btn: Button = $SubMenuPanel/SubVBox/SubHeaderRow/SubSwitchButton
@onready var _sub_close_btn: Button = $SubMenuPanel/SubVBox/SubHeaderRow/SubCloseButton
@onready var _sub_scroll: ScrollContainer = $SubMenuPanel/SubVBox/SubScroll
@onready var _sub_items_list: VBoxContainer = $SubMenuPanel/SubVBox/SubScroll/SubItemsList
@onready var _sub_footer_row: HBoxContainer = $SubMenuPanel/SubVBox/SubFooterRow

@onready var _command_dock: PanelContainer = $CommandDock
@onready var _cat_physical_btn: Button = $CommandDock/DockRow/PhysicalButton
@onready var _cat_kinesis_btn: Button = $CommandDock/DockRow/KinesisButton
@onready var _cat_extract_btn: Button = $CommandDock/DockRow/ExtractButton
@onready var _cat_items_btn: Button = $CommandDock/DockRow/ItemsButton
@onready var _cat_tactics_btn: Button = $CommandDock/DockRow/TacticsButton
@onready var _cat_overcast_btn: Button = $CommandDock/DockRow/OvercastButton
@onready var _cat_end_turn_btn: Button = $CommandDock/DockRow/EndTurnButton

@onready var _incap_panel: PanelContainer = $IncapacitatedPanel
@onready var _incap_title_label: Label = $IncapacitatedPanel/IncapVBox/IncapTitleLabel
@onready var _incap_desc_label: Label = $IncapacitatedPanel/IncapVBox/IncapDescLabel
@onready var _incap_finish_btn: Button = $IncapacitatedPanel/IncapVBox/IncapButtonRow/FinishOffButton
@onready var _incap_extract_btn: Button = $IncapacitatedPanel/IncapVBox/IncapButtonRow/IncapExtractButton
@onready var _incap_leave_btn: Button = $IncapacitatedPanel/IncapVBox/IncapButtonRow/LeaveItButton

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
var _sacrifice_kin: KinesisData = null
var _sacrifice_spell: KinesisSpellData = null
var _sacrifice_use_hybrid: bool = true
var _sacrifice_selected_ids: Array[StringName] = []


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
	combat_manager.attack_missed.connect(_on_attack_missed)
	combat_manager.action_performed.connect(_on_action_performed)
	combat_manager.enemy_action_performed.connect(_on_enemy_action_performed)
	combat_manager.enemy_incapacitated.connect(_on_enemy_incapacitated)
	combat_manager.enemy_mortally_wounded.connect(_on_enemy_incapacitated)
	combat_manager.enemy_decapitated.connect(_on_enemy_decapitated)
	combat_manager.extraction_resisted.connect(_on_extraction_resisted)
	combat_manager.break_refund_triggered.connect(_on_break_refund_triggered)
	combat_manager.overcast_executed.connect(_on_overcast_executed)
	combat_manager.combat_log_message.connect(_on_combat_log_message)
	combat_manager.combat_ended.connect(_on_combat_ended)
	combat_manager.player_hp_changed.connect(_on_player_hp_changed)
	combat_manager.distance_changed.connect(_on_distance_changed)

	if vfx_controller != null:
		vfx_controller.animation_finished.connect(_on_vfx_finished)

	enemy_rig.part_hovered.connect(_on_rig_part_hovered)
	enemy_rig.part_clicked.connect(_on_rig_part_clicked)

	_cat_physical_btn.pressed.connect(_on_category_pressed.bind(&"physical"))
	_cat_kinesis_btn.pressed.connect(_on_category_pressed.bind(&"kinesis"))
	_cat_extract_btn.pressed.connect(_on_extract_category_pressed)
	_cat_items_btn.pressed.connect(_on_category_pressed.bind(&"items"))
	_cat_tactics_btn.pressed.connect(_on_category_pressed.bind(&"tactics"))
	_cat_overcast_btn.pressed.connect(_on_overcast_open_pressed)
	_cat_end_turn_btn.pressed.connect(_on_end_turn_pressed)

	_incap_finish_btn.pressed.connect(_on_incap_finish_pressed)
	_incap_extract_btn.pressed.connect(_on_incap_extract_pressed)
	_incap_leave_btn.pressed.connect(_on_incap_leave_pressed)

	_sub_switch_btn.pressed.connect(_on_kinesis_switch_pressed)
	_sub_close_btn.pressed.connect(_close_sub_menu)
	_overcast_cancel_btn.pressed.connect(_close_overcast_modal)
	_restart_btn.pressed.connect(_on_restart_pressed)


func get_combat_manager() -> CombatManager:
	return combat_manager


func get_enemy_rig() -> EnemyAnatomicalRig:
	return enemy_rig


func get_vfx_controller() -> CombatVFXController:
	return vfx_controller


func is_aim_mode_active() -> bool:
	return _aim_mode


func is_extract_banner_visible() -> bool:
	return _extract_banner != null and _extract_banner.visible


func get_extract_banner_text() -> String:
	if _extract_banner == null:
		return ""
	return "%s\n%s\n%s" % [_extract_header_label.text, _extract_req_label.text, _extract_status_label.text]


func is_incapacitated_panel_visible() -> bool:
	return _incap_panel != null and _incap_panel.visible


func get_aim_tooltip_text() -> String:
	return _aim_tooltip_label.text if _aim_tooltip_label != null else ""


func get_top_bar_status_text() -> String:
	return "%s | %s" % [_dist_label.text, _mind_badge.text]


func get_sub_scroll_container() -> ScrollContainer:
	return _sub_scroll


func get_displayed_kinesis_spell_names() -> Array[String]:
	var out: Array[String] = []
	var kin: KinesisData = _get_active_kinesis()
	if kin == null:
		return out
	for sp: KinesisSpellData in GameState.get_active_combat_spells_for_kinesis(kin):
		if sp != null:
			out.append(LocalizationManager.translate_key(sp.name_key))
	return out


func start_encounter(enemy: EnemyData) -> void:
	_log_history.clear()
	_active_category = &""
	_active_kinesis_index = 0
	_aim_mode = false
	_pending_action.clear()
	_sacrifice_kin = null
	_sacrifice_spell = null
	_sacrifice_selected_ids.clear()
	_focused_slot = GameEnums.AnatomicalSlot.TORSO
	_sub_panel.visible = false
	if _sub_footer_row != null:
		_sub_footer_row.visible = false
	_overcast_modal.visible = false
	_result_banner.visible = false
	_incap_panel.visible = false
	_extract_banner.visible = false
	_aim_tooltip_panel.visible = false
	_command_dock.visible = true

	enemy_rig.reset_rig()
	enemy_rig.set_aim_mode(false, _focused_slot)

	AudioManager.play_music_state(&"combat")
	var max_hp_eff: int = maxi(
		GameState.player_max_hp,
		BodyAnatomySystem.BASE_HUMAN_MAX_HP + (GameState.anatomy_system.get_total_max_hp_bonus() if GameState.anatomy_system != null else 0)
	)
	var cur_hp_eff: int = GameState.player_hp if GameState.player_hp > 0 else max_hp_eff
	combat_manager.start_combat(enemy, cur_hp_eff, max_hp_eff)
	enemy_rig.set_distance_scale(combat_manager.current_distance)
	_refresh_all_ui()


func _is_input_locked() -> bool:
	return vfx_controller != null and vfx_controller.is_animating


func _unhandled_input(event: InputEvent) -> void:
	if _is_input_locked():
		return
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
	if _is_input_locked() or combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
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


func open_extract_mode() -> void:
	if _is_input_locked() or combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
		return
	_close_sub_menu()
	_overcast_modal.visible = false
	_enter_aim_mode({ "type": &"extract" })


func _on_extract_category_pressed() -> void:
	open_extract_mode()


func _close_sub_menu() -> void:
	_sub_panel.visible = false
	if _sub_footer_row != null:
		_sub_footer_row.visible = false
	_sacrifice_kin = null
	_sacrifice_spell = null
	_sacrifice_selected_ids.clear()
	_active_category = &""


func _on_kinesis_switch_pressed() -> void:
	if GameState.unlocked_kinesis.size() <= 1:
		return
	_active_kinesis_index = (_active_kinesis_index + 1) % GameState.unlocked_kinesis.size()
	AudioManager.play_sfx(&"ui_click", 0.04)
	if _active_category == &"kinesis":
		_populate_sub_menu(&"kinesis")
	_refresh_all_ui()


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		if child is CanvasItem:
			(child as CanvasItem).visible = false
		child.queue_free()


func _populate_sub_menu(category: StringName) -> void:
	_clear_container(_sub_items_list)
	if _sub_footer_row != null:
		_clear_container(_sub_footer_row)
		_sub_footer_row.visible = false
	if _sub_scroll != null:
		_sub_scroll.scroll_vertical = 0

	_sub_switch_btn.visible = false
	var ap: int = combat_manager.current_ap

	match category:
		&"physical":
			_sub_title_label.text = LocalizationManager.translate_key("COMBAT_CAT_PHYSICAL")
			_add_sub_action_btn(
				"%s [1 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_SLASH"), LocalizationManager.translate_key("COMBAT_ACT_SLASH_DESC")],
				ap < 1,
				func() -> void: _enter_aim_mode({ "type": &"light_attack", "base_acc": CombatManager.LIGHT_ATTACK_ACCURACY })
			)
			_add_sub_action_btn(
				"%s [1 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_SEVER"), LocalizationManager.translate_key("COMBAT_ACT_SEVER_DESC")],
				ap < 1,
				func() -> void: _enter_aim_mode({ "type": &"severing_cut", "base_acc": CombatManager.SEVERING_CUT_ACCURACY })
			)
			_add_sub_action_btn(
				"%s [2 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_SNP"), LocalizationManager.translate_key("COMBAT_ACT_SNP_DESC")],
				ap < 2,
				func() -> void: _enter_aim_mode({ "type": &"charged_snp", "base_acc": CombatManager.CHARGED_SNP_ACCURACY })
			)
			_add_sub_action_btn(
				"%s [2 AP]  —  %s" % [LocalizationManager.translate_key("COMBAT_ACT_CLEAVE"), LocalizationManager.translate_key("COMBAT_ACT_CLEAVE_DESC")],
				ap < 2,
				func() -> void: _enter_aim_mode({ "type": &"wide_cleave", "base_acc": CombatManager.WIDE_CLEAVE_ACCURACY })
			)

		&"kinesis":
			var kin: KinesisData = _get_active_kinesis()
			if kin == null:
				_sub_title_label.text = "KINESIS — NONE"
				return
			var is_intake_econ: bool = bool(GameState.get_narrative_flag(&"clinical_intake_completed", false)) and MemoryChainManager != null
			var matching_exo: int = GameState.get_exo_memory(kin.resonance_tag)
			if is_intake_econ:
				_sub_title_label.text = "%s [%s]  |  Op:%d  Exo:%d  Par:%d" % [
					kin.name_key,
					_tag_label(kin.resonance_tag),
					MemoryChainManager.get_intact_operational_count(),
					matching_exo,
					MemoryChainManager.parasite_memories,
				]
			else:
				_sub_title_label.text = "%s [%s]  |  Buf:%d  Exo:%d" % [
					kin.name_key,
					_tag_label(kin.resonance_tag),
					GameState.get_experience(kin.resonance_tag),
					matching_exo,
				]
			if GameState.unlocked_kinesis.size() > 1:
				_sub_switch_btn.visible = true
				_sub_switch_btn.text = "Switch"

			var active_spells: Array[KinesisSpellData] = GameState.get_active_combat_spells_for_kinesis(kin)
			if not active_spells.is_empty():
				var is_inex: bool = (GameState.extraction_band == GameEnums.ExtractionBand.NONE)
				var intact_op_count: int = MemoryChainManager.get_intact_operational_count() if MemoryChainManager != null else 0
				for sp: KinesisSpellData in active_spells:
					if sp == null:
						continue
					var sp_name: String = LocalizationManager.translate_key(sp.name_key)
					var sp_desc: String = LocalizationManager.translate_key(sp.description_key)
					var tier_tag: String = "[VIA] " if sp.spell_tier == GameEnums.SpellTier.EXTRACTION_PATH else ""
					var cor_str: String = " | +%d Cor" % int(sp.corruption_cost) if sp.corruption_cost > 0.0 else ""
					var cost_str: String = "Buf %d" % sp.buffer_cost
					var can_pay: bool = true
					if is_intake_econ:
						var pure_req: int = MemoryChainManager.get_required_operational_count(sp.ap_cost, false, is_inex)
						if is_inex:
							cost_str = "%d Op" % pure_req
							can_pay = (intact_op_count >= pure_req)
						elif matching_exo >= 1:
							cost_str = "1 Op+1 Exo / %d Op Puri" % pure_req
							can_pay = (intact_op_count >= 1) or (MemoryChainManager.parasite_memories >= 1)
						else:
							cost_str = "Solo Miei: %d Op (0 Exo)" % pure_req
							can_pay = (intact_op_count >= pure_req)
					var label: String = "%s%s [%d AP | %s%s] — %s" % [tier_tag, sp_name, sp.ap_cost, cost_str, cor_str, sp_desc]
					var disabled: bool = (ap < sp.ap_cost) or not can_pay
					_add_sub_action_btn(label, disabled, _on_spell_selected.bind(kin, sp))
			else:
				_add_sub_action_btn(
					"%s [1 AP]" % kin.name_key,
					ap < 1,
					func() -> void: _enter_aim_mode({ "type": &"legacy_kinesis", "kinesis": kin, "heavy": false, "base_acc": CombatManager.LEGACY_KINESIS_ACCURACY })
				)
				_add_sub_action_btn(
					"Heavy %s [2 AP]" % kin.name_key,
					ap < 2,
					func() -> void: _enter_aim_mode({ "type": &"legacy_kinesis", "kinesis": kin, "heavy": true, "base_acc": CombatManager.LEGACY_KINESIS_ACCURACY })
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
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_color_override("font_color", COLOR_MUTED if is_disabled else COLOR_IVORY)
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.mouse_filter = Control.MOUSE_FILTER_PASS
	btn.text = text
	btn.disabled = is_disabled
	btn.pressed.connect(callback)
	_sub_items_list.add_child(btn)


func _on_spell_selected(kin: KinesisData, spell: KinesisSpellData) -> void:
	# If clinical intake economy is active, open inline Operational Memory Sacrifice Picker inside SubMenuPanel!
	if bool(GameState.get_narrative_flag(&"clinical_intake_completed", false)) and MemoryChainManager != null:
		_open_operational_sacrifice_picker(kin, spell)
		return
	_proceed_with_spell_cast(kin, spell, [], false)


func _open_operational_sacrifice_picker(kin: KinesisData, spell: KinesisSpellData) -> void:
	_sacrifice_kin = kin
	_sacrifice_spell = spell
	_sacrifice_selected_ids.clear()
	var is_inex: bool = (GameState.extraction_band == GameEnums.ExtractionBand.NONE)
	var has_exo: bool = GameState.get_exo_memory(kin.resonance_tag) >= 1
	_sacrifice_use_hybrid = (not is_inex and has_exo)
	if _sub_scroll != null:
		_sub_scroll.scroll_vertical = 0
	_refresh_sacrifice_picker(&"", true)
	_sub_panel.visible = true


func _refresh_sacrifice_picker(focus_memory_id: StringName = &"", focus_first: bool = false) -> void:
	if _sacrifice_kin == null or _sacrifice_spell == null or MemoryChainManager == null:
		return
	var saved_scroll_y: int = _sub_scroll.scroll_vertical if _sub_scroll != null else 0
	_clear_container(_sub_items_list)
	if _sub_footer_row != null:
		_clear_container(_sub_footer_row)
		_sub_footer_row.visible = true

	_sub_switch_btn.visible = false
	var is_inex: bool = (GameState.extraction_band == GameEnums.ExtractionBand.NONE)
	var has_exo: bool = GameState.get_exo_memory(_sacrifice_kin.resonance_tag) >= 1
	if is_inex or not has_exo:
		_sacrifice_use_hybrid = false

	var needed: int = MemoryChainManager.get_required_operational_count(
		_sacrifice_spell.ap_cost,
		_sacrifice_use_hybrid,
		is_inex
	)
	# Trim extra selections if player switched from Pure (2/3) to Hybrid (1)
	while _sacrifice_selected_ids.size() > needed:
		_sacrifice_selected_ids.pop_back()

	var mode_label: String = "INESTRATTORE" if is_inex else ("IBRIDO: 1 Op + 1 Exo" if _sacrifice_use_hybrid else "SOLO MIEI: %d Op (0 Exo)" % needed)
	_sub_title_label.text = "SACRIFICA %d RICORDI OPERATIVI PER %s [%s] — IRREVERSIBILE (???)" % [
		needed,
		_sacrifice_spell.name_key,
		mode_label,
	]

	# Populate ALL intact Operational Memories inside SubScroll (no truncation, full scroll & keyboard focus)
	var intact: Array[OperationalMemoryData] = MemoryChainManager.get_intact_operational_memories()
	var first_btn: Button = null
	var target_focus_btn: Button = null
	for op: OperationalMemoryData in intact:
		if op == null:
			continue
		var is_sel: bool = op.memory_id in _sacrifice_selected_ids
		var badge: String = "[ESP. FORTE]" if op.is_strong_experience else ("[INIZIALE]" if op.is_initial_baggage else "[SCOPERTO]")
		var btn: Button = Button.new()
		btn.add_theme_font_size_override("font_size", 15)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		btn.custom_minimum_size = Vector2(0, 34)
		btn.text = "%s  %s  %s" % ["[X]" if is_sel else "[ ]", op.title_key, badge]
		btn.add_theme_color_override("font_color", COLOR_AP_FULL if is_sel else COLOR_IVORY)
		btn.pressed.connect(_on_toggle_sacrifice_memory.bind(op.memory_id, needed))
		_sub_items_list.add_child(btn)
		if first_btn == null:
			first_btn = btn
		if not focus_memory_id.is_empty() and op.memory_id == focus_memory_id:
			target_focus_btn = btn

	# Pinned Footer Row: Payment Mode toggles + Selection Counter + Confirm Button
	if _sub_footer_row != null:
		if not is_inex and has_exo:
			var pure_needed: int = MemoryChainManager.get_required_operational_count(_sacrifice_spell.ap_cost, false, false)
			var hyb_btn: Button = Button.new()
			hyb_btn.text = "IBRIDO (1 Op + 1 Exo)"
			hyb_btn.modulate = Color(1.0, 0.92, 0.65, 1.0) if _sacrifice_use_hybrid else Color(0.7, 0.7, 0.7, 1.0)
			hyb_btn.pressed.connect(_on_set_sacrifice_mode.bind(true))
			_sub_footer_row.add_child(hyb_btn)

			var pure_btn: Button = Button.new()
			pure_btn.text = "SOLO MIEI (%d Op)" % pure_needed
			pure_btn.modulate = Color(1.0, 0.92, 0.65, 1.0) if not _sacrifice_use_hybrid else Color(0.7, 0.7, 0.7, 1.0)
			pure_btn.disabled = (intact.size() < pure_needed)
			pure_btn.pressed.connect(_on_set_sacrifice_mode.bind(false))
			_sub_footer_row.add_child(pure_btn)

			if MemoryChainManager.parasite_memories > 0:
				var par_btn: Button = Button.new()
				par_btn.text = "PARASSITA + 1 Exo (%d)" % MemoryChainManager.parasite_memories
				par_btn.pressed.connect(_proceed_with_spell_cast.bind(_sacrifice_kin, _sacrifice_spell, [] as Array[StringName], true, true))
				_sub_footer_row.add_child(par_btn)

		var count_lbl: Label = Label.new()
		count_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_lbl.add_theme_font_size_override("font_size", 15)
		count_lbl.add_theme_color_override("font_color", COLOR_EMERALD if _sacrifice_selected_ids.size() == needed else COLOR_BRASS)
		count_lbl.text = "Selezionati: %d / %d" % [_sacrifice_selected_ids.size(), needed]
		_sub_footer_row.add_child(count_lbl)

		var confirm_btn: Button = Button.new()
		confirm_btn.text = "CONFERMA SACRIFICIO"
		confirm_btn.custom_minimum_size = Vector2(210, 36)
		confirm_btn.disabled = (_sacrifice_selected_ids.size() != needed)
		confirm_btn.pressed.connect(_on_confirm_sacrifice_pressed)
		_sub_footer_row.add_child(confirm_btn)

	if _sub_scroll != null and not focus_first:
		_sub_scroll.scroll_vertical = saved_scroll_y
	if is_inside_tree():
		if target_focus_btn != null:
			target_focus_btn.grab_focus()
		elif focus_first and first_btn != null:
			first_btn.grab_focus()


func _on_set_sacrifice_mode(use_hybrid: bool) -> void:
	_sacrifice_use_hybrid = use_hybrid
	_refresh_sacrifice_picker(&"", false)


func _on_toggle_sacrifice_memory(memory_id: StringName, max_needed: int) -> void:
	var idx: int = _sacrifice_selected_ids.find(memory_id)
	if idx >= 0:
		_sacrifice_selected_ids.remove_at(idx)
	elif _sacrifice_selected_ids.size() < max_needed:
		_sacrifice_selected_ids.append(memory_id)
	elif max_needed == 1:
		_sacrifice_selected_ids = [memory_id]
	AudioManager.play_sfx(&"ui_click", 0.04)
	_refresh_sacrifice_picker(memory_id, false)


func _on_confirm_sacrifice_pressed() -> void:
	if _sacrifice_kin == null or _sacrifice_spell == null:
		return
	var kin: KinesisData = _sacrifice_kin
	var sp: KinesisSpellData = _sacrifice_spell
	var chosen: Array[StringName] = _sacrifice_selected_ids.duplicate()
	var use_hyb: bool = _sacrifice_use_hybrid
	_proceed_with_spell_cast(kin, sp, chosen, false, use_hyb)


func _proceed_with_spell_cast(
	kin: KinesisData,
	spell: KinesisSpellData,
	op_ids: Array[StringName],
	use_parasite: bool,
	prefer_hybrid_exo: bool = true
) -> void:
	_close_sub_menu()
	if not spell.requires_target:
		combat_manager.perform_kinesis_spell(kin, spell, _focused_slot, op_ids, use_parasite, prefer_hybrid_exo)
		AudioManager.play_sfx(&"ui_click", 0.05)
		_refresh_all_ui()
		return
	_enter_aim_mode({
		"type": &"kinesis_spell",
		"kinesis": kin,
		"spell": spell,
		"base_acc": spell.base_accuracy,
		"sure_hit": spell.is_sure_hit,
		"op_ids": op_ids,
		"use_parasite": use_parasite,
		"prefer_hybrid_exo": prefer_hybrid_exo,
	})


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
	var is_extract: bool = ((action_payload.get("type", &"") as StringName) == &"extract")
	if is_extract:
		_focused_slot = GameEnums.AnatomicalSlot.HEAD
	else:
		_ensure_valid_focused_slot()
	enemy_rig.set_aim_mode(true, _focused_slot)
	_aim_hint_label.text = LocalizationManager.translate_key("MENU_AIM_HINT")
	_aim_hint_label.visible = not is_extract
	_enemy_title_label.visible = not is_extract
	_refresh_extract_banner(is_extract)
	_refresh_aim_tooltip(_focused_slot)


func _cancel_aim_mode(play_sound: bool = true) -> void:
	_aim_mode = false
	_pending_action.clear()
	enemy_rig.set_aim_mode(false, _focused_slot)
	_aim_hint_label.visible = false
	_aim_tooltip_panel.visible = false
	_extract_banner.visible = false
	_enemy_title_label.visible = true
	if play_sound:
		AudioManager.play_sfx(&"ui_click", 0.04)


func _refresh_extract_banner(show_banner: bool) -> void:
	if _extract_banner == null:
		return
	if not show_banner or combat_manager.enemy_data == null:
		_extract_banner.visible = false
		return
	var info: Dictionary = ExtractionSystem.get_band_banner_info(
		GameState.extraction_band,
		combat_manager.enemy_data.biology_state,
		combat_manager.is_enemy_brain_intact()
	)
	var chance: float = combat_manager.get_extraction_success_chance()
	var odds_key: String = ExtractionSystem.get_extraction_odds_label_key(chance)
	var odds_txt: String = LocalizationManager.translate_key(odds_key)
	_extract_header_label.text = String(info["header"])
	_extract_req_label.text = "%s  |  %s" % [String(info["requirements"]), odds_txt]
	_extract_status_label.text = "%s   |   %s" % [String(info["bio_tag"]), String(info["brain_tag"])]
	_extract_status_label.add_theme_color_override(
		"font_color",
		COLOR_EMERALD if bool(info["allowed"]) else COLOR_CRIMSON
	)
	_extract_banner.visible = true


func _on_rig_part_hovered(slot: GameEnums.AnatomicalSlot) -> void:
	_focused_slot = slot
	_refresh_aim_tooltip(slot)


func _on_rig_part_clicked(slot: GameEnums.AnatomicalSlot) -> void:
	if _is_input_locked():
		return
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
		&"wide_cleave":
			combat_manager.perform_wide_cleave(slot)
		&"kinesis_spell":
			var op_ids_typed: Array[StringName] = []
			for oid: Variant in (payload.get("op_ids", []) as Array):
				op_ids_typed.append(oid as StringName)
			combat_manager.perform_kinesis_spell(
				payload["kinesis"] as KinesisData,
				payload["spell"] as KinesisSpellData,
				slot,
				op_ids_typed,
				bool(payload.get("use_parasite", false)),
				bool(payload.get("prefer_hybrid_exo", true))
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
		&"vicarious_overcast":
			combat_manager.perform_vicarious_overcast(
				payload["kinesis"] as KinesisData,
				slot
			)
		&"forced_extract":
			combat_manager.perform_extract(ExtractionSystem.ExtractionMode.FORCED_TUNING)
	_refresh_all_ui()


func _refresh_aim_tooltip(slot: GameEnums.AnatomicalSlot) -> void:
	var part: AnatomicalPartData = combat_manager.get_part(slot)
	if part == null:
		_aim_tooltip_panel.visible = false
		return

	var obs_name: String = combat_manager.get_observed_part_name(slot)
	var obs_state: String = combat_manager.get_observed_part_state(slot)
	var extra_note: String = ""
	var act_type: StringName = _pending_action.get("type", &"") as StringName

	if part.is_brain_housing and not combat_manager.is_enemy_brain_intact():
		extra_note = " %s" % LocalizationManager.translate_key("COMBAT_NO_EXTRACT_TAG")
	elif _aim_mode and act_type == &"extract":
		var ex_check: Dictionary = ExtractionSystem.can_extract_from(
			GameState.extraction_band,
			combat_manager.enemy_data.biology_state,
			combat_manager.is_enemy_brain_intact()
		)
		extra_note = " [BAND MATCH]" if bool(ex_check["allowed"]) else " [BLOCKED]"
	elif not part.is_destroyed:
		var base_acc: float = float(_pending_action.get("base_acc", CombatManager.LIGHT_ATTACK_ACCURACY))
		var is_sure: bool = bool(_pending_action.get("sure_hit", false)) or (act_type == &"overcast") or (act_type == &"vicarious_overcast")
		var acc_txt: String = combat_manager.get_observed_accuracy_label(slot, base_acc, is_sure)
		extra_note = " %s" % acc_txt

	_aim_tooltip_label.text = "%s — %s%s" % [obs_name, obs_state, extra_note]
	_aim_tooltip_panel.visible = true


func _on_overcast_open_pressed() -> void:
	if _is_input_locked() or combat_manager.state != CombatManager.CombatState.PLAYER_TURN:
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
	var ego_dissolved: bool = (
		GameState.anatomy_system != null
		and GameState.anatomy_system.get_sense_of_self_stage() == GameEnums.SenseOfSelfStage.EGO_DISSOLVED
	)
	for mem: CoreMemoryData in GameState.core_memories:
		if mem == null:
			continue
		var btn: Button = Button.new()
		btn.add_theme_font_size_override("font_size", 15)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var tag_str: String = _tag_label(mem.resonance_tag)
		if mem.is_burned:
			btn.text = "[ERASED] ??? [%s]" % tag_str
			btn.add_theme_color_override("font_color", COLOR_CRIMSON)
			btn.disabled = true
		elif ego_dissolved:
			btn.text = "SACRIFICE '%s' [%s] — [MEMORY SOURCE: ???]" % [mem.title_key, tag_str]
			btn.add_theme_color_override("font_color", COLOR_IVORY)
			btn.pressed.connect(_on_overcast_memory_chosen.bind(mem))
		else:
			var resonance_note: String = "RESONANT" if (kin != null and kin.resonance_tag == mem.resonance_tag) else "DISSONANT (+Cor/Stress)"
			btn.text = "SACRIFICE '%s' [%s] — %s" % [mem.title_key, tag_str, resonance_note]
			btn.add_theme_color_override("font_color", COLOR_IVORY)
			btn.pressed.connect(_on_overcast_memory_chosen.bind(mem))
		_overcast_list.add_child(btn)

	# Vicarious Overcast option (40 Assimilated Exo-Memories — ADR-034)
	if GameState.anatomy_system != null and GameState.anatomy_system.assimilated_exo_memories >= MemoryChainManager.VICARIOUS_OVERCAST_COST:
		var vbtn: Button = Button.new()
		vbtn.add_theme_font_size_override("font_size", 15)
		vbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if ego_dissolved:
			vbtn.text = "SACRIFICE 'Echoed Anchor' [???] — [MEMORY SOURCE: ???]"
		else:
			vbtn.text = "VICARIOUS OVERCAST (40 Assimilated Exo) — -12% Sense of Self, +10% Cor"
		vbtn.add_theme_color_override("font_color", Color(0.76, 0.56, 0.92, 1.0))
		vbtn.pressed.connect(_on_vicarious_overcast_chosen)
		_overcast_list.add_child(vbtn)


func _on_vicarious_overcast_chosen() -> void:
	_overcast_modal.visible = false
	var kin: KinesisData = _get_active_kinesis()
	if kin == null:
		return
	_enter_aim_mode({ "type": &"vicarious_overcast", "kinesis": kin, "sure_hit": true })


func _on_overcast_memory_chosen(memory: CoreMemoryData) -> void:
	_overcast_modal.visible = false
	var kin: KinesisData = _get_active_kinesis()
	if kin == null:
		return
	_enter_aim_mode({ "type": &"overcast", "memory": memory, "kinesis": kin, "sure_hit": true })


func _on_end_turn_pressed() -> void:
	if _is_input_locked():
		return
	_close_sub_menu()
	_close_overcast_modal()
	_cancel_aim_mode(false)
	combat_manager.end_player_turn()
	_refresh_all_ui()


func _on_incap_finish_pressed() -> void:
	if _is_input_locked():
		return
	combat_manager.perform_finish_off()
	_refresh_all_ui()


func _on_incap_extract_pressed() -> void:
	if _is_input_locked():
		return
	combat_manager.perform_extract()
	_refresh_all_ui()


func _on_incap_leave_pressed() -> void:
	if _is_input_locked():
		return
	if combat_manager.state == CombatManager.CombatState.MORTALLY_WOUNDED:
		combat_manager.perform_end_mortally_wounded_encounter()
	else:
		combat_manager.perform_leave_it()
	_refresh_all_ui()


func _on_restart_pressed() -> void:
	var enemy_res: EnemyData = default_enemy
	if enemy_res == null:
		enemy_res = load(DEFAULT_ENEMY_PATH) as EnemyData
	if bool(GameState.get_narrative_flag(&"clinical_intake_completed", false)):
		if enemy_res != null:
			start_encounter(enemy_res)
		return
	MindViceManager.reset_for_new_run()
	GameState.reset_state()
	VerticalSliceBootstrap.ensure_initialized()
	if enemy_res != null:
		start_encounter(enemy_res)


func _on_vfx_finished(_effect_id: StringName) -> void:
	_refresh_all_ui()


func _on_turn_started(_turn_number: int, _state: CombatManager.CombatState) -> void:
	_ensure_valid_focused_slot()
	_refresh_all_ui()


func _on_ap_changed(_cur: int, _max_ap: int) -> void:
	_refresh_all_ui()


func _on_action_performed(action_id: StringName, target_slot: GameEnums.AnatomicalSlot, hit: bool, meta: Dictionary) -> void:
	if vfx_controller == null:
		return
	var pos: Vector2 = enemy_rig.get_slot_stage_position(target_slot) if enemy_rig != null else Vector2(640.0, 240.0)
	if action_id == &"extract_resisted":
		vfx_controller.play_effect(&"extract_resisted", pos, meta)
	elif not hit:
		vfx_controller.play_effect(&"miss", pos, meta)
	else:
		vfx_controller.play_effect(action_id, pos, meta)


func _on_extraction_resisted() -> void:
	AudioManager.play_sfx(&"miss", 0.08)
	if enemy_rig != null:
		enemy_rig.play_sidestep_miss()
	_refresh_all_ui()


func _on_attack_missed(attacker_is_player: bool, _target_slot: GameEnums.AnatomicalSlot, _action_id: StringName) -> void:
	AudioManager.play_sfx(&"miss", 0.08)
	if attacker_is_player and enemy_rig != null:
		enemy_rig.play_sidestep_miss()


func _on_enemy_action_performed(_slot: GameEnums.AnatomicalSlot, intent: EnemyAIController.PartIntent, hit: bool, _damage: int) -> void:
	if intent == EnemyAIController.PartIntent.DEFEND or intent == EnemyAIController.PartIntent.NONE:
		return
	if enemy_rig != null:
		enemy_rig.play_lunge()
	if vfx_controller != null:
		if hit:
			AudioManager.play_sfx(&"hit_flesh", 0.08)
			vfx_controller.play_effect(&"enemy_attack", Vector2(640.0, 360.0))
		else:
			vfx_controller.play_effect(&"miss", Vector2(640.0, 440.0))


func _on_enemy_incapacitated() -> void:
	_close_sub_menu()
	_close_overcast_modal()
	_cancel_aim_mode(false)
	_refresh_all_ui()


func _on_enemy_decapitated() -> void:
	if enemy_rig != null:
		enemy_rig.play_death_collapse()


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


func _on_distance_changed(new_dist: GameEnums.CombatDistance) -> void:
	if enemy_rig != null:
		enemy_rig.set_distance_scale(new_dist)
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
	_incap_panel.visible = false
	if final_state == CombatManager.CombatState.VICTORY and enemy_rig != null:
		enemy_rig.play_death_collapse()
	_result_banner.visible = true
	match final_state:
		CombatManager.CombatState.VICTORY:
			var obols_str: String = MemoryChainManager.mask_domain_value(&"currency_oboli", str(GameState.obols)) if MemoryChainManager != null else str(GameState.obols)
			_result_label.text = "VICTORY — TARGET NEUTRALIZED (OBOLS: %s)" % obols_str
		CombatManager.CombatState.SPARED_INCAPACITATED:
			_result_label.text = "TARGET LEFT AGONIZING — CONDUIT CLEAR"
		CombatManager.CombatState.FLED:
			_result_label.text = "DISENGAGED FROM THE CONDUIT"
		CombatManager.CombatState.CAPTURED:
			_result_label.text = "SEDATED & CAPTURED — DRAGGED TOWARD THE ABATTOIR"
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
	_dist_label.text = "DIST: %s" % CombatManager._distance_label(combat_manager.current_distance)

	var ap: int = combat_manager.current_ap
	_ap_gem_1.color = COLOR_AP_FULL if ap >= 1 else COLOR_AP_EMPTY
	_ap_gem_2.color = COLOR_AP_FULL if ap >= 2 else COLOR_AP_EMPTY
	_ap_gem_3.visible = (ap >= 3)
	_ap_gem_3.color = COLOR_AP_FULL

	_break_badge.visible = not combat_manager.break_refund_used_this_turn

	var thresh: MindViceManager.ThresholdState = MindViceManager.get_threshold()
	_mind_badge.text = "MIND: %s" % MindViceManager.get_threshold_label(thresh)
	match thresh:
		MindViceManager.ThresholdState.LUCID:
			_mind_badge.add_theme_color_override("font_color", COLOR_IVORY)
		MindViceManager.ThresholdState.CRACKED:
			_mind_badge.add_theme_color_override("font_color", COLOR_BRASS)
		_:
			_mind_badge.add_theme_color_override("font_color", COLOR_CRIMSON)

	var enemy_name: String = combat_manager.get_observed_enemy_name()
	var stance_suffix: String = ""
	if combat_manager.state == CombatManager.CombatState.MORTALLY_WOUNDED:
		stance_suffix = " [FRESH CORPSE]" if combat_manager.enemy_is_fresh_corpse else " [MORTALLY WOUNDED]"
	elif combat_manager.state == CombatManager.CombatState.ENEMY_INCAPACITATED:
		stance_suffix = " [INCAPACITATED]"
	elif combat_manager.is_enemy_prone():
		stance_suffix = " [PRONE]"
	elif combat_manager.is_enemy_staggered():
		stance_suffix = " [STAGGERED]"
	_enemy_title_label.text = "%s%s" % [enemy_name, stance_suffix]

	# Localized Dock Labels + UICorruptionDirector horror overlays (>=50% / >=75%)
	var is_awakened: bool = GameState.is_kinesis_awakened
	_cat_physical_btn.text = UICorruptionDirector.decorate_command_label("physical", LocalizationManager.translate_key("COMBAT_CAT_PHYSICAL"))
	_cat_kinesis_btn.text = LocalizationManager.translate_key("COMBAT_CAT_KINESIS") if is_awakened else "%s [SEALED]" % LocalizationManager.translate_key("COMBAT_CAT_KINESIS")
	_cat_extract_btn.text = UICorruptionDirector.decorate_command_label("extract", LocalizationManager.translate_key("COMBAT_CAT_EXTRACT"))
	_cat_items_btn.text = UICorruptionDirector.decorate_command_label("items", LocalizationManager.translate_key("COMBAT_CAT_ITEMS"))
	_cat_tactics_btn.text = UICorruptionDirector.decorate_command_label("tactics", LocalizationManager.translate_key("COMBAT_CAT_TACTICS"))
	_cat_overcast_btn.text = UICorruptionDirector.decorate_command_label("overcast", LocalizationManager.translate_key("COMBAT_CAT_OVERCAST")) if is_awakened else "OVERCAST [SEALED]"
	_cat_end_turn_btn.text = LocalizationManager.translate_key("COMBAT_CAT_END_TURN")

	var is_mortal_window: bool = (combat_manager.state == CombatManager.CombatState.MORTALLY_WOUNDED)
	var is_incap: bool = (combat_manager.state == CombatManager.CombatState.ENEMY_INCAPACITATED) or is_mortal_window
	_incap_panel.visible = is_incap
	_command_dock.visible = not is_incap
	if is_incap and combat_manager.enemy_data != null:
		if is_mortal_window:
			if combat_manager.enemy_is_fresh_corpse:
				_incap_title_label.text = "FRESH CORPSE — BRAIN INTACT (POST-MORTEM WINDOW)"
				_incap_desc_label.text = "Neural residue lingers briefly in the cooling skull (0 AP):"
				_incap_finish_btn.visible = false
			else:
				_incap_title_label.text = "TARGET MORTALLY WOUNDED — BRAIN INTACT"
				_incap_desc_label.text = "The creature collapses in terminal agony. Extract or end the encounter (0 AP):"
				_incap_finish_btn.visible = true
				_incap_finish_btn.text = "[FINISH OFF] (0 AP)"
			_incap_leave_btn.text = "[END ENCOUNTER] (0 AP)"
		else:
			_incap_title_label.text = "TARGET INCAPACITATED — ALL OFFENSIVE LIMBS SEVERED"
			_incap_desc_label.text = "The creature can no longer fight back. Choose its fate (0 AP):"
			_incap_finish_btn.visible = true
			_incap_finish_btn.text = "[FINISH OFF] (0 AP)"
			_incap_leave_btn.text = "[LEAVE IT] (0 AP)"

		var ex_check: Dictionary = ExtractionSystem.can_extract_from(
			GameState.extraction_band,
			combat_manager.enemy_data.biology_state,
			combat_manager.is_enemy_brain_intact()
		)
		var can_ex: bool = bool(ex_check["allowed"]) and not combat_manager.extracted_while_incapacitated
		_incap_extract_btn.disabled = not can_ex
		_incap_extract_btn.text = "[EXTRACT] (0 AP — GUARANTEED)" if can_ex else "[EXTRACT] (UNAVAILABLE)"

	var is_player_turn: bool = (combat_manager.state == CombatManager.CombatState.PLAYER_TURN) and not _is_input_locked()
	var kin: KinesisData = _get_active_kinesis()
	_cat_physical_btn.disabled = not (is_player_turn and ap >= 1)
	_cat_kinesis_btn.disabled = not (is_player_turn and ap >= 1 and kin != null and is_awakened)
	# Keep EXTRACT selectable when AP >= 1 so player can inspect Extractor Banner requirements even if blocked!
	_cat_extract_btn.disabled = not (is_player_turn and ap >= 1 and combat_manager.enemy_data != null)
	_cat_items_btn.disabled = not (is_player_turn and ap >= 1)
	_cat_tactics_btn.disabled = not (is_player_turn and ap >= 1)
	_cat_end_turn_btn.disabled = not is_player_turn

	var has_unburned: bool = false
	for mem: CoreMemoryData in GameState.core_memories:
		if mem != null and not mem.is_burned:
			has_unburned = true
			break
	var has_vicarious: bool = (
		GameState.anatomy_system != null
		and GameState.anatomy_system.assimilated_exo_memories >= MemoryChainManager.VICARIOUS_OVERCAST_COST
	)
	# Overcast is 0 AP — available only after Awakening while unburned Core or 40 Assimilated Exo remain!
	_cat_overcast_btn.disabled = not (is_player_turn and kin != null and is_awakened and (has_unburned or has_vicarious))

	if _aim_tooltip_panel.visible:
		_refresh_aim_tooltip(_focused_slot)
	if _extract_banner.visible:
		_refresh_extract_banner(true)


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
		GameEnums.ResonanceTag.TIME:
			return "TIME"
		GameEnums.ResonanceTag.KNOWLEDGE:
			return "KNOWLEDGE"
		GameEnums.ResonanceTag.VOID:
			return "VOID"
	return "UNKNOWN"
