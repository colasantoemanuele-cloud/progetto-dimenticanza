class_name StatusMenu
extends Control

## 1280x720 Crisp HD 5-Tab Character Menu & 100% Read-Only Anatomical Inspector (ADR-033, ADR-034, W08-F).
## Tabs: 0=ANATOMY (read-only 5 layers, 6 organs, 6 brain lobes, face/hands/feet zoom),
##       1=INVENTORY, 2=MEMORIES, 3=KINESIS, 4=SYSTEM.
## Quick tab cycling via Q / E or Gamepad LB / RB while open.

signal menu_opened()
signal menu_closed()

enum MenuTab {
	ANATOMY = 0,
	INVENTORY = 1,
	MEMORIES = 2,
	KINESIS = 3,
	SYSTEM = 4,
}

const COLOR_IVORY: Color = Color(0.941, 0.906, 0.835, 1.0)
const COLOR_SECONDARY: Color = Color(0.722, 0.682, 0.612, 1.0)
const COLOR_BRASS: Color = Color(0.839, 0.698, 0.380, 1.0)
const COLOR_GOLD: Color = Color(0.950, 0.820, 0.480, 1.0)
const COLOR_CRIMSON: Color = Color(0.900, 0.300, 0.300, 1.0)
const COLOR_EMERALD: Color = Color(0.450, 0.840, 0.620, 1.0)
const COLOR_VIOLET: Color = Color(0.740, 0.560, 0.860, 1.0)

const PLATE_PATHS: Dictionary = {
	BodyModificationData.BodyLayer.SKIN: "res://assets/art/ui/anatomy/body_skin.png",
	BodyModificationData.BodyLayer.MUSCLES: "res://assets/art/ui/anatomy/body_muscles.png",
	BodyModificationData.BodyLayer.ORGANS: "res://assets/art/ui/anatomy/body_organs.png",
	BodyModificationData.BodyLayer.BONES: "res://assets/art/ui/anatomy/body_bones.png",
	BodyModificationData.BodyLayer.NERVOUS_SNP: "res://assets/art/ui/anatomy/body_nervous_snp.png",
	BodyModificationData.BodyLayer.NERVOUS_SNC: "res://assets/art/ui/anatomy/brain_snc_detail.png",
}
const SKIN_ZOOM_PLATES: Dictionary = {
	&"face": "res://assets/art/ui/anatomy/skin/face_zoom.png",
	&"hands": "res://assets/art/ui/anatomy/skin/hands_zoom.png",
	&"feet": "res://assets/art/ui/anatomy/skin/feet_zoom.png",
}
const BODY_CORRUPTION_TEX: String = "res://assets/art/ui/anatomy/body_corruption_overlay.png"
const BRAIN_CORRUPTION_TEX: String = "res://assets/art/ui/anatomy/brain_corruption_overlay.png"

const CONSUMABLE_INFO: Dictionary = {
	&"bandage": {
		"name": "Surgical Bandage",
		"desc": "Sterile gauze soaked in coagulant resin. Restores +30 Vitality (scaled by Stomach efficacy).",
		"usable_ooc": true,
	},
	&"sedative": {
		"name": "Clinical Sedative",
		"desc": "Vial of pale nerve dampener. Soothes -25 Synaptic Stress without affecting Oblivion.",
		"usable_ooc": true,
	},
}

# Top header
@onready var _btn_tab_anatomy: Button = $MainPanel/RootVBox/TopHeader/TabBar/BtnTabAnatomy
@onready var _btn_tab_inventory: Button = $MainPanel/RootVBox/TopHeader/TabBar/BtnTabInventory
@onready var _btn_tab_memories: Button = $MainPanel/RootVBox/TopHeader/TabBar/BtnTabMemories
@onready var _btn_tab_kinesis: Button = $MainPanel/RootVBox/TopHeader/TabBar/BtnTabKinesis
@onready var _btn_tab_system: Button = $MainPanel/RootVBox/TopHeader/TabBar/BtnTabSystem
@onready var _vitals_header_label: Label = $MainPanel/RootVBox/TopHeader/VitalsHeaderLabel
@onready var _close_hint_label: Label = $MainPanel/RootVBox/TopHeader/CloseHintLabel

# Pages
@onready var _anatomy_page: Control = $MainPanel/RootVBox/ContentBox/AnatomyPage
@onready var _inventory_page: Control = $MainPanel/RootVBox/ContentBox/InventoryPage
@onready var _memories_page: Control = $MainPanel/RootVBox/ContentBox/MemoriesPage
@onready var _kinesis_page: Control = $MainPanel/RootVBox/ContentBox/KinesisPage
@onready var _system_page: Control = $MainPanel/RootVBox/ContentBox/SystemPage

# Anatomy left nav
@onready var _btn_skin: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/BtnLayerSkin
@onready var _btn_muscles: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/BtnLayerMuscles
@onready var _btn_organs: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/BtnLayerOrgans
@onready var _btn_bones: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/BtnLayerBones
@onready var _btn_nervous: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/BtnLayerNervous
@onready var _nervous_sub_row: HBoxContainer = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/NervousSubRow
@onready var _btn_snp: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/NervousSubRow/BtnNervousSnp
@onready var _btn_snc: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/NervousSubRow/BtnNervousSnc
@onready var _sub_list_title: Label = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/SubListTitle
@onready var _sub_list_vbox: VBoxContainer = $MainPanel/RootVBox/ContentBox/AnatomyPage/LeftNavPanel/LeftNavVBox/SubListScroll/SubListVBox

# Anatomy center plate
@onready var _breadcrumb_label: Label = $MainPanel/RootVBox/ContentBox/AnatomyPage/CenterPlatePanel/PlateVBox/PlateTopRow/BreadcrumbLabel
@onready var _back_zoom_btn: Button = $MainPanel/RootVBox/ContentBox/AnatomyPage/CenterPlatePanel/PlateVBox/PlateTopRow/BackZoomButton
@onready var _base_plate_tex: TextureRect = $MainPanel/RootVBox/ContentBox/AnatomyPage/CenterPlatePanel/PlateVBox/PlateCanvas/BasePlateTexture
@onready var _corruption_overlay_tex: TextureRect = $MainPanel/RootVBox/ContentBox/AnatomyPage/CenterPlatePanel/PlateVBox/PlateCanvas/CorruptionOverlayTexture
@onready var _hotspot_container: Control = $MainPanel/RootVBox/ContentBox/AnatomyPage/CenterPlatePanel/PlateVBox/PlateCanvas/HotspotContainer
@onready var _body_horror_label: Label = $MainPanel/RootVBox/ContentBox/AnatomyPage/CenterPlatePanel/PlateVBox/BodyHorrorLabel

# Anatomy right detail (Read-Only)
@onready var _mind_vice_bar: MindViceBar = $MainPanel/RootVBox/ContentBox/AnatomyPage/RightDetailPanel/RightDetailVBox/MindViceBar
@onready var _detail_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/AnatomyPage/RightDetailPanel/RightDetailVBox/DetailScroll/DetailList

# Inventory / Memories / Kinesis lists
@onready var _inv_left_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/InventoryPage/InvLeftPanel/InvLeftScroll/InvLeftList
@onready var _inv_right_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/InventoryPage/InvRightPanel/InvRightScroll/InvRightList
@onready var _mem_left_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/MemoriesPage/MemLeftPanel/MemLeftScroll/MemLeftList
@onready var _mem_right_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/MemoriesPage/MemRightPanel/MemRightScroll/MemRightList
@onready var _kinesis_list: VBoxContainer = $MainPanel/RootVBox/ContentBox/KinesisPage/KinesisScroll/KinesisList

# System page controls
@onready var _lang_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/LangRow/LangButton
@onready var _master_down_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/MasterVolRow/MasterDownBtn
@onready var _master_val_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/MasterVolRow/MasterValueLabel
@onready var _master_up_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/MasterVolRow/MasterUpBtn
@onready var _music_down_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/MusicVolRow/MusicDownBtn
@onready var _music_val_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/MusicVolRow/MusicValueLabel
@onready var _music_up_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/MusicVolRow/MusicUpBtn
@onready var _sfx_down_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/SfxVolRow/SfxDownBtn
@onready var _sfx_val_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/SfxVolRow/SfxValueLabel
@onready var _sfx_up_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/SfxVolRow/SfxUpBtn
@onready var _controls_label: Label = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/ControlsLabel
@onready var _resume_btn: Button = $MainPanel/RootVBox/ContentBox/SystemPage/SystemVBox/ResumeRow/ResumeButton

var _active_tab: int = MenuTab.ANATOMY
var _active_layer: BodyModificationData.BodyLayer = BodyModificationData.BodyLayer.SKIN
var _active_zoom: StringName = &""  # &"", &"face", &"hands", &"feet", &"organ:<id>", &"lobe:<id>"
var _selected_slot_id: StringName = &"epidermis"
var _selected_lobe_type: BrainLobeData.BrainLobeType = BrainLobeData.BrainLobeType.FRONTAL
var _master_volume_pct: int = 100
var _inventory_feedback: String = ""


func _ready() -> void:
	visible = false

	_btn_tab_anatomy.pressed.connect(select_tab.bind(MenuTab.ANATOMY))
	_btn_tab_inventory.pressed.connect(select_tab.bind(MenuTab.INVENTORY))
	_btn_tab_memories.pressed.connect(select_tab.bind(MenuTab.MEMORIES))
	_btn_tab_kinesis.pressed.connect(select_tab.bind(MenuTab.KINESIS))
	_btn_tab_system.pressed.connect(select_tab.bind(MenuTab.SYSTEM))

	_btn_skin.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.SKIN))
	_btn_muscles.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.MUSCLES))
	_btn_organs.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.ORGANS))
	_btn_bones.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.BONES))
	_btn_nervous.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.NERVOUS_SNC))
	_btn_snp.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.NERVOUS_SNP))
	_btn_snc.pressed.connect(select_layer.bind(BodyModificationData.BodyLayer.NERVOUS_SNC))
	_back_zoom_btn.pressed.connect(exit_zoom)

	_lang_btn.pressed.connect(_on_lang_toggle_pressed)
	_master_down_btn.pressed.connect(_on_master_volume_delta.bind(-10))
	_master_up_btn.pressed.connect(_on_master_volume_delta.bind(10))
	_music_down_btn.pressed.connect(_on_music_volume_delta.bind(-10))
	_music_up_btn.pressed.connect(_on_music_volume_delta.bind(10))
	_sfx_down_btn.pressed.connect(_on_sfx_volume_delta.bind(-10))
	_sfx_up_btn.pressed.connect(_on_sfx_volume_delta.bind(10))
	_resume_btn.pressed.connect(close_menu)

	if not LocalizationManager.locale_changed.is_connected(_on_locale_changed):
		LocalizationManager.locale_changed.connect(_on_locale_changed)
	if not MindViceManager.mind_vice_updated.is_connected(_on_mind_vice_updated):
		MindViceManager.mind_vice_updated.connect(_on_mind_vice_updated)
	if not GameState.anatomy_changed.is_connected(_on_anatomy_changed):
		GameState.anatomy_changed.connect(_on_anatomy_changed)

	select_layer(BodyModificationData.BodyLayer.SKIN)
	select_tab(MenuTab.ANATOMY)


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var k: InputEventKey = event as InputEventKey
		if k.pressed and not k.echo:
			if k.keycode == KEY_Q:
				select_tab((_active_tab + 4) % 5)
				get_viewport().set_input_as_handled()
				return
			if k.keycode == KEY_E:
				select_tab((_active_tab + 1) % 5)
				get_viewport().set_input_as_handled()
				return
			if k.keycode == KEY_BACKSPACE and _active_tab == MenuTab.ANATOMY and not _active_zoom.is_empty():
				exit_zoom()
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			if jb.button_index == JOY_BUTTON_LEFT_SHOULDER:
				select_tab((_active_tab + 4) % 5)
				get_viewport().set_input_as_handled()
				return
			if jb.button_index == JOY_BUTTON_RIGHT_SHOULDER:
				select_tab((_active_tab + 1) % 5)
				get_viewport().set_input_as_handled()
				return


func is_menu_open() -> bool:
	return visible


func open_menu() -> void:
	if visible:
		return
	visible = true
	_inventory_feedback = ""
	refresh_all()
	_btn_tab_anatomy.call_deferred("grab_focus")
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
	_active_tab = clampi(tab_index, 0, 4)
	refresh_all()


func get_active_tab() -> int:
	return _active_tab


func get_tab_names() -> Array[String]:
	return ["ANATOMY", "INVENTORY", "MEMORIES", "KINESIS", "SYSTEM"]


func select_layer(layer: BodyModificationData.BodyLayer) -> void:
	_active_layer = layer
	_active_zoom = &""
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
			_selected_lobe_type = BrainLobeData.BrainLobeType.FRONTAL
	refresh_all()


func get_active_layer() -> BodyModificationData.BodyLayer:
	return _active_layer


func enter_zoom(zoom_id: StringName, initial_slot: StringName = &"") -> void:
	_active_zoom = zoom_id
	if zoom_id == &"face":
		_active_layer = BodyModificationData.BodyLayer.SKIN
		_selected_slot_id = initial_slot if not initial_slot.is_empty() else &"left_eye"
	elif zoom_id == &"hands":
		_active_layer = BodyModificationData.BodyLayer.SKIN
		_selected_slot_id = initial_slot if not initial_slot.is_empty() else &"left_hand"
	elif zoom_id == &"feet":
		_active_layer = BodyModificationData.BodyLayer.SKIN
		_selected_slot_id = initial_slot if not initial_slot.is_empty() else &"left_foot"
	elif String(zoom_id).begins_with("organ:"):
		_active_layer = BodyModificationData.BodyLayer.ORGANS
		_selected_slot_id = StringName(String(zoom_id).trim_prefix("organ:"))
	elif String(zoom_id).begins_with("lobe:"):
		_active_layer = BodyModificationData.BodyLayer.NERVOUS_SNC
		var lid: StringName = StringName(String(zoom_id).trim_prefix("lobe:"))
		for lobe: BrainLobeData in GameState.anatomy_system.get_all_lobes_ordered():
			if lobe.lobe_id == lid:
				_selected_lobe_type = lobe.lobe_type
				break
	refresh_all()


func exit_zoom() -> void:
	_active_zoom = &""
	if _active_layer == BodyModificationData.BodyLayer.SKIN:
		_selected_slot_id = &"epidermis"
	refresh_all()


func get_active_zoom() -> StringName:
	return _active_zoom


func select_slot(slot_id: StringName) -> void:
	_selected_slot_id = slot_id
	refresh_all()


func get_selected_slot_id() -> StringName:
	return _selected_slot_id


func select_lobe(lobe_type: BrainLobeData.BrainLobeType, open_zoom: bool = true) -> void:
	_active_layer = BodyModificationData.BodyLayer.NERVOUS_SNC
	_selected_lobe_type = lobe_type
	var lobe: BrainLobeData = GameState.anatomy_system.get_lobe(lobe_type)
	if open_zoom and lobe != null:
		_active_zoom = StringName("lobe:%s" % String(lobe.lobe_id))
	refresh_all()


func get_selected_lobe_type() -> BrainLobeData.BrainLobeType:
	return _selected_lobe_type


func get_visual_corruption_alpha() -> float:
	if _corruption_overlay_tex == null:
		return 0.0
	return _corruption_overlay_tex.modulate.a


## Verification helper: confirms Anatomy tab exposes zero install/upgrade/enhance buttons (Read-Only).
func has_any_upgrade_button_in_anatomy() -> bool:
	return _scan_for_upgrade_buttons(_anatomy_page)


func _scan_for_upgrade_buttons(node: Node) -> bool:
	if node == null:
		return false
	if node is Button:
		var txt: String = (node as Button).text.to_upper()
		if "INSTALL" in txt or "UPGRADE" in txt or "ENHANCE" in txt:
			return true
	for child: Node in node.get_children():
		if _scan_for_upgrade_buttons(child):
			return true
	return false


func refresh_all() -> void:
	if _vitals_header_label == null:
		return

	var sys: BodyAnatomySystem = GameState.anatomy_system
	var self_pct: int = int(round(sys.sense_of_self)) if sys != null else 100
	_vitals_header_label.text = "HP %d/%d   |   OBOLS: %d   |   SELF: %d%%" % [
		GameState.player_hp,
		GameState.player_max_hp,
		GameState.obols,
		self_pct,
	]

	# Highlight active top tab
	var tab_btns: Array[Button] = [
		_btn_tab_anatomy,
		_btn_tab_inventory,
		_btn_tab_memories,
		_btn_tab_kinesis,
		_btn_tab_system,
	]
	for idx: int in range(tab_btns.size()):
		tab_btns[idx].modulate = COLOR_GOLD if idx == _active_tab else COLOR_IVORY

	_anatomy_page.visible = (_active_tab == MenuTab.ANATOMY)
	_inventory_page.visible = (_active_tab == MenuTab.INVENTORY)
	_memories_page.visible = (_active_tab == MenuTab.MEMORIES)
	_kinesis_page.visible = (_active_tab == MenuTab.KINESIS)
	_system_page.visible = (_active_tab == MenuTab.SYSTEM)

	match _active_tab:
		MenuTab.ANATOMY:
			_refresh_anatomy_page()
		MenuTab.INVENTORY:
			_refresh_inventory_page()
		MenuTab.MEMORIES:
			_refresh_memories_page()
		MenuTab.KINESIS:
			_refresh_kinesis_page()
		MenuTab.SYSTEM:
			_refresh_system_page()


# ==============================================================================
# TAB 1 — ANATOMY (100% READ-ONLY INSPECTOR)
# ==============================================================================

func _refresh_anatomy_page() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	if sys == null:
		return

	_btn_skin.modulate = COLOR_GOLD if _active_layer == BodyModificationData.BodyLayer.SKIN else COLOR_IVORY
	_btn_muscles.modulate = COLOR_GOLD if _active_layer == BodyModificationData.BodyLayer.MUSCLES else COLOR_IVORY
	_btn_organs.modulate = COLOR_GOLD if _active_layer == BodyModificationData.BodyLayer.ORGANS else COLOR_IVORY
	_btn_bones.modulate = COLOR_GOLD if _active_layer == BodyModificationData.BodyLayer.BONES else COLOR_IVORY
	var is_nervous: bool = (
		_active_layer == BodyModificationData.BodyLayer.NERVOUS_SNP
		or _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC
	)
	_btn_nervous.modulate = COLOR_GOLD if is_nervous else COLOR_IVORY
	_nervous_sub_row.visible = is_nervous
	_btn_snp.modulate = COLOR_GOLD if _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNP else COLOR_IVORY
	_btn_snc.modulate = COLOR_GOLD if _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC else COLOR_IVORY

	_refresh_mind_vice_bar()
	_refresh_anatomy_sub_list(sys)
	_refresh_anatomy_plate_and_hotspots(sys)
	_refresh_anatomy_detail_panel(sys)


func _refresh_mind_vice_bar() -> void:
	if _mind_vice_bar != null:
		_mind_vice_bar.apply_vice_state(
			MindViceManager.get_left_pressure(),
			MindViceManager.get_current_lucidity(),
			MindViceManager.cap_dimenticanza,
			MindViceManager.get_threshold()
		)


func _refresh_anatomy_sub_list(sys: BodyAnatomySystem) -> void:
	_clear_children(_sub_list_vbox)

	match _active_layer:
		BodyModificationData.BodyLayer.SKIN:
			if _active_zoom == &"face":
				_sub_list_title.text = "FACE SLOTS (10)"
				for slot_id: StringName in sys.get_face_slots():
					var mod: BodyModificationData = sys.get_mod_in_slot(slot_id)
					var label_txt: String = _short_slot_label(slot_id, mod)
					_add_sub_nav_btn(label_txt, _selected_slot_id == slot_id, select_slot.bind(slot_id))
			elif _active_zoom == &"hands":
				_sub_list_title.text = "HANDS (2)"
				for slot_id: StringName in sys.get_hand_slots():
					var mod: BodyModificationData = sys.get_mod_in_slot(slot_id)
					_add_sub_nav_btn(_short_slot_label(slot_id, mod), _selected_slot_id == slot_id, select_slot.bind(slot_id))
			elif _active_zoom == &"feet":
				_sub_list_title.text = "FEET (2)"
				for slot_id: StringName in sys.get_foot_slots():
					var mod: BodyModificationData = sys.get_mod_in_slot(slot_id)
					_add_sub_nav_btn(_short_slot_label(slot_id, mod), _selected_slot_id == slot_id, select_slot.bind(slot_id))
			else:
				_sub_list_title.text = "DERMA & EXTREMITIES"
				_add_sub_nav_btn("Epidermis (Full Body)", _selected_slot_id == &"epidermis", select_slot.bind(&"epidermis"))
				_add_sub_nav_btn("> Zoom: FACE (10 slots)", false, enter_zoom.bind(&"face"))
				_add_sub_nav_btn("> Zoom: HANDS (L / R)", false, enter_zoom.bind(&"hands"))
				_add_sub_nav_btn("> Zoom: FEET (L / R)", false, enter_zoom.bind(&"feet"))

		BodyModificationData.BodyLayer.MUSCLES:
			_sub_list_title.text = "MUSCULATURE"
			_add_sub_nav_btn("Striated Musculature", true, select_slot.bind(&"upper_musculature"))

		BodyModificationData.BodyLayer.ORGANS:
			_sub_list_title.text = "VISCERAL ORGANS (6)"
			for org_id: StringName in sys.get_organ_slots():
				var mod: BodyModificationData = sys.get_mod_in_slot(org_id)
				var is_sel: bool = (_selected_slot_id == org_id and _active_zoom == StringName("organ:%s" % String(org_id)))
				_add_sub_nav_btn(_short_slot_label(org_id, mod), is_sel, enter_zoom.bind(StringName("organ:%s" % String(org_id))))

		BodyModificationData.BodyLayer.BONES:
			_sub_list_title.text = "SKELETAL FRAME"
			_add_sub_nav_btn("Vertebral Column", true, select_slot.bind(&"spine"))

		BodyModificationData.BodyLayer.NERVOUS_SNP:
			_sub_list_title.text = "PERIPHERAL (SNP)"
			_add_sub_nav_btn("Motor & Sensory Plexus", true, select_slot.bind(&"peripheral_reflexes"))

		BodyModificationData.BodyLayer.NERVOUS_SNC:
			_sub_list_title.text = "CEREBRAL LOBES (6)"
			for lobe: BrainLobeData in sys.get_all_lobes_ordered():
				var short_name: String = _short_lobe_label(lobe)
				var is_sel: bool = (_selected_lobe_type == lobe.lobe_type and _active_zoom == StringName("lobe:%s" % String(lobe.lobe_id)))
				_add_sub_nav_btn(short_name, is_sel, select_lobe.bind(lobe.lobe_type, true))


func _add_sub_nav_btn(label_txt: String, is_selected: bool, callback: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = label_txt
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size = Vector2(0, 30)
	btn.add_theme_font_size_override("font_size", 14)
	btn.modulate = COLOR_GOLD if is_selected else COLOR_IVORY
	btn.pressed.connect(callback)
	_sub_list_vbox.add_child(btn)


func _refresh_anatomy_plate_and_hotspots(sys: BodyAnatomySystem) -> void:
	# Resolve plate path & breadcrumb
	var plate_path: String = String(PLATE_PATHS.get(_active_layer, PLATE_PATHS[BodyModificationData.BodyLayer.SKIN]))
	var is_brain_cor: bool = (_active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC)
	_back_zoom_btn.visible = not _active_zoom.is_empty()

	if _active_layer == BodyModificationData.BodyLayer.SKIN:
		if _active_zoom == &"face":
			plate_path = String(SKIN_ZOOM_PLATES[&"face"])
			_back_zoom_btn.text = "< BACK TO BODY"
			_breadcrumb_label.text = "SKIN > FACE > %s" % String(_selected_slot_id).to_upper().replace("_", " ")
		elif _active_zoom == &"hands":
			plate_path = String(SKIN_ZOOM_PLATES[&"hands"])
			_back_zoom_btn.text = "< BACK TO BODY"
			_breadcrumb_label.text = "SKIN > HANDS > %s" % String(_selected_slot_id).to_upper().replace("_", " ")
		elif _active_zoom == &"feet":
			plate_path = String(SKIN_ZOOM_PLATES[&"feet"])
			_back_zoom_btn.text = "< BACK TO BODY"
			_breadcrumb_label.text = "SKIN > FEET > %s" % String(_selected_slot_id).to_upper().replace("_", " ")
		else:
			_breadcrumb_label.text = "SKIN (DERMA) — FULL BODY"
	elif _active_layer == BodyModificationData.BodyLayer.MUSCLES:
		_breadcrumb_label.text = "MUSCLES — STRIATED SYSTEM"
	elif _active_layer == BodyModificationData.BodyLayer.BONES:
		_breadcrumb_label.text = "BONES — SKELETAL AXIS"
	elif _active_layer == BodyModificationData.BodyLayer.ORGANS:
		if String(_active_zoom).begins_with("organ:"):
			var mod: BodyModificationData = sys.get_mod_in_slot(_selected_slot_id)
			if mod != null and not mod.plate_path.is_empty():
				plate_path = mod.plate_path
			_back_zoom_btn.text = "< BACK TO ORGANS"
			_breadcrumb_label.text = "ORGANS > %s" % String(_selected_slot_id).to_upper()
		else:
			_breadcrumb_label.text = "ORGANS — VISCERAL ATLAS (6)"
	elif _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNP:
		_breadcrumb_label.text = "NERVOUS SYSTEM — SNP PERIPHERAL"
	elif _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC:
		if String(_active_zoom).begins_with("lobe:"):
			var lobe: BrainLobeData = sys.get_lobe(_selected_lobe_type)
			if lobe != null and not lobe.plate_path.is_empty():
				plate_path = lobe.plate_path
			_back_zoom_btn.text = "< BACK TO BRAIN"
			_breadcrumb_label.text = "SNC BRAIN > %s" % (String(lobe.lobe_id).to_upper().replace("_", " ") if lobe != null else "LOBE")
		else:
			_breadcrumb_label.text = "NERVOUS SYSTEM — SNC CEREBRAL ATLAS (6)"

	if ResourceLoader.exists(plate_path):
		_base_plate_tex.texture = ResourceLoader.load(plate_path) as Texture2D

	# Body Horror corruption overlay (shown cleanly on full body & full brain plates)
	var horror: float = sys.get_body_horror_intensity()
	var show_overlay: bool = _active_zoom.is_empty() or String(_active_zoom).begins_with("lobe:")
	var overlay_path: String = BRAIN_CORRUPTION_TEX if is_brain_cor else BODY_CORRUPTION_TEX
	if show_overlay and ResourceLoader.exists(overlay_path):
		_corruption_overlay_tex.texture = ResourceLoader.load(overlay_path) as Texture2D
		_corruption_overlay_tex.modulate = Color(1.0, 1.0, 1.0, clampf(horror * 0.92, 0.0, 0.92))
	else:
		_corruption_overlay_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)

	var tissue_cor: int = int(round(sys.get_tissue_corruption_pct(_selected_slot_id)))
	var dissoc: int = int(round(MindViceManager.dissociazione_somatica))
	_body_horror_label.text = "TISSUE CORRUPTION: %d%%   |   DISSOCIATION: %d%%" % [tissue_cor, dissoc]
	_body_horror_label.add_theme_color_override("font_color", COLOR_CRIMSON if tissue_cor >= 45 else COLOR_SECONDARY)

	# Build subtle, non-obstructive reticle hotspot pins over the plate
	_rebuild_hotspots()


func _rebuild_hotspots() -> void:
	_clear_children(_hotspot_container)

	if _active_layer == BodyModificationData.BodyLayer.SKIN:
		if _active_zoom.is_empty():
			_add_pin("FACE", Vector2(0.50, 0.14), enter_zoom.bind(&"face"))
			_add_pin("HANDS", Vector2(0.24, 0.54), enter_zoom.bind(&"hands"))
			_add_pin("FEET", Vector2(0.50, 0.90), enter_zoom.bind(&"feet"))
		elif _active_zoom == &"face":
			_add_pin("L.EYE", Vector2(0.37, 0.37), select_slot.bind(&"left_eye"), _selected_slot_id == &"left_eye")
			_add_pin("R.EYE", Vector2(0.63, 0.37), select_slot.bind(&"right_eye"), _selected_slot_id == &"right_eye")
			_add_pin("L.EAR", Vector2(0.18, 0.46), select_slot.bind(&"left_ear"), _selected_slot_id == &"left_ear")
			_add_pin("R.EAR", Vector2(0.82, 0.46), select_slot.bind(&"right_ear"), _selected_slot_id == &"right_ear")
			_add_pin("NOSE", Vector2(0.50, 0.50), select_slot.bind(&"nose"), _selected_slot_id == &"nose")
			_add_pin("TONGUE", Vector2(0.50, 0.74), select_slot.bind(&"tongue"), _selected_slot_id == &"tongue")
			_add_pin("L.CAN", Vector2(0.36, 0.64), select_slot.bind(&"tooth_left_canine"), _selected_slot_id == &"tooth_left_canine")
			_add_pin("R.CAN", Vector2(0.64, 0.64), select_slot.bind(&"tooth_right_canine"), _selected_slot_id == &"tooth_right_canine")
			_add_pin("UP.ARC", Vector2(0.50, 0.62), select_slot.bind(&"teeth_upper_arch"), _selected_slot_id == &"teeth_upper_arch")
			_add_pin("LO.ARC", Vector2(0.50, 0.83), select_slot.bind(&"teeth_lower_arch"), _selected_slot_id == &"teeth_lower_arch")
		elif _active_zoom == &"hands":
			_add_pin("LEFT HAND", Vector2(0.29, 0.54), select_slot.bind(&"left_hand"), _selected_slot_id == &"left_hand")
			_add_pin("RIGHT HAND", Vector2(0.71, 0.54), select_slot.bind(&"right_hand"), _selected_slot_id == &"right_hand")
		elif _active_zoom == &"feet":
			_add_pin("LEFT FOOT", Vector2(0.30, 0.55), select_slot.bind(&"left_foot"), _selected_slot_id == &"left_foot")
			_add_pin("RIGHT FOOT", Vector2(0.70, 0.55), select_slot.bind(&"right_foot"), _selected_slot_id == &"right_foot")

	elif _active_layer == BodyModificationData.BodyLayer.ORGANS and _active_zoom.is_empty():
		_add_pin("THYROID", Vector2(0.50, 0.24), enter_zoom.bind(&"organ:thyroid"))
		_add_pin("LUNGS", Vector2(0.41, 0.34), enter_zoom.bind(&"organ:lungs"))
		_add_pin("HEART", Vector2(0.56, 0.36), enter_zoom.bind(&"organ:heart"))
		_add_pin("LIVER", Vector2(0.43, 0.45), enter_zoom.bind(&"organ:liver"))
		_add_pin("STOMACH", Vector2(0.57, 0.46), enter_zoom.bind(&"organ:stomach"))
		_add_pin("INTESTINE", Vector2(0.50, 0.56), enter_zoom.bind(&"organ:intestine"))

	elif _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC and _active_zoom.is_empty():
		_add_pin("FRONTAL", Vector2(0.32, 0.36), select_lobe.bind(BrainLobeData.BrainLobeType.FRONTAL, true))
		_add_pin("PARIETAL", Vector2(0.58, 0.28), select_lobe.bind(BrainLobeData.BrainLobeType.PARIETAL, true))
		_add_pin("OCCIPITAL", Vector2(0.77, 0.46), select_lobe.bind(BrainLobeData.BrainLobeType.OCCIPITAL, true))
		_add_pin("TEMPORAL", Vector2(0.45, 0.62), select_lobe.bind(BrainLobeData.BrainLobeType.TEMPORAL, true))
		_add_pin("LIMBIC", Vector2(0.53, 0.49), select_lobe.bind(BrainLobeData.BrainLobeType.LIMBIC, true))
		_add_pin("STEM", Vector2(0.66, 0.74), select_lobe.bind(BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM, true))


func _add_pin(short_label: String, norm_pos: Vector2, callback: Callable, is_selected: bool = false) -> void:
	var btn: Button = Button.new()
	btn.text = short_label
	btn.add_theme_font_size_override("font_size", 11)
	btn.anchor_left = clampf(norm_pos.x - 0.09, 0.02, 0.80)
	btn.anchor_right = clampf(norm_pos.x + 0.09, 0.20, 0.98)
	btn.anchor_top = clampf(norm_pos.y - 0.032, 0.02, 0.92)
	btn.anchor_bottom = clampf(norm_pos.y + 0.032, 0.08, 0.98)

	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.18, 0.14, 0.08, 0.86) if is_selected else Color(0.055, 0.051, 0.082, 0.72)
	sb.border_width_left = 1
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.border_color = COLOR_GOLD if is_selected else Color(0.72, 0.58, 0.32, 0.82)
	sb.corner_radius_top_left = 3
	sb.corner_radius_top_right = 3
	sb.corner_radius_bottom_left = 3
	sb.corner_radius_bottom_right = 3
	sb.content_margin_left = 4.0
	sb.content_margin_right = 4.0
	sb.content_margin_top = 1.0
	sb.content_margin_bottom = 1.0
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_color_override("font_color", COLOR_GOLD if is_selected else COLOR_IVORY)
	btn.pressed.connect(callback)
	_hotspot_container.add_child(btn)


func _refresh_anatomy_detail_panel(sys: BodyAnatomySystem) -> void:
	_clear_children(_detail_list)

	if _active_layer == BodyModificationData.BodyLayer.NERVOUS_SNC:
		_render_lobe_diagnostic(sys, sys.get_lobe(_selected_lobe_type))
	else:
		var mod: BodyModificationData = sys.get_mod_in_slot(_selected_slot_id)
		_render_body_part_diagnostic(sys, mod)

	_add_spacer(_detail_list, 6)
	var note: Label = _make_label(
		"Diagnostic Read-Only. Surgical grafts and neural enhancements require a physical Surgical Table or Clinic.",
		13,
		COLOR_SECONDARY
	)
	_detail_list.add_child(note)


func _render_body_part_diagnostic(sys: BodyAnatomySystem, mod: BodyModificationData) -> void:
	if mod == null:
		_detail_list.add_child(_make_label("No anatomical data in slot.", 15, COLOR_SECONDARY))
		return

	_detail_list.add_child(_make_label(mod.name_key, 20, COLOR_GOLD))

	var tissue_cor: float = sys.get_tissue_corruption_pct(mod.slot_id)
	var kind_tag: String = "[CYBERNETIC]" if mod.is_cybernetic else "[BIOLOGICAL]"
	if tissue_cor >= 50.0:
		kind_tag += "   [CORRUPTED]"
	var badge_col: Color = COLOR_CRIMSON if tissue_cor >= 50.0 else (COLOR_BRASS if mod.is_cybernetic else COLOR_EMERALD)
	_detail_list.add_child(_make_label("%s   |   Tier %d/3   |   Tissue Corruption: %d%%" % [kind_tag, mod.tier, int(round(tissue_cor))], 14, badge_col))

	_detail_list.add_child(_make_label(mod.description_key, 15, COLOR_IVORY))
	_detail_list.add_child(HSeparator.new())
	_detail_list.add_child(_make_label("DIAGNOSTIC METRICS", 14, COLOR_BRASS))

	var rows: Array[Array] = [
		["Anatomical Slot", String(mod.slot_id).to_upper().replace("_", " ")],
		["Max Vitality Bonus", "+%d HP" % mod.max_hp_bonus],
		["Targeting Accuracy", "+%d%%" % int(round(mod.accuracy_bonus * 100.0))],
		["Dismember / Sever Force", "+%d%%" % int(round(mod.sever_bonus * 100.0))],
		["Damage Reduction", "+%d DR" % mod.damage_reduction],
		["Somatic Dissociation", "+%.1f%%" % mod.dissociation_cost],
	]
	if mod.slot_id == &"heart" or mod.bleed_resist > 0.0:
		rows.append(["Bleed Resistance", "+%d%%" % int(round(mod.bleed_resist * 100.0))])
	if mod.slot_id in [&"lungs", &"liver", &"intestine", &"nose"] or mod.toxin_resist > 0.0:
		rows.append(["Toxin / Spore Filter", "+%d%%" % int(round(mod.toxin_resist * 100.0))])
	if mod.slot_id in [&"lungs", &"thyroid"] or mod.stress_recovery_bonus > 0.0:
		rows.append(["Stress Recovery", "+%d%%" % int(round(mod.stress_recovery_bonus * 100.0))])
	if mod.slot_id in [&"stomach", &"intestine"] or mod.consumable_efficacy_bonus > 0.0:
		rows.append(["Consumable Efficacy", "+%d%%" % int(round(mod.consumable_efficacy_bonus * 100.0))])

	_detail_list.add_child(_make_stat_grid(rows))

	# 6-Segment Modular Breakdown for SKIN / MUSCLES / BONES / SNP (Read-Only — Week 09 Milestone 3)
	if mod.layer in BodyAnatomySystem.MODULAR_LAYERS and mod.sub_region == &"":
		_detail_list.add_child(HSeparator.new())
		_detail_list.add_child(_make_label("MODULAR 6-SEGMENT STATUS (0.25 REGIONAL / 1.5 FULL)", 13, COLOR_BRASS))
		var seg_rows: Array[Array] = []
		for seg: GameEnums.AnatomicalSlot in BodyAnatomySystem.MODULAR_SEGMENTS:
			var smod: BodyModificationData = sys.get_regional_mod(mod.layer, seg)
			var seg_label: String = String(GameEnums.get_slot_key(seg)).to_upper().replace("_", " ")
			var smod_name: String = smod.name_key if smod != null else "Unmodified"
			var stype: String = "[HUMAN]" if (smod == null or smod.is_baseline_human) else "[%s]" % GameEnums.GraftType.keys()[smod.graft_type]
			seg_rows.append([seg_label, "%s %s" % [stype, smod_name]])
		_detail_list.add_child(_make_stat_grid(seg_rows))

	# Organ Telemetry & Hepatic/Organ Toxicity (masked to "???" if op_self_organs is burned)
	if mod.layer == BodyModificationData.BodyLayer.ORGANS and GameState.inventory_system != null:
		_detail_list.add_child(HSeparator.new())
		var organs_forgotten: bool = MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"self_organs")
		var hep_str: String = "???%" if organs_forgotten else "%d%%" % int(round(GameState.inventory_system.hepatic_toxicity))
		var stom_str: String = "???%" if organs_forgotten else "%d%%" % int(round(GameState.inventory_system.stomach_load))
		var lung_str: String = "???%" if organs_forgotten else "%d%%" % int(round(GameState.inventory_system.lung_contamination))
		_detail_list.add_child(_make_label("VISCERAL TOXICITY TELEMETRY", 13, COLOR_BRASS))
		_detail_list.add_child(_make_stat_grid([
			["Hepatic Toxicity (Liver)", hep_str],
			["Gastric Load (Stomach)", stom_str],
			["Spore Contamination (Lungs)", lung_str],
		]))

	# U-Curve Graft Saturation / Compensation / Apotheosis Panel (Read-Only)
	_render_u_curve_panel(sys)


func _render_u_curve_panel(sys: BodyAnatomySystem) -> void:
	if sys == null:
		return
	var u: Dictionary = sys.evaluate_graft_u_curve(GameState.extraction_band)
	_detail_list.add_child(HSeparator.new())
	_detail_list.add_child(_make_label("GRAFT U-CURVE (SATURATION / COMPENSATION / APOTHEOSIS)", 13, COLOR_GOLD))
	var zone_str: String = String(u["zone"])
	if bool(u["apotheosis_active"]):
		zone_str = "APOTHEOSIS — %s" % String(u["apotheosis_title"])
	var pts_map: Dictionary = u["points_by_type"] as Dictionary
	var pts_parts: PackedStringArray = PackedStringArray()
	for gt: int in GameEnums.GraftType.values():
		var val: float = float(pts_map.get(gt, 0.0))
		if val > 0.0:
			pts_parts.append("%s:%.2f" % [GameEnums.GraftType.keys()[gt], val])
	var pts_summary: String = ", ".join(pts_parts) if not pts_parts.is_empty() else "0 Grafts (Pure Human Run)"
	_detail_list.add_child(_make_stat_grid([
		["Active Zone", zone_str],
		["Net Excess / Grafts", "%.2f excess  (%d grafts)" % [float(u["excess"]), int(u["total_graft_units"])]],
		["Points by Typology", pts_summary],
		["Class Synergy Bonus", "+%d%%" % int(round(float(u["class_synergy_bonus"]) * 100.0))],
	]))


func _render_lobe_diagnostic(sys: BodyAnatomySystem, lobe: BrainLobeData) -> void:
	if lobe == null:
		return

	_detail_list.add_child(_make_label(lobe.name_key, 19, COLOR_GOLD))
	var integrity_col: Color = COLOR_CRIMSON if lobe.integrity < 55.0 else COLOR_EMERALD
	_detail_list.add_child(_make_label(
		"Integrity: %d%%   |   Corruption Affinity: %d%%   |   Rank: %d/3" % [
			int(round(lobe.integrity)),
			int(round(lobe.corruption_affinity)),
			lobe.upgrade_level,
		],
		14,
		integrity_col
	))
	_detail_list.add_child(_make_label(lobe.description_key, 15, COLOR_IVORY))
	_detail_list.add_child(HSeparator.new())
	_detail_list.add_child(_make_label("CEREBRAL REGION TELEMETRY", 14, COLOR_BRASS))

	var rows: Array[Array] = []
	match lobe.lobe_type:
		BrainLobeData.BrainLobeType.FRONTAL:
			rows = [
				["Sense of Self", "%d%%" % int(round(sys.sense_of_self))],
				["Broca Speech Production", "%d%%" % int(round(lobe.broca_integrity))],
				["Permanent Self Erosion", "-%d%%" % int(round(sys.permanent_self_erosion))],
				["Active Kineses / Cap", "%d / %d (ADR-006)" % [GameState.unlocked_kinesis.size(), GameState.MAX_UNLOCKED_KINESIS]],
				["Executive Accuracy", "+%d%%" % int(round(lobe.sense_bonus * 100.0))],
			]
		BrainLobeData.BrainLobeType.TEMPORAL:
			var intact_cnt: int = 0
			for m: CoreMemoryData in GameState.core_memories:
				if m != null and not m.is_burned:
					intact_cnt += 1
			var total_exo: int = 0
			for tv: int in GameEnums.ResonanceTag.values():
				total_exo += GameState.get_exo_memory(tv as GameEnums.ResonanceTag)
			rows = [
				["Intact Core Memories", "%d / %d" % [intact_cnt, maxi(6, GameState.core_memories.size())]],
				["Held Exo-Memories", "%d units" % total_exo],
				["Assimilated (False Self)", "%.1f units" % sys.assimilated_exo_memories],
				["Exo / Personal Ratio", "%.2fx (Threshold 1.25x)" % sys.get_exo_to_personal_ratio()],
				["Wernicke Comprehension", "%d%%" % int(round(lobe.wernicke_integrity))],
			]
		BrainLobeData.BrainLobeType.PARIETAL:
			rows = [
				["Anatomical Aiming", "+%d%%" % int(round(lobe.sense_bonus * 100.0))],
				["Limb Sever Force", "+%d%%" % int(round(lobe.sever_bonus * 100.0))],
				["Dissociation Tolerance", "%d%%" % int(round(lobe.dissociation_tolerance * 100.0))],
				["Current Dissociation", "%d%%" % int(round(MindViceManager.dissociazione_somatica))],
			]
		BrainLobeData.BrainLobeType.OCCIPITAL:
			var lying_txt: String = "ACTIVE (UI Unreliable)" if MindViceManager.is_ui_lying() else "Stable"
			rows = [
				["Visual Targeting", "+%d%%" % int(round(lobe.sense_bonus * 100.0))],
				["Hallucination Index", "%d%%" % int(round(lobe.hallucination_index * 100.0))],
				["Perception Reliability", lying_txt],
				["Resonance Detection", "Active"],
			]
		BrainLobeData.BrainLobeType.LIMBIC:
			rows = [
				["Extraction Band", _format_band_name(GameState.extraction_band)],
				["Extraction Graft Tier", "Tier %d / 3" % sys.extraction_graft_tier],
				["Band Requirement", _format_band_req(GameState.extraction_band)],
				["Extraction Odds Bonus", "+%d%%" % int(round(sys.get_total_extraction_bonus() * 100.0))],
				["Language Trade-Off Penalty", "-%d%%" % int(round(lobe.language_penalty * 100.0))],
			]
		BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM:
			rows = [
				["Reflex Evasion Bonus", "+%d%%" % int(round(lobe.evasion_bonus * 100.0))],
				["Collapse Resistance", "%d%%" % int(round(lobe.collapse_resistance * 100.0))],
				["Autonomic Pulse State", MindViceManager.get_threshold_label(MindViceManager.get_threshold())],
			]

	_detail_list.add_child(_make_stat_grid(rows))

	var cortex_mod: BodyModificationData = sys.get_cortical_mod(lobe.lobe_type)
	var cortex_name: String = cortex_mod.name_key if cortex_mod != null else "Unmodified Cortex"
	var rank3_locked: bool = sys.is_lobe_rank3_blocked(lobe.lobe_type)
	_detail_list.add_child(HSeparator.new())
	_detail_list.add_child(_make_stat_grid([
		["Cortical SNC Graft", cortex_name],
		["Rank 3 Mastery Gate", "LOCKED (Atrophy >= 50% Cor)" if rank3_locked else "Open"],
	]))
	_render_u_curve_panel(sys)


# ==============================================================================
# TAB 2 — INVENTORY
# ==============================================================================

func _refresh_inventory_page() -> void:
	_clear_children(_inv_left_list)
	_clear_children(_inv_right_list)

	var obols_txt: String = MemoryChainManager.mask_domain_value(&"currency_oboli", "%d Obols" % GameState.obols) if MemoryChainManager != null else "%d Obols" % GameState.obols
	var w_name: String = "Unarmed"
	if GameState.inventory_system != null and GameState.inventory_system.equipped_weapon != null:
		w_name = GameState.inventory_system.get_display_name(GameState.inventory_system.equipped_weapon)
	var a_name: String = "None"
	if GameState.inventory_system != null and GameState.inventory_system.equipped_armor != null:
		a_name = GameState.inventory_system.get_display_name(GameState.inventory_system.equipped_armor)
	var graft_cnt: int = GameState.anatomy_system.get_installed_graft_count() if GameState.anatomy_system != null else 0

	_inv_left_list.add_child(_make_label("CURRENCY & EQUIPMENT", 18, COLOR_GOLD))
	_inv_left_list.add_child(_make_stat_grid([
		["Obols (Black Market Currency)", obols_txt],
		["Equipped Weapon", w_name],
		["Equipped Armor", a_name],
		["Installed Grafts", "%d (%s)" % [graft_cnt, "Pure Human Run" if graft_cnt == 0 else "Modified"]],
	]))

	_inv_left_list.add_child(HSeparator.new())
	_inv_left_list.add_child(_make_label("CONSUMABLES", 18, COLOR_GOLD))

	if not _inventory_feedback.is_empty():
		_inv_left_list.add_child(_make_label(_inventory_feedback, 14, COLOR_EMERALD))

	var any_cons: bool = false
	for item_key: Variant in GameState.consumables.keys():
		var item_id: StringName = item_key as StringName
		var count: int = GameState.get_consumable_count(item_id)
		if count <= 0:
			continue
		any_cons = true
		var meta: Dictionary = CONSUMABLE_INFO.get(item_id, {
			"name": String(item_id).capitalize(),
			"desc": "Field supply item.",
			"usable_ooc": false,
		}) as Dictionary
		var row_panel: PanelContainer = PanelContainer.new()
		var hb: HBoxContainer = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 12)
		row_panel.add_child(hb)

		var vb: VBoxContainer = VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(_make_label("%s  x%d" % [String(meta["name"]), count], 16, COLOR_IVORY))
		vb.add_child(_make_label(String(meta["desc"]), 14, COLOR_SECONDARY))
		hb.add_child(vb)

		if bool(meta.get("usable_ooc", false)):
			var use_btn: Button = Button.new()
			use_btn.text = "USE"
			use_btn.custom_minimum_size = Vector2(84, 36)
			use_btn.pressed.connect(_on_use_consumable.bind(item_id))
			hb.add_child(use_btn)
		_inv_left_list.add_child(row_panel)

	if not any_cons:
		_inv_left_list.add_child(_make_label("No consumables carried.", 15, COLOR_SECONDARY))

	# Right column: Key Items
	_inv_right_list.add_child(_make_label("KEY ITEMS & RELICS", 18, COLOR_GOLD))
	var key_items: Array[Dictionary] = GameState.get_key_items_list()
	if key_items.is_empty():
		_inv_right_list.add_child(_make_label(
			"No key items recovered yet. Inspect corpses, reliquaries, and clinical cabinets in the sectors.",
			15,
			COLOR_SECONDARY
		))
	else:
		for ki: Dictionary in key_items:
			var card: PanelContainer = PanelContainer.new()
			var vb: VBoxContainer = VBoxContainer.new()
			vb.add_child(_make_label(String(ki["name"]), 16, COLOR_GOLD))
			vb.add_child(_make_label(String(ki["desc"]), 14, COLOR_IVORY))
			card.add_child(vb)
			_inv_right_list.add_child(card)


func _on_use_consumable(item_id: StringName) -> void:
	_inventory_feedback = GameState.use_consumable_out_of_combat(item_id)
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


# ==============================================================================
# TAB 3 — MEMORIES (INTERNAL CORE, BUFFER/EXO, ASSIMILATION & FIELD NOTES)
# ==============================================================================

func _refresh_memories_page() -> void:
	_clear_children(_mem_left_list)
	_clear_children(_mem_right_list)

	# Left: 6 Core Memories + 30+ Operational Memories (Initial / Discovered / Burned ???)
	_mem_left_list.add_child(_make_label(
		"INTERNAL CORE MEMORIES (OBLIVION: %d%%)" % int(round(MindViceManager.cap_dimenticanza)),
		18,
		COLOR_GOLD
	))
	if GameState.core_memories.is_empty():
		_mem_left_list.add_child(_make_label("No Core Memories forged yet.", 15, COLOR_SECONDARY))
	else:
		for mem: CoreMemoryData in GameState.core_memories:
			if mem == null:
				continue
			var card: PanelContainer = PanelContainer.new()
			var vb: VBoxContainer = VBoxContainer.new()
			var tag_name: String = GameEnums.ResonanceTag.keys()[mem.resonance_tag]
			if mem.is_burned:
				vb.add_child(_make_label("[%s]  ???  —  OBLITERATED" % tag_name, 15, COLOR_CRIMSON))
				vb.add_child(_make_label("Irreversibly burned into Oblivion (ADR-001).", 13, COLOR_SECONDARY))
			else:
				vb.add_child(_make_label("[%s]  %s" % [tag_name, LocalizationManager.translate_key(mem.title_key)], 15, COLOR_IVORY))
				if not mem.description_key.is_empty():
					vb.add_child(_make_label(LocalizationManager.translate_key(mem.description_key), 13, COLOR_SECONDARY))
			card.add_child(vb)
			_mem_left_list.add_child(card)

	if MemoryChainManager != null:
		_mem_left_list.add_child(HSeparator.new())
		_mem_left_list.add_child(_make_label(
			"OPERATIONAL MEMORIES (%d INTACT / %d BURNED ???)" % [
				MemoryChainManager.get_intact_operational_count(),
				MemoryChainManager.get_burned_operational_count(),
			],
			16,
			COLOR_GOLD
		))
		for op: OperationalMemoryData in MemoryChainManager.operational_memories:
			if op == null:
				continue
			var badge: String = "[STRONG EXP]" if op.is_strong_experience else ("[INITIAL]" if op.is_initial_baggage else "[DISCOVERED]")
			if op.is_burned:
				_mem_left_list.add_child(_make_label("• ???  %s — ERASED" % badge, 13, COLOR_CRIMSON))
			else:
				_mem_left_list.add_child(_make_label("• %s  %s" % [op.title_key, badge], 13, COLOR_IVORY))

	# Right: Exo-Memories + 2->1 Parasite Conversion, Assimilation & Field Notes
	var sys: BodyAnatomySystem = GameState.anatomy_system
	var school_tag: GameEnums.ResonanceTag = GameEnums.get_tag_for_school(GameState.selected_macro_school)
	var is_inextractor: bool = (GameState.extraction_band == GameEnums.ExtractionBand.NONE)
	_mem_right_list.add_child(_make_label(
		"EXO-MEMORIES & PARASITES (PARASITES: %d)" % (MemoryChainManager.parasite_memories if MemoryChainManager != null else 0),
		18,
		COLOR_GOLD
	))
	for tv: int in GameEnums.ResonanceTag.values():
		var t: GameEnums.ResonanceTag = tv as GameEnums.ResonanceTag
		var tname: String = "[%s]" % GameEnums.ResonanceTag.keys()[t]
		var exo_cnt: int = GameState.get_exo_memory(t)
		var row_hb: HBoxContainer = HBoxContainer.new()
		row_hb.add_theme_constant_override("separation", 8)
		var lbl: Label = _make_label("%s  Exo: %d  (Buf: %d)" % [tname, exo_cnt, GameState.get_experience(t)], 14, COLOR_GOLD if t == school_tag else COLOR_IVORY)
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_hb.add_child(lbl)
		if t != school_tag and not is_inextractor and MemoryChainManager != null:
			var conv_btn: Button = Button.new()
			conv_btn.text = "2 -> 1 Parasite"
			conv_btn.disabled = (exo_cnt < MemoryChainManager.PARASITE_EXO_RATIO)
			conv_btn.pressed.connect(func() -> void:
				MemoryChainManager.convert_wrong_exo_to_parasite(t, school_tag)
				refresh_all()
			)
			row_hb.add_child(conv_btn)
		_mem_right_list.add_child(row_hb)

	_mem_right_list.add_child(HSeparator.new())
	_mem_right_list.add_child(_make_label("EXO-ASSIMILATION (FALSE SELF — ADR-034)", 16, COLOR_VIOLET))
	if sys != null:
		var ratio: float = sys.get_exo_to_personal_ratio()
		_mem_right_list.add_child(_make_stat_grid([
			["Sense of Self", "%d%%" % int(round(sys.sense_of_self))],
			["Exo / Personal Ratio", "%.2fx (Assimilation >= 1.25x)" % ratio],
			["Assimilated Exo-Memories", "%.1f units" % sys.assimilated_exo_memories],
		]))
		if sys.assimilated_exo_memories > 0.0 or ratio >= BodyAnatomySystem.EXO_ASSIMILATION_RATIO_THRESHOLD:
			_mem_right_list.add_child(_make_label(
				"WARNING: Foreign Exo-Memories are bleeding into self-identity. Casting with them erodes Sense of Self permanently.",
				14,
				COLOR_CRIMSON
			))

	_mem_right_list.add_child(HSeparator.new())
	_mem_right_list.add_child(_make_label("FIELD NOTES & LORE CLUES", 16, COLOR_GOLD))
	if GameState.discovered_notes.is_empty():
		_mem_right_list.add_child(_make_label("Inspect objects and graffiti in the world to record notes here.", 14, COLOR_SECONDARY))
	else:
		for note_dict: Dictionary in GameState.discovered_notes:
			var card: PanelContainer = PanelContainer.new()
			var vb: VBoxContainer = VBoxContainer.new()
			vb.add_child(_make_label(String(note_dict.get("title", "Note")), 15, COLOR_BRASS))
			vb.add_child(_make_label(String(note_dict.get("body", "")), 14, COLOR_IVORY))
			card.add_child(vb)
			_mem_right_list.add_child(card)


# ==============================================================================
# TAB 4 — KINESIS (READ-ONLY GRIMOIRE)
# ==============================================================================

func _refresh_kinesis_page() -> void:
	_clear_children(_kinesis_list)
	var sys: BodyAnatomySystem = GameState.anatomy_system

	_kinesis_list.add_child(_make_label("NEURAL EXTRACTION BAND (SINGLE-BAND TUNING)", 18, COLOR_GOLD))
	var tier_val: int = sys.extraction_graft_tier if sys != null else 1
	_kinesis_list.add_child(_make_stat_grid([
		["Active Band", _format_band_name(GameState.extraction_band)],
		["Requirements", _format_band_req(GameState.extraction_band)],
		["Extraction Graft Tier", "Tier %d / 3 (Read-Only)" % tier_val],
		["Unlocked Kineses", "%d / %d Mortal SNC Cap" % [GameState.unlocked_kinesis.size(), GameState.MAX_UNLOCKED_KINESIS]],
	]))

	_kinesis_list.add_child(HSeparator.new())
	_kinesis_list.add_child(_make_label("UNLOCKED KINESIS GRIMOIRE", 18, COLOR_GOLD))

	if GameState.unlocked_kinesis.is_empty():
		_kinesis_list.add_child(_make_label("No Kinesis awakened yet.", 15, COLOR_SECONDARY))
		return

	for kin: KinesisData in GameState.unlocked_kinesis:
		if kin == null:
			continue
		var tag_name: String = GameEnums.ResonanceTag.keys()[kin.resonance_tag]
		_kinesis_list.add_child(_make_label(
			"%s   —   Resonance: [%s]" % [LocalizationManager.translate_key(kin.name_key), tag_name],
			17,
			COLOR_BRASS
		))
		for sp: KinesisSpellData in GameState.get_active_combat_spells_for_kinesis(kin):
			if sp == null:
				continue
			var rank: int = sys.get_spell_rank(sp.spell_id) if sys != null else 1
			var card: PanelContainer = PanelContainer.new()
			var vb: VBoxContainer = VBoxContainer.new()
			vb.add_theme_constant_override("separation", 4)
			var acc_str: String = "Sure-Hit" if sp.is_sure_hit else "%d%% Base Acc" % int(round(sp.base_accuracy * 100.0))
			vb.add_child(_make_label(
				"%s  [Rank %d/3]   |   %d AP   |   Buffer: %d   |   Corr: +%d   |   %s" % [
					LocalizationManager.translate_key(sp.name_key),
					rank,
					sp.ap_cost,
					sp.buffer_cost,
					int(round(sp.corruption_cost)),
					acc_str,
				],
				15,
				COLOR_IVORY
			))
			var effect_parts: Array[String] = []
			if sp.base_damage > 0:
				effect_parts.append("Power: %d" % sp.base_damage)
			if sp.sever_multiplier > 1.0:
				effect_parts.append("Sever: x%.2f" % sp.sever_multiplier)
			if sp.heals_self > 0:
				effect_parts.append("Heal: +%d HP" % sp.heals_self)
			if sp.self_armor_bonus > 0:
				effect_parts.append("Armor: +%d" % sp.self_armor_bonus)
			if sp.applies_bleed:
				effect_parts.append("Inflicts Bleed")
			var desc_txt: String = LocalizationManager.translate_key(sp.description_key)
			if not effect_parts.is_empty():
				desc_txt = "%s  (%s)" % [desc_txt, ", ".join(effect_parts)]
			vb.add_child(_make_label(desc_txt, 14, COLOR_SECONDARY))
			card.add_child(vb)
			_kinesis_list.add_child(card)


# ==============================================================================
# TAB 5 — SYSTEM
# ==============================================================================

func _refresh_system_page() -> void:
	var loc: String = LocalizationManager.get_current_locale()
	_lang_btn.text = "English [EN]" if loc == "en" else "Italiano [IT]"
	_master_val_label.text = "%d%%" % _master_volume_pct
	_music_val_label.text = "%d%%" % AudioManager.get_music_volume_pct()
	_sfx_val_label.text = "%d%%" % AudioManager.get_sfx_volume_pct()
	_controls_label.text = LocalizationManager.translate_key("MENU_CONTROLS_TEXT")


func _on_lang_toggle_pressed() -> void:
	var next_loc: String = "it" if LocalizationManager.get_current_locale() == "en" else "en"
	LocalizationManager.set_locale(next_loc)
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _on_master_volume_delta(delta: int) -> void:
	_master_volume_pct = clampi(_master_volume_pct + delta, 0, 100)
	var bus_idx: int = AudioServer.get_bus_index("Master")
	if bus_idx >= 0:
		var db: float = linear_to_db(maxf(0.001, float(_master_volume_pct) / 100.0)) if _master_volume_pct > 0 else -80.0
		AudioServer.set_bus_volume_db(bus_idx, db)
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _on_music_volume_delta(delta: int) -> void:
	AudioManager.set_music_volume_pct(AudioManager.get_music_volume_pct() + delta)
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _on_sfx_volume_delta(delta: int) -> void:
	AudioManager.set_sfx_volume_pct(AudioManager.get_sfx_volume_pct() + delta)
	AudioManager.play_sfx(&"ui_click", 0.04)
	refresh_all()


func _on_locale_changed(_new_locale: String) -> void:
	refresh_all()


func _on_mind_vice_updated(_l: float, _luc: float, _f: float, _t: MindViceManager.ThresholdState) -> void:
	if visible:
		refresh_all()


func _on_anatomy_changed() -> void:
	if visible:
		refresh_all()


# ==============================================================================
# UI BUILDERS & FORMATTERS
# ==============================================================================

func _clear_children(container: Node) -> void:
	if container == null:
		return
	for child: Node in container.get_children():
		child.queue_free()


func _make_label(txt: String, font_sz: int, col: Color) -> Label:
	var lbl: Label = Label.new()
	lbl.text = txt
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	return lbl


func _make_stat_grid(rows: Array[Array]) -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 6)
	for pair: Array in rows:
		var k_lbl: Label = Label.new()
		k_lbl.text = String(pair[0])
		k_lbl.add_theme_font_size_override("font_size", 14)
		k_lbl.add_theme_color_override("font_color", COLOR_SECONDARY)
		k_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var v_lbl: Label = Label.new()
		v_lbl.text = String(pair[1])
		v_lbl.add_theme_font_size_override("font_size", 14)
		v_lbl.add_theme_color_override("font_color", COLOR_IVORY)
		v_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(k_lbl)
		grid.add_child(v_lbl)
	return grid


func _add_spacer(parent: Node, h: float) -> void:
	var s: Control = Control.new()
	s.custom_minimum_size = Vector2(0, h)
	parent.add_child(s)


func _short_slot_label(slot_id: StringName, mod: BodyModificationData) -> String:
	var pretty: String = String(slot_id).replace("_", " ").capitalize()
	if mod != null and mod.tier > 1:
		return "%s [T%d]" % [pretty, mod.tier]
	return pretty


func _short_lobe_label(lobe: BrainLobeData) -> String:
	match lobe.lobe_type:
		BrainLobeData.BrainLobeType.FRONTAL:
			return "Frontal (%d%%)" % int(round(lobe.integrity))
		BrainLobeData.BrainLobeType.TEMPORAL:
			return "Temporal (%d%%)" % int(round(lobe.integrity))
		BrainLobeData.BrainLobeType.PARIETAL:
			return "Parietal (%d%%)" % int(round(lobe.integrity))
		BrainLobeData.BrainLobeType.OCCIPITAL:
			return "Occipital (%d%%)" % int(round(lobe.integrity))
		BrainLobeData.BrainLobeType.LIMBIC:
			return "Limbic (%d%%)" % int(round(lobe.integrity))
		BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM:
			return "Cerebellum / Stem (%d%%)" % int(round(lobe.integrity))
		_:
			return lobe.name_key


func _format_band_name(band: GameEnums.ExtractionBand) -> String:
	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			return "DRUID [LIMBIC PREVERBAL]"
		GameEnums.ExtractionBand.BETA_GAMMA:
			return "TELEPATH [BETA-GAMMA]"
		GameEnums.ExtractionBand.THETA_DELTA:
			return "ONEIROPHAGE [THETA-DELTA]"
		GameEnums.ExtractionBand.POST_MORTEM:
			return "NECROMANCER [POST-MORTEM]"
		_:
			return "THE SHELL [NONE]"


func _format_band_req(band: GameEnums.ExtractionBand) -> String:
	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			return "Living Animal + Intact Brain"
		GameEnums.ExtractionBand.BETA_GAMMA:
			return "Awake Human + Intact Brain"
		GameEnums.ExtractionBand.THETA_DELTA:
			return "Sleeping / Unconscious + Intact Brain"
		GameEnums.ExtractionBand.POST_MORTEM:
			return "Fresh Corpse + Intact Brain"
		_:
			return "Extraction Physically Blocked"
