class_name StatusMenu
extends Control

## On-demand Fear & Hunger-style status & grimoire overlay (W08-B Zero-HUD Exploration).
## Tabs: 0=STATUS, 1=MEMORIES, 2=KINESIS & IMPLANTS, 3=SYSTEM.

signal menu_opened()
signal menu_closed()

const COLOR_IVORY: Color = Color(0.922, 0.890, 0.824, 1.0)
const COLOR_BRASS: Color = Color(0.78, 0.65, 0.36, 1.0)
const COLOR_CRIMSON: Color = Color(0.76, 0.24, 0.24, 1.0)
const COLOR_MUTED: Color = Color(0.62, 0.60, 0.66, 1.0)

@onready var _tab_status_btn: Button = $MainPanel/RootVBox/TabBar/TabStatusButton
@onready var _tab_memories_btn: Button = $MainPanel/RootVBox/TabBar/TabMemoriesButton
@onready var _tab_kinesis_btn: Button = $MainPanel/RootVBox/TabBar/TabKinesisButton
@onready var _tab_system_btn: Button = $MainPanel/RootVBox/TabBar/TabSystemButton
@onready var _close_hint_label: Label = $MainPanel/RootVBox/TabBar/CloseHintLabel

@onready var _status_page: Control = $MainPanel/RootVBox/ContentBox/StatusPage
@onready var _memories_page: Control = $MainPanel/RootVBox/ContentBox/MemoriesPage
@onready var _kinesis_page: Control = $MainPanel/RootVBox/ContentBox/KinesisPage
@onready var _system_page: Control = $MainPanel/RootVBox/ContentBox/SystemPage

@onready var _portrait_rect: TextureRect = $MainPanel/RootVBox/ContentBox/StatusPage/LeftCol/PortraitFrame/PortraitRect
@onready var _mind_vice_bar: MindViceBar = $MainPanel/RootVBox/ContentBox/StatusPage/RightCol/MindViceBar
@onready var _hp_label: Label = $MainPanel/RootVBox/ContentBox/StatusPage/RightCol/VitalsRow/HpLabel
@onready var _obols_label: Label = $MainPanel/RootVBox/ContentBox/StatusPage/RightCol/VitalsRow/ObolsLabel
@onready var _band_label: Label = $MainPanel/RootVBox/ContentBox/StatusPage/RightCol/BandLabel
@onready var _threshold_note_label: Label = $MainPanel/RootVBox/ContentBox/StatusPage/RightCol/ThresholdNoteLabel

@onready var _memories_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/MemoriesPage/CoreMemoriesList
@onready var _buffers_grid: GridContainer = $MainPanel/RootVBox/ContentBox/MemoriesPage/BuffersGrid

@onready var _kinesis_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/KinesisPage/KinesisPanel/KinesisScroll/KinesisList
@onready var _implants_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/KinesisPage/ImplantsPanel/ImplantsList

@onready var _lang_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/LangRow/LangButton
@onready var _vol_down_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/VolRow/VolDownButton
@onready var _vol_value_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/VolRow/VolValueLabel
@onready var _vol_up_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/VolRow/VolUpButton
@onready var _controls_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/ControlsLabel

var _active_tab: int = 0
var _master_volume_pct: int = 100


func _ready() -> void:
	visible = false
	_tab_status_btn.pressed.connect(select_tab.bind(0))
	_tab_memories_btn.pressed.connect(select_tab.bind(1))
	_tab_kinesis_btn.pressed.connect(select_tab.bind(2))
	_tab_system_btn.pressed.connect(select_tab.bind(3))
	_lang_btn.pressed.connect(_on_lang_toggle_pressed)
	_vol_down_btn.pressed.connect(_on_volume_delta.bind(-10))
	_vol_up_btn.pressed.connect(_on_volume_delta.bind(10))

	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)

	var portrait_tex: Texture2D = ResourceLoader.load("res://assets/art/portraits/portrait_player.png") as Texture2D
	if _portrait_rect != null and portrait_tex != null:
		_portrait_rect.texture = portrait_tex

	select_tab(0)
	refresh_all()


func is_menu_open() -> bool:
	return visible


func open_menu() -> void:
	if visible:
		return
	visible = true
	refresh_all()
	_focus_active_tab_button()
	AudioManager.play_sfx(&"ui_click", 0.04)
	menu_opened.emit()


func close_menu() -> void:
	if not visible:
		return
	visible = false
	AudioManager.play_sfx(&"ui_click", 0.04)
	menu_closed.emit()


func toggle_menu() -> bool:
	if visible:
		close_menu()
		return false
	open_menu()
	return true


func select_tab(tab_index: int) -> void:
	_active_tab = clampi(tab_index, 0, 3)
	if not is_node_ready():
		return
	_status_page.visible = (_active_tab == 0)
	_memories_page.visible = (_active_tab == 1)
	_kinesis_page.visible = (_active_tab == 2)
	_system_page.visible = (_active_tab == 3)
	_update_tab_button_colors()
	refresh_all()


func get_active_tab() -> int:
	return _active_tab


func refresh_all() -> void:
	if not is_node_ready():
		return

	_tab_status_btn.text = LocalizationManager.translate_key("MENU_TAB_STATUS")
	_tab_memories_btn.text = LocalizationManager.translate_key("MENU_TAB_MEMORIES")
	_tab_kinesis_btn.text = LocalizationManager.translate_key("MENU_TAB_KINESIS")
	_tab_system_btn.text = LocalizationManager.translate_key("MENU_TAB_SYSTEM")
	_close_hint_label.text = LocalizationManager.translate_key("MENU_CLOSE_HINT")

	_refresh_status_tab()
	_refresh_memories_tab()
	_refresh_kinesis_tab()
	_refresh_system_tab()


func _refresh_status_tab() -> void:
	if _mind_vice_bar != null:
		_mind_vice_bar.apply_vice_state(
			MindViceManager.get_left_pressure(),
			MindViceManager.get_current_lucidity(),
			MindViceManager.cap_dimenticanza,
			MindViceManager.get_threshold()
		)
	_hp_label.text = "HP: %d / %d" % [GameState.player_hp, GameState.player_max_hp]
	_obols_label.text = "OBOLS: %d" % GameState.obols
	_band_label.text = "Extraction Band: %s" % _extraction_band_name(GameState.extraction_band)

	var thresh: MindViceManager.ThresholdState = MindViceManager.get_threshold()
	match thresh:
		MindViceManager.ThresholdState.LUCID:
			_threshold_note_label.text = "Synaptic State: LUCID — Sensory intake steady."
			_threshold_note_label.add_theme_color_override("font_color", COLOR_IVORY)
		MindViceManager.ThresholdState.CRACKED:
			_threshold_note_label.text = "Synaptic State: CRACKED — Vascular pulse rising."
			_threshold_note_label.add_theme_color_override("font_color", COLOR_BRASS)
		MindViceManager.ThresholdState.FRACTURED:
			_threshold_note_label.text = "Synaptic State: FRACTURED — Perception unreliable."
			_threshold_note_label.add_theme_color_override("font_color", COLOR_CRIMSON)
		_:
			_threshold_note_label.text = "Synaptic State: COLLAPSE — Motor cadence halved."
			_threshold_note_label.add_theme_color_override("font_color", COLOR_CRIMSON)


func _refresh_memories_tab() -> void:
	for child: Node in _memories_list.get_children():
		child.queue_free()

	for mem: CoreMemoryData in GameState.core_memories:
		if mem == null:
			continue
		var lbl: Label = Label.new()
		lbl.add_theme_font_size_override("font_size", 9)
		var tag_str: String = _tag_label(mem.resonance_tag)
		if mem.is_burned:
			lbl.text = "[%s]  %s" % [tag_str, LocalizationManager.translate_key("MENU_MEMORY_BURNED")]
			lbl.add_theme_color_override("font_color", COLOR_CRIMSON)
		else:
			var anchor_mark: String = "  *" if mem.is_beloved_anchor else ""
			lbl.text = "[%s]  %s%s" % [tag_str, mem.title_key, anchor_mark]
			lbl.add_theme_color_override("font_color", COLOR_IVORY)
		_memories_list.add_child(lbl)

	for child: Node in _buffers_grid.get_children():
		child.queue_free()

	for tag_val: int in GameEnums.ResonanceTag.values():
		var tag: GameEnums.ResonanceTag = tag_val as GameEnums.ResonanceTag
		var buf: int = GameState.get_experience(tag)
		var exo: int = GameState.get_exo_memory(tag)
		var b_lbl: Label = Label.new()
		b_lbl.add_theme_font_size_override("font_size", 8)
		b_lbl.add_theme_color_override("font_color", COLOR_BRASS)
		b_lbl.text = "[%s] Buf:%d | Exo:%d" % [_tag_label(tag), buf, exo]
		_buffers_grid.add_child(b_lbl)


func _refresh_kinesis_tab() -> void:
	for child: Node in _kinesis_list.get_children():
		child.queue_free()

	if GameState.unlocked_kinesis.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.add_theme_font_size_override("font_size", 9)
		empty_lbl.add_theme_color_override("font_color", COLOR_MUTED)
		empty_lbl.text = "No Kinesis awakened."
		_kinesis_list.add_child(empty_lbl)
	else:
		for kin: KinesisData in GameState.unlocked_kinesis:
			if kin == null:
				continue
			var hdr: Label = Label.new()
			hdr.add_theme_font_size_override("font_size", 9)
			hdr.add_theme_color_override("font_color", COLOR_BRASS)
			hdr.text = "%s  [%s]" % [kin.name_key, _tag_label(kin.resonance_tag)]
			_kinesis_list.add_child(hdr)

			for sp: KinesisSpellData in kin.spells:
				if sp == null:
					continue
				var sp_lbl: Label = Label.new()
				sp_lbl.add_theme_font_size_override("font_size", 8)
				sp_lbl.add_theme_color_override("font_color", COLOR_IVORY)
				sp_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				var sp_name: String = LocalizationManager.translate_key(sp.name_key)
				var sp_desc: String = LocalizationManager.translate_key(sp.description_key)
				var cor_note: String = " | +%d Cor" % int(sp.corruption_cost) if sp.corruption_cost > 0.0 else ""
				sp_lbl.text = "  • %s [%d AP | Buf %d%s] — %s" % [sp_name, sp.ap_cost, sp.buffer_cost, cor_note, sp_desc]
				_kinesis_list.add_child(sp_lbl)

	for child: Node in _implants_list.get_children():
		child.queue_free()

	if GameState.equipped_implants.is_empty():
		var no_imp: Label = Label.new()
		no_imp.add_theme_font_size_override("font_size", 8)
		no_imp.add_theme_color_override("font_color", COLOR_MUTED)
		no_imp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		no_imp.text = LocalizationManager.translate_key("MENU_NO_IMPLANTS")
		_implants_list.add_child(no_imp)
	else:
		for imp: ImplantData in GameState.equipped_implants:
			if imp == null:
				continue
			var imp_lbl: Label = Label.new()
			imp_lbl.add_theme_font_size_override("font_size", 8)
			imp_lbl.add_theme_color_override("font_color", COLOR_IVORY)
			imp_lbl.text = "• %s (ATK+%d DEF+%d)" % [imp.name_key, imp.attack_bonus, imp.defense_bonus]
			_implants_list.add_child(imp_lbl)


func _refresh_system_tab() -> void:
	var loc: String = LocalizationManager.get_current_locale().to_upper()
	_lang_btn.text = "%s: %s" % [LocalizationManager.translate_key("MENU_LANG_TOGGLE"), loc]
	_vol_value_label.text = "%s: %d%%" % [LocalizationManager.translate_key("MENU_AUDIO_VOL"), _master_volume_pct]
	_controls_label.text = LocalizationManager.translate_key("MENU_CONTROLS_TEXT")


func _update_tab_button_colors() -> void:
	var btns: Array[Button] = [_tab_status_btn, _tab_memories_btn, _tab_kinesis_btn, _tab_system_btn]
	for i: int in range(btns.size()):
		btns[i].add_theme_color_override("font_color", COLOR_BRASS if i == _active_tab else COLOR_IVORY)


func _focus_active_tab_button() -> void:
	var btns: Array[Button] = [_tab_status_btn, _tab_memories_btn, _tab_kinesis_btn, _tab_system_btn]
	if _active_tab >= 0 and _active_tab < btns.size() and btns[_active_tab] != null:
		btns[_active_tab].call_deferred("grab_focus")


func _on_lang_toggle_pressed() -> void:
	var next_loc: String = "it" if LocalizationManager.get_current_locale() == "en" else "en"
	LocalizationManager.set_locale(next_loc)
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _on_volume_delta(delta: int) -> void:
	_master_volume_pct = clampi(_master_volume_pct + delta, 0, 100)
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		if _master_volume_pct <= 0:
			AudioServer.set_bus_mute(bus_idx, true)
		else:
			AudioServer.set_bus_mute(bus_idx, false)
			AudioServer.set_bus_volume_db(bus_idx, linear_to_db(float(_master_volume_pct) / 100.0))
	AudioManager.play_sfx(&"ui_click", 0.04)
	_refresh_system_tab()


func _on_locale_changed(_new_locale: String) -> void:
	refresh_all()


func _on_mind_vice_updated(_l: float, _luc: float, _f: float, _t: MindViceManager.ThresholdState) -> void:
	if visible:
		_refresh_status_tab()


static func _extraction_band_name(band: GameEnums.ExtractionBand) -> String:
	match band:
		GameEnums.ExtractionBand.BETA_GAMMA:
			return "Beta-Gamma (Telepath)"
		GameEnums.ExtractionBand.THETA_DELTA:
			return "Theta-Delta (Oneirophage)"
		GameEnums.ExtractionBand.POST_MORTEM:
			return "Post-Mortem (Necromancer)"
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			return "Limbic-Preverbal (Druid)"
		_:
			return "None (Un-tuned / The Shell)"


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
