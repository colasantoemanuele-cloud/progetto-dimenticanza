class_name StatusMenu
extends Control

## Interactive 5-Layer Anatomical Body & Brain Inspector (ADR-033, ADR-034, W08-E).
## Layers: SKIN, MUSCLES, ORGANS, BONES, NERVOUS SYSTEM (SNP peripheral <-> SNC detailed Brain),
## plus live Body Horror visual corruption overlay, Extraction Graft/Spell/Lobe upgrades,
## Hippocampus Internal vs Exo-Memories & False Self assimilation, and System settings.

signal menu_opened()
signal menu_closed()

const COLOR_IVORY: Color = Color(0.922, 0.890, 0.824, 1.0)
const COLOR_BRASS: Color = Color(0.84, 0.70, 0.38, 1.0)
const COLOR_CRIMSON: Color = Color(0.84, 0.24, 0.24, 1.0)
const COLOR_EMERALD: Color = Color(0.45, 0.84, 0.62, 1.0)
const COLOR_VIOLET: Color = Color(0.74, 0.56, 0.86, 1.0)
const COLOR_MUTED: Color = Color(0.60, 0.58, 0.64, 1.0)

const PLATE_PATHS: Dictionary = {
	BodyModificationData.BodyLayer.SKIN: "res://assets/art/ui/anatomy/body_skin.png",
	BodyModificationData.BodyLayer.MUSCLES: "res://assets/art/ui/anatomy/body_muscles.png",
	BodyModificationData.BodyLayer.ORGANS: "res://assets/art/ui/anatomy/body_organs.png",
	BodyModificationData.BodyLayer.BONES: "res://assets/art/ui/anatomy/body_bones.png",
	BodyModificationData.BodyLayer.NERVOUS_SNP: "res://assets/art/ui/anatomy/body_nervous_snp.png",
	BodyModificationData.BodyLayer.NERVOUS_SNC: "res://assets/art/ui/anatomy/brain_snc_detail.png",
}
const BODY_CORRUPTION_TEX: String = "res://assets/art/ui/anatomy/body_corruption_overlay.png"
const BRAIN_CORRUPTION_TEX: String = "res://assets/art/ui/anatomy/brain_corruption_overlay.png"

@onready var _vitals_header_label: Label = $MainPanel/RootVBox/TopHeader/VitalsHeaderLabel
@onready var _system_toggle_btn: Button = $MainPanel/RootVBox/TopHeader/SystemToggleButton
@onready var _close_hint_label: Label = $MainPanel/RootVBox/TopHeader/CloseHintLabel

@onready var _workspace: Control = $MainPanel/RootVBox/ContentBox/InspectorWorkspace
@onready var _system_page: Control = $MainPanel/RootVBox/ContentBox/SystemPage

@onready var _btn_skin: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/BtnLayerSkin
@onready var _btn_muscles: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/BtnLayerMuscles
@onready var _btn_organs: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/BtnLayerOrgans
@onready var _btn_bones: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/BtnLayerBones
@onready var _btn_nervous: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/BtnLayerNervous
@onready var _nervous_sub_row: HBoxContainer = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/NervousSubRow
@onready var _btn_snp: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/NervousSubRow/BtnNervousSnp
@onready var _btn_snc: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/NervousSubRow/BtnNervousSnc
@onready var _snc_sections_box: VBoxContainer = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/SncSectionsBox
@onready var _btn_snc_graft: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/SncSectionsBox/BtnSncGraft
@onready var _btn_snc_kinesis: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/SncSectionsBox/BtnSncKinesis
@onready var _btn_snc_memories: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/SncSectionsBox/BtnSncMemories
@onready var _btn_snc_lobes: Button = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/LeftNavPanel/LeftNavVBox/SncSectionsBox/BtnSncLobes

@onready var _plate_title_label: Label = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/CenterPlatePanel/PlateVBox/PlateTitleLabel
@onready var _base_plate_tex: TextureRect = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/CenterPlatePanel/PlateVBox/PlateCanvas/BasePlateTexture
@onready var _corruption_overlay_tex: TextureRect = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/CenterPlatePanel/PlateVBox/PlateCanvas/CorruptionOverlayTexture
@onready var _hotspot_container: Control = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/CenterPlatePanel/PlateVBox/PlateCanvas/HotspotContainer
@onready var _body_horror_label: Label = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/CenterPlatePanel/PlateVBox/BodyHorrorLabel

@onready var _mind_vice_bar: MindViceBar = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/RightDetailPanel/RightDetailVBox/MindViceBar
@onready var _detail_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/InspectorWorkspace/RightDetailPanel/RightDetailVBox/DetailScroll/DetailList

@onready var _lang_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/LangRow/LangButton
@onready var _vol_down_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/VolRow/VolDownButton
@onready var _vol_value_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/VolRow/VolValueLabel
@onready var _vol_up_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/VolRow/VolUpButton
@onready var _controls_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/ControlsLabel

var _active_tab: int = 0
var _active_layer: BodyModificationData.BodyLayer = BodyModificationData.BodyLayer.SKIN
var _active_snc_section: StringName = &"lobes"
var _selected_slot_id: StringName = &"epidermis"
var _system_view_open: bool = false
var _master_volume_pct: int = 100


func _ready() -> void:
	visible = false
	_btn_skin.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.SKIN))
	_btn_muscles.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.MUSCLES))
	_btn_organs.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.ORGANS))
	_btn_bones.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.BONES))
	_btn_nervous.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.NERVOUS_SNC))
	_btn_snp.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.NERVOUS_SNP))
	_btn_snc.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.NERVOUS_SNC))

	_btn_snc_graft.pressed.connect(_select_snc_section.bind(&"graft"))
	_btn_snc_kinesis.pressed.connect(_select_snc_section.bind(&"kinesis"))
	_btn_snc_memories.pressed.connect(_select_snc_section.bind(&"memories"))
	_btn_snc_lobes.pressed.connect(_select_snc_section.bind(&"lobes"))

	_system_toggle_btn.pressed.connect(_on_system_toggle_pressed)
	_lang_btn.pressed.connect(_on_lang_toggle_pressed)
	_vol_down_btn.pressed.connect(_on_volume_delta.bind(-10))
	_vol_up_btn.pressed.connect(_on_volume_delta.bind(10))

	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)
	if not GameState.anatomy_changed.is_connected(_on_anatomy_changed):
		GameState.anatomy_changed.connect(_on_anatomy_changed)

	select_layer(BodyModificationData.BodyLayer.ORGANS)
	refresh_all()


func is_menu_open() -> bool:
	return visible


func open_menu() -> void:
	if visible:
		return
	visible = true
	refresh_all()
	_btn_organs.call_deferred("grab_focus")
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


## Backward-compatible tab selector (0=Body/Status, 1=Hippocampus/Memories, 2=Kinesis/Graft, 3=System).
func select_tab(tab_index: int) -> void:
	_active_tab = clampi(tab_index, 0, 3)
	match _active_tab:
		0:
			_system_view_open = false
			_active_layer = BodyModificationData.BodyLayer.ORGANS
		1:
			_system_view_open = false
			_active_layer = BodyModificationData.BodyLayer.NERVOUS_SNC
			_active_snc_section = &"memories"
		2:
			_system_view_open = false
			_active_layer = BodyModificationData.BodyLayer.NERVOUS_SNC
			_active_snc_section = &"kinesis"
		3:
			_system_view_open = true
	refresh_all()


func get_active_tab() -> int:
	return _active_tab


func select_layer(layer: BodyModificationData.BodyLayer) -> void:
	_system_view_open = false
	_active_layer = layer
	_active_tab = 0 if layer != BodyModificationData.BodyLayer.NERVOUS_SNC else 2
	match layer:
		BodyModificationData.BodyLayer.SKIN:
			_selected_slot_id = &"epidermis"
		BodyModificationData.BodyLayer.MUSCLES:
			_selected_slot_id = &"upper_musculature"
		BodyModificationData.BodyLayer.ORGANS:
			_selected_slot_id = &"heart"
		BodyModificationData.BodyLayer.BONES:
			_selected_slot_id = &"spine"
		BodyModificationData.BodyLayer.NERVOUS_SNP:
			_selected_slot_id = &"peripheral_reflexes"
		BodyModificationData.BodyLayer.NERVOUS_SNC:
			_selected_slot_id = &"extraction_graft"
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _select_snc_section(section: StringName) -> void:
	_system_view_open = false
	_active_layer = BodyModificationData.BodyLayer.NERVOUS_SNC
	_active_snc_section = section
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _on_system_toggle_pressed() -> void:
	_system_view_open = not _system_view_open
	_active_tab = 3 if _system_view_open else 0
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func get_visual_corruption_alpha() -> float:
	if _corruption_overlay_tex == null:
		return 0.0
	return _corruption_overlay_tex.modulate.a


func get_active_layer() -> BodyModificationData.BodyLayer:
	return _active_layer


func refresh_all() -> void:
	if not is_node_ready():
		return

	var anat: BodyAnatomySystem = GameState.anatomy_system
	var self_pct: int = int(round(anat.sense_of_self)) if anat != null else 100
	_vitals_header_label.text = "HP %d/%d  |  OBOLS %d  |  SELF %d%%" % [
		GameState.player_hp,
		GameState.player_max_hp,
		GameState.obols,
		self_pct,
	]
	_system_toggle_btn.text = "BACK" if _system_view_open else LocalizationManager.translate_key("MENU_TAB_SYSTEM")
	_close_hint_label.text = "[TAB/I/ESC]"

	_workspace.visible = not _system_view_open
	_system_page.visible = _system_view_open

	if _system_view_open:
		_refresh_system_tab()
		return

	_refresh_nav_buttons()
	_refresh_center_plate()
	_refresh_right_details()


func _refresh_nav_buttons() -> void:
	var is_nervous: bool = (
		_active_layer == BodyModificationData.BodyLayer.NERVOUS_SNP
		or _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC
	)
	_nervous_sub_row.visible = is_nervous
	_snc_sections_box.visible = (_active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC)

	_btn_skin.add_theme_color_override("font_color", COLOR_BRASS if _active_layer == BodyModificationData.BodyLayer.SKIN else COLOR_IVORY)
	_btn_muscles.add_theme_color_override("font_color", COLOR_BRASS if _active_layer == BodyModificationData.BodyLayer.MUSCLES else COLOR_IVORY)
	_btn_organs.add_theme_color_override("font_color", COLOR_BRASS if _active_layer == BodyModificationData.BodyLayer.ORGANS else COLOR_IVORY)
	_btn_bones.add_theme_color_override("font_color", COLOR_BRASS if _active_layer == BodyModificationData.BodyLayer.BONES else COLOR_IVORY)
	_btn_nervous.add_theme_color_override("font_color", COLOR_BRASS if is_nervous else COLOR_IVORY)
	_btn_snp.add_theme_color_override("font_color", COLOR_BRASS if _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNP else COLOR_MUTED)
	_btn_snc.add_theme_color_override("font_color", COLOR_BRASS if _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC else COLOR_MUTED)

	_btn_snc_graft.add_theme_color_override("font_color", COLOR_EMERALD if _active_snc_section == &"graft" else COLOR_IVORY)
	_btn_snc_kinesis.add_theme_color_override("font_color", COLOR_EMERALD if _active_snc_section == &"kinesis" else COLOR_IVORY)
	_btn_snc_memories.add_theme_color_override("font_color", COLOR_EMERALD if _active_snc_section == &"memories" else COLOR_IVORY)
	_btn_snc_lobes.add_theme_color_override("font_color", COLOR_EMERALD if _active_snc_section == &"lobes" else COLOR_IVORY)


func _refresh_center_plate() -> void:
	var anat: BodyAnatomySystem = GameState.anatomy_system
	var tex_path: String = String(PLATE_PATHS.get(_active_layer, PLATE_PATHS[BodyModificationData.BodyLayer.SKIN]))
	if ResourceLoader.exists(tex_path):
		_base_plate_tex.texture = ResourceLoader.load(tex_path) as Texture2D

	var is_brain: bool = (_active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC)
	var cor_path: String = BRAIN_CORRUPTION_TEX if is_brain else BODY_CORRUPTION_TEX
	if ResourceLoader.exists(cor_path):
		_corruption_overlay_tex.texture = ResourceLoader.load(cor_path) as Texture2D

	# Live Body Horror Visual Corruption driven by MindVice corruption, somatic dissociation & False Self!
	var horror_intensity: float = anat.get_body_horror_intensity() if anat != null else 0.0
	_corruption_overlay_tex.modulate = Color(1.0, 1.0, 1.0, clampf(horror_intensity * 0.95, 0.0, 0.95))
	_base_plate_tex.modulate = Color.WHITE.lerp(Color(0.86, 0.66, 0.72, 1.0), horror_intensity * 0.65)

	match _active_layer:
		BodyModificationData.BodyLayer.SKIN:
			_plate_title_label.text = "1. SKIN — EPIDERMIS"
		BodyModificationData.BodyLayer.MUSCLES:
			_plate_title_label.text = "2. MUSCLES — FIBERS"
		BodyModificationData.BodyLayer.ORGANS:
			_plate_title_label.text = "3. ORGANS — VISCERA"
		BodyModificationData.BodyLayer.BONES:
			_plate_title_label.text = "4. BONES — SKELETON"
		BodyModificationData.BodyLayer.NERVOUS_SNP:
			_plate_title_label.text = "5A. SNP — PERIPHERAL"
		BodyModificationData.BodyLayer.NERVOUS_SNC:
			_plate_title_label.text = "5B. SNC — CEREBRUM"

	var mut_pct: int = int(round(horror_intensity * 100.0))
	if mut_pct >= 60:
		_body_horror_label.text = "MUTATION: %d%% [SEVERE]" % mut_pct
		_body_horror_label.add_theme_color_override("font_color", COLOR_CRIMSON)
	elif mut_pct >= 25:
		_body_horror_label.text = "MUTATION: %d%% [SPREADING]" % mut_pct
		_body_horror_label.add_theme_color_override("font_color", COLOR_BRASS)
	else:
		_body_horror_label.text = "TISSUE: STABLE (%d%%)" % mut_pct
		_body_horror_label.add_theme_color_override("font_color", COLOR_EMERALD)

	_rebuild_hotspots()


func _rebuild_hotspots() -> void:
	for child: Node in _hotspot_container.get_children():
		child.queue_free()

	if _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC:
		_add_hotspot("Frontal", Vector2(0.18, 0.28), _select_snc_section.bind(&"lobes"), _active_snc_section == &"lobes")
		_add_hotspot("Senses", Vector2(0.58, 0.24), _select_snc_section.bind(&"kinesis"), _active_snc_section == &"kinesis")
		_add_hotspot("Hippo", Vector2(0.32, 0.58), _select_snc_section.bind(&"memories"), _active_snc_section == &"memories")
		_add_hotspot("Graft", Vector2(0.42, 0.78), _select_snc_section.bind(&"graft"), _active_snc_section == &"graft")
	elif _active_layer == BodyModificationData.BodyLayer.ORGANS:
		_add_hotspot("Heart", Vector2(0.42, 0.34), _select_body_slot.bind(&"heart"), _selected_slot_id == &"heart")
		_add_hotspot("Lungs", Vector2(0.24, 0.44), _select_body_slot.bind(&"lungs"), _selected_slot_id == &"lungs")
	elif _active_layer == BodyModificationData.BodyLayer.SKIN:
		_add_hotspot("Dermis", Vector2(0.34, 0.36), _select_body_slot.bind(&"epidermis"), true)
	elif _active_layer == BodyModificationData.BodyLayer.MUSCLES:
		_add_hotspot("Fibers", Vector2(0.34, 0.36), _select_body_slot.bind(&"upper_musculature"), true)
	elif _active_layer == BodyModificationData.BodyLayer.BONES:
		_add_hotspot("Spine", Vector2(0.34, 0.40), _select_body_slot.bind(&"spine"), true)
	elif _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNP:
		_add_hotspot("Plexus", Vector2(0.34, 0.42), _select_body_slot.bind(&"peripheral_reflexes"), true)


func _add_hotspot(label_txt: String, norm_pos: Vector2, callback: Callable, is_active: bool) -> void:
	var btn: Button = Button.new()
	btn.text = label_txt
	btn.add_theme_font_size_override("font_size", 7)
	btn.add_theme_color_override("font_color", COLOR_BRASS if is_active else COLOR_IVORY)
	btn.layout_mode = 1
	btn.anchor_left = norm_pos.x
	btn.anchor_top = norm_pos.y
	btn.anchor_right = minf(0.98, norm_pos.x + 0.36)
	btn.anchor_bottom = minf(0.96, norm_pos.y + 0.12)
	btn.pressed.connect(callback)
	_hotspot_container.add_child(btn)


func _select_body_slot(slot_id: StringName) -> void:
	_selected_slot_id = slot_id
	AudioManager.play_sfx(&"ui_click", 0.04)
	_refresh_center_plate()
	_refresh_right_details()


func _refresh_right_details() -> void:
	if _mind_vice_bar != null:
		_mind_vice_bar.apply_vice_state(
			MindViceManager.get_left_pressure(),
			MindViceManager.get_current_lucidity(),
			MindViceManager.cap_dimenticanza,
			MindViceManager.get_threshold()
		)

	for child: Node in _detail_list.get_children():
		child.queue_free()

	var anat: BodyAnatomySystem = GameState.anatomy_system
	if anat == null:
		return

	if _active_layer != BodyModificationData.BodyLayer.NERVOUS_SNC:
		_populate_body_layer_details(anat)
	else:
		match _active_snc_section:
			&"graft":
				_populate_snc_graft_details(anat)
			&"kinesis":
				_populate_snc_kinesis_details(anat)
			&"memories":
				_populate_snc_memories_details(anat)
			_:
				_populate_snc_lobes_details(anat)


func _populate_body_layer_details(anat: BodyAnatomySystem) -> void:
	var installed: Array[BodyModificationData] = anat.get_mods_for_layer(_active_layer)
	_add_detail_header("INSTALLED TISSUE / AUGMENT")
	for mod: BodyModificationData in installed:
		var kind: String = "[CYBER]" if mod.is_cybernetic else "[BIO]"
		_add_detail_line("%s %s (Tier %d)" % [mod.name_key, kind, mod.tier], COLOR_BRASS if mod.slot_id == _selected_slot_id else COLOR_IVORY)
		_add_detail_line("  %s" % mod.description_key, COLOR_MUTED)
		var stats: String = "  HP+%d | Acc+%d%% | Sev+%.2f | DR+%d" % [
			mod.max_hp_bonus,
			int(round(mod.accuracy_bonus * 100.0)),
			mod.sever_bonus,
			mod.damage_reduction,
		]
		_add_detail_line(stats, COLOR_EMERALD)

	var upgrades: Array[BodyModificationData] = anat.get_available_upgrades_for_layer(_active_layer)
	if not upgrades.is_empty():
		_add_detail_header("AVAILABLE GRAFT / REPLACEMENT")
		for upg: BodyModificationData in upgrades:
			_add_detail_line(upg.name_key, COLOR_IVORY)
			_add_detail_line("  %s" % upg.description_key, COLOR_MUTED)
			var can_afford: bool = GameState.obols >= upg.obol_upgrade_cost
			_add_action_button(
				"INSTALL (%d Obols)" % upg.obol_upgrade_cost,
				not can_afford,
				_on_install_mod_pressed.bind(upg)
			)
	else:
		_add_detail_line("Layer surgically maximized for this sector.", COLOR_EMERALD)


func _populate_snc_graft_details(anat: BodyAnatomySystem) -> void:
	_add_detail_header("EXTRACTION GRAFT (BRAINSTEM / LIMBIC)")
	_add_detail_line("Band: %s" % _extraction_band_name(GameState.extraction_band), COLOR_EMERALD)
	_add_detail_line("Current Tier: %d / 3" % anat.extraction_graft_tier, COLOR_BRASS)
	_add_detail_line(
		"Bonus: +%d%% Active Extract Odds | -%d Corruption/Extract" % [
			int(round(anat.get_total_extraction_bonus() * 100.0)),
			int(anat.get_extraction_corruption_discount()),
		],
		COLOR_IVORY
	)
	if anat.extraction_graft_tier < 3:
		_add_action_button(
			"UPGRADE GRAFT -> Tier %d (12 Obols)" % (anat.extraction_graft_tier + 1),
			GameState.obols < 12,
			_on_upgrade_graft_pressed
		)
	else:
		_add_detail_line("Extraction Graft tuned to maximum mortal tolerance.", COLOR_EMERALD)


func _populate_snc_kinesis_details(anat: BodyAnatomySystem) -> void:
	_add_detail_header("KINESIS NODES & SPELL ENHANCEMENT")
	if GameState.unlocked_kinesis.is_empty():
		_add_detail_line("No Kinesis awakened.", COLOR_MUTED)
		return
	for kin: KinesisData in GameState.unlocked_kinesis:
		if kin == null:
			continue
		_add_detail_line("%s [%s]" % [kin.name_key, _tag_label(kin.resonance_tag)], COLOR_BRASS)
		for sp: KinesisSpellData in kin.spells:
			if sp == null:
				continue
			var rank: int = anat.get_spell_rank(sp.spell_id)
			var sp_name: String = LocalizationManager.translate_key(sp.name_key)
			_add_detail_line(
				"  • %s [Rank %d/3 | %d AP | Buf %d]" % [sp_name, rank, sp.ap_cost, sp.buffer_cost],
				COLOR_IVORY
			)
			if rank < 3:
				_add_action_button(
					"ENHANCE %s -> R%d (10 Obols)" % [sp_name, rank + 1],
					GameState.obols < 10,
					_on_upgrade_spell_pressed.bind(sp.spell_id)
				)


func _populate_snc_memories_details(anat: BodyAnatomySystem) -> void:
	_add_detail_header("HIPPOCAMPUS — INTERNAL CORE MEMORIES")
	for mem: CoreMemoryData in GameState.core_memories:
		if mem == null:
			continue
		var tag_str: String = _tag_label(mem.resonance_tag)
		if mem.is_burned:
			_add_detail_line("[%s] %s" % [tag_str, LocalizationManager.translate_key("MENU_MEMORY_BURNED")], COLOR_CRIMSON)
		else:
			var star: String = " *" if mem.is_beloved_anchor else ""
			_add_detail_line("[%s] %s%s" % [tag_str, mem.title_key, star], COLOR_IVORY)

	_add_detail_header("EXO-MEMORIES & FALSE SELF (ADR-034)")
	var ratio: float = anat.get_exo_to_personal_ratio()
	var assim_col: Color = COLOR_CRIMSON if anat.assimilated_exo_memories > 0.0 else COLOR_VIOLET
	_add_detail_line(
		"Sense of Self: %d%%  |  Assimilated Exo: %d" % [int(round(anat.sense_of_self)), int(round(anat.assimilated_exo_memories))],
		assim_col
	)
	_add_detail_line(
		"Exo/Personal Ratio: %.2f (Threshold: %.2f)" % [ratio, BodyAnatomySystem.EXO_ASSIMILATION_RATIO_THRESHOLD],
		COLOR_BRASS if ratio >= 1.0 else COLOR_MUTED
	)
	if anat.assimilated_exo_memories > 0.0:
		_add_detail_line("WARNING: Foreign memories masquerading as your own!", COLOR_CRIMSON)

	for tag_val: int in GameEnums.ResonanceTag.values():
		var tag: GameEnums.ResonanceTag = tag_val as GameEnums.ResonanceTag
		_add_detail_line(
			"  [%s] Buf:%d | Exo:%d" % [_tag_label(tag), GameState.get_experience(tag), GameState.get_exo_memory(tag)],
			COLOR_BRASS
		)


func _populate_snc_lobes_details(anat: BodyAnatomySystem) -> void:
	_add_detail_header("CEREBRAL LOBES & CORRUPTION TRADE-OFFS")
	var order: Array[BrainLobeData.BrainLobeType] = [
		BrainLobeData.BrainLobeType.FRONTAL_IDENTITY,
		BrainLobeData.BrainLobeType.LANGUAGE_BROCA_WERNICKE,
		BrainLobeData.BrainLobeType.TEMPORAL_HIPPOCAMPUS,
		BrainLobeData.BrainLobeType.PARIETAL_OCCIPITAL_SENSES,
		BrainLobeData.BrainLobeType.LIMBIC_INSTINCT,
	]
	for lt: BrainLobeData.BrainLobeType in order:
		var lobe: BrainLobeData = anat.get_lobe(lt)
		if lobe == null:
			continue
		var col: Color = COLOR_CRIMSON if lobe.integrity < 60.0 else COLOR_IVORY
		_add_detail_line("%s [R%d/3]" % [lobe.name_key, lobe.upgrade_level], COLOR_BRASS)
		var trade_str: String = "  Integ:%d%% | Cor:%d%%" % [int(round(lobe.integrity)), int(round(lobe.corruption_affinity))]
		if lobe.language_penalty > 0.01:
			trade_str += " | Lang:-%d%%" % int(round(lobe.language_penalty * 100.0))
		if lobe.sense_bonus > 0.005:
			trade_str += " | Sense:+%d%%" % int(round(lobe.sense_bonus * 100.0))
		if lobe.extraction_bonus > 0.005:
			trade_str += " | Ext:+%d%%" % int(round(lobe.extraction_bonus * 100.0))
		_add_detail_line(trade_str, col)
		if lobe.upgrade_level < 3:
			_add_action_button(
				"UPGRADE LOBE -> R%d (12 Obols)" % (lobe.upgrade_level + 1),
				GameState.obols < 12,
				_on_upgrade_lobe_pressed.bind(lt)
			)


func _add_detail_header(txt: String) -> void:
	var lbl: Label = Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", COLOR_BRASS)
	_detail_list.add_child(lbl)


func _add_detail_line(txt: String, col: Color) -> void:
	var lbl: Label = Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 7)
	lbl.add_theme_color_override("font_color", col)
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_list.add_child(lbl)


func _add_action_button(txt: String, is_disabled: bool, callback: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = txt
	btn.disabled = is_disabled
	btn.add_theme_font_size_override("font_size", 7)
	btn.add_theme_color_override("font_color", COLOR_MUTED if is_disabled else COLOR_EMERALD)
	btn.pressed.connect(callback)
	_detail_list.add_child(btn)


func _on_install_mod_pressed(mod: BodyModificationData) -> void:
	if GameState.anatomy_system.install_or_replace_mod(mod, true):
		AudioManager.play_sfx(&"etcher_save", 0.04)
		refresh_all()


func _on_upgrade_graft_pressed() -> void:
	if GameState.anatomy_system.upgrade_extraction_mod(12):
		AudioManager.play_sfx(&"etcher_save", 0.04)
		refresh_all()


func _on_upgrade_spell_pressed(spell_id: StringName) -> void:
	if GameState.anatomy_system.upgrade_kinesis_spell(spell_id, 10):
		AudioManager.play_sfx(&"etcher_save", 0.04)
		refresh_all()


func _on_upgrade_lobe_pressed(lobe_type: BrainLobeData.BrainLobeType) -> void:
	if GameState.anatomy_system.upgrade_brain_lobe(lobe_type, 12):
		AudioManager.play_sfx(&"etcher_save", 0.04)
		refresh_all()


func _refresh_system_tab() -> void:
	var loc: String = LocalizationManager.get_current_locale().to_upper()
	_lang_btn.text = "%s: %s" % [LocalizationManager.translate_key("MENU_LANG_TOGGLE"), loc]
	_vol_value_label.text = "%s: %d%%" % [LocalizationManager.translate_key("MENU_AUDIO_VOL"), _master_volume_pct]
	_controls_label.text = LocalizationManager.translate_key("MENU_CONTROLS_TEXT")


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
		refresh_all()


func _on_anatomy_changed() -> void:
	if visible:
		refresh_all()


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
