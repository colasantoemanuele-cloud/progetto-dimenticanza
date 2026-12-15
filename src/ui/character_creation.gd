class_name CharacterCreationUI
extends Control

## Direct Clinical Intake UI ("Cartella Clinica di Ingresso" — CATALOG_MEMORIES_ORIGINS.md).
## Zero questionnaire: direct 3-block selection of Origin (5), Macro-Kinesis School (6),
## and Starting Kit (Option A: Surgical Graft vs Option B: Equivalent Tool — 0 Grafts Pure Human Run).

signal character_confirmed(summary: Dictionary)

const ORIGIN_PATHS: Array[String] = [
	"res://data/origins/origin_necromancer.tres",
	"res://data/origins/origin_oneirophage.tres",
	"res://data/origins/origin_telepath.tres",
	"res://data/origins/origin_druid.tres",
	"res://data/origins/origin_inextractor.tres",
]

const SCHOOL_ORDER: Array[GameEnums.MacroKinesisSchool] = [
	GameEnums.MacroKinesisSchool.BIOKINESIS,
	GameEnums.MacroKinesisSchool.ATMOKINESIS,
	GameEnums.MacroKinesisSchool.SPACEKINESIS,
	GameEnums.MacroKinesisSchool.CHRONOKINESIS,
	GameEnums.MacroKinesisSchool.MATERIOKINESIS,
	GameEnums.MacroKinesisSchool.VOIDKINESIS,
]

const SANDBOX_SCENE_PATH: String = "res://scenes/vertical_slice/vs_week09_sandbox.tscn"

@export var transition_to_sandbox_on_confirm: bool = false

var origins: Array[OriginData] = []
var selected_origin_index: int = 0
var selected_school: GameEnums.MacroKinesisSchool = GameEnums.MacroKinesisSchool.BIOKINESIS
var use_option_a_graft: bool = false
var selected_graft_subindex: int = 0

var _origin_buttons: Array[Button] = []
var _school_buttons: Array[Button] = []
var _kit_a_btn: Button = null
var _kit_b_btn: Button = null
var _graft_variant_box: HBoxContainer = null
var _summary_label: RichTextLabel = null
var _confirm_btn: Button = null


func _ready() -> void:
	_load_origins()
	_build_clinical_dossier_ui()
	_refresh_ui()


func _load_origins() -> void:
	origins.clear()
	for path: String in ORIGIN_PATHS:
		var res: Resource = ResourceLoader.load(path)
		if res is OriginData:
			origins.append(res as OriginData)


func _build_clinical_dossier_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.055, 0.05, 0.06, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var outer_margin: MarginContainer = MarginContainer.new()
	outer_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	outer_margin.add_theme_constant_override("margin_left", 28)
	outer_margin.add_theme_constant_override("margin_right", 28)
	outer_margin.add_theme_constant_override("margin_top", 20)
	outer_margin.add_theme_constant_override("margin_bottom", 20)
	add_child(outer_margin)

	var root_vbox: VBoxContainer = VBoxContainer.new()
	root_vbox.add_theme_constant_override("separation", 14)
	outer_margin.add_child(root_vbox)

	# Header
	var header: Label = Label.new()
	header.text = "CARTELLA CLINICA DI INGRESSO — PROGETTO DIMENTICANZA"
	header.add_theme_font_size_override("font_size", 24)
	header.add_theme_color_override("font_color", Color(0.84, 0.72, 0.46, 1.0))
	root_vbox.add_child(header)

	var sub_header: Label = Label.new()
	sub_header.text = "Seleziona Origine / Via Estrattiva, Macro-Scuola Cinetica e Dotazione Iniziale (30 Ricordi Operativi · 6 Ricordi Nucleo)."
	sub_header.add_theme_font_size_override("font_size", 14)
	sub_header.add_theme_color_override("font_color", Color(0.72, 0.69, 0.64, 1.0))
	root_vbox.add_child(sub_header)

	# Main 3-column layout
	var cols: HBoxContainer = HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 18)
	root_vbox.add_child(cols)

	# Block 1: 5 Origins
	var col1: VBoxContainer = _add_section_column(cols, "1. ORIGINE & VIA ESTRATTIVA (5)", 1.0)
	_origin_buttons.clear()
	for i: int in range(origins.size()):
		var orig: OriginData = origins[i]
		var btn: Button = Button.new()
		btn.text = "%s\n%s" % [orig.name_key, orig.subtitle_key]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 56)
		var idx_copy: int = i
		btn.pressed.connect(func() -> void: select_origin_index(idx_copy))
		col1.add_child(btn)
		_origin_buttons.append(btn)

	# Block 2: 6 Macro-Schools
	var col2: VBoxContainer = _add_section_column(cols, "2. MACRO-SCUOLA CINETICA (6)", 1.0)
	_school_buttons.clear()
	for school: GameEnums.MacroKinesisSchool in SCHOOL_ORDER:
		var tag_name: String = GameEnums.ResonanceTag.keys()[GameEnums.get_tag_for_school(school)]
		var btn: Button = Button.new()
		btn.text = "%s  [%s]" % [GameEnums.get_school_display_name(school), tag_name]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 44)
		var school_copy: GameEnums.MacroKinesisSchool = school
		btn.pressed.connect(func() -> void: select_macro_school(school_copy))
		col2.add_child(btn)
		_school_buttons.append(btn)

	# Block 3: Starting Kit + Clinical Dossier Summary
	var col3: VBoxContainer = _add_section_column(cols, "3. DOTAZIONE INIZIALE & RIEPILOGO", 1.35)

	_kit_a_btn = Button.new()
	_kit_a_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_kit_a_btn.custom_minimum_size = Vector2(0, 54)
	_kit_a_btn.pressed.connect(func() -> void: select_kit_option(true, selected_graft_subindex))
	col3.add_child(_kit_a_btn)

	_graft_variant_box = HBoxContainer.new()
	_graft_variant_box.add_theme_constant_override("separation", 8)
	col3.add_child(_graft_variant_box)

	_kit_b_btn = Button.new()
	_kit_b_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_kit_b_btn.custom_minimum_size = Vector2(0, 54)
	_kit_b_btn.pressed.connect(func() -> void: select_kit_option(false, 0))
	col3.add_child(_kit_b_btn)

	var summary_panel: PanelContainer = PanelContainer.new()
	summary_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col3.add_child(summary_panel)

	_summary_label = RichTextLabel.new()
	_summary_label.bbcode_enabled = true
	_summary_label.fit_content = false
	_summary_label.scroll_active = true
	_summary_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary_panel.add_child(_summary_label)

	# Footer action bar
	var footer: HBoxContainer = HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_END
	root_vbox.add_child(footer)

	_confirm_btn = Button.new()
	_confirm_btn.text = "CONFERMA CARTELLA CLINICA & AVVIA SANDBOX"
	_confirm_btn.custom_minimum_size = Vector2(390, 46)
	_confirm_btn.pressed.connect(func() -> void:
		var res: Dictionary = confirm_selection()
		if bool(res.get("ok", false)) and transition_to_sandbox_on_confirm and get_tree() != null:
			get_tree().change_scene_to_file(SANDBOX_SCENE_PATH)
	)
	footer.add_child(_confirm_btn)


func _add_section_column(parent: HBoxContainer, title: String, stretch_ratio: float = 1.0) -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = stretch_ratio
	parent.add_child(panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var lbl: Label = Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color(0.84, 0.72, 0.46, 1.0))
	vbox.add_child(lbl)
	return vbox


func get_selected_origin() -> OriginData:
	if origins.is_empty():
		return null
	return origins[clampi(selected_origin_index, 0, origins.size() - 1)]


func select_origin_index(idx: int) -> void:
	if origins.is_empty():
		return
	selected_origin_index = clampi(idx, 0, origins.size() - 1)
	selected_graft_subindex = 0
	_refresh_ui()


func select_origin_by_id(origin_id: StringName) -> bool:
	for i: int in range(origins.size()):
		if origins[i] != null and origins[i].origin_id == origin_id:
			select_origin_index(i)
			return true
	return false


func select_macro_school(school: GameEnums.MacroKinesisSchool) -> void:
	selected_school = school
	_refresh_ui()


func select_kit_option(option_a_graft: bool, graft_subindex: int = 0) -> void:
	use_option_a_graft = option_a_graft
	selected_graft_subindex = maxi(0, graft_subindex)
	_refresh_ui()


func confirm_selection() -> Dictionary:
	var origin: OriginData = get_selected_origin()
	if origin == null:
		return { "ok": false, "reason": "NO_ORIGIN_LOADED" }
	var result: Dictionary = GameState.initialize_from_clinical_intake(
		origin,
		selected_school,
		use_option_a_graft,
		selected_graft_subindex
	)
	if bool(result.get("ok", false)):
		character_confirmed.emit(result)
	return result


func _refresh_ui() -> void:
	var orig: OriginData = get_selected_origin()
	if orig == null:
		return

	for i: int in range(_origin_buttons.size()):
		var b: Button = _origin_buttons[i]
		b.modulate = Color(1.0, 0.92, 0.68, 1.0) if i == selected_origin_index else Color(0.72, 0.72, 0.72, 1.0)

	for i: int in range(_school_buttons.size()):
		var b: Button = _school_buttons[i]
		b.modulate = Color(1.0, 0.92, 0.68, 1.0) if SCHOOL_ORDER[i] == selected_school else Color(0.72, 0.72, 0.72, 1.0)

	if _kit_a_btn != null:
		_kit_a_btn.text = "OPZIONE A — %s" % orig.option_a_label
		_kit_a_btn.modulate = Color(1.0, 0.84, 0.62, 1.0) if use_option_a_graft else Color(0.70, 0.70, 0.70, 1.0)
	if _kit_b_btn != null:
		_kit_b_btn.text = "OPZIONE B — %s" % orig.option_b_label
		_kit_b_btn.modulate = Color(0.72, 0.96, 0.78, 1.0) if not use_option_a_graft else Color(0.70, 0.70, 0.70, 1.0)

	# Sub-selector when an origin offers multiple Option A grafts (e.g. Necromancer: hand vs eye)
	if _graft_variant_box != null:
		for child: Node in _graft_variant_box.get_children():
			child.queue_free()
		_graft_variant_box.visible = use_option_a_graft and orig.option_a_graft_ids.size() > 1
		if _graft_variant_box.visible:
			for gi: int in range(orig.option_a_graft_ids.size()):
				var gid: StringName = orig.option_a_graft_ids[gi]
				var vbtn: Button = Button.new()
				vbtn.text = String(gid).replace("graft_", "").replace("_", " ").capitalize()
				vbtn.modulate = Color(1.0, 0.92, 0.68, 1.0) if gi == selected_graft_subindex else Color(0.72, 0.72, 0.72, 1.0)
				var gi_copy: int = gi
				vbtn.pressed.connect(func() -> void: select_kit_option(true, gi_copy))
				_graft_variant_box.add_child(vbtn)

	if _summary_label != null:
		var preview_kin: KinesisData = GameState.build_macro_school_base_kinesis(selected_school)
		var spell_names: PackedStringArray = PackedStringArray()
		for sp: KinesisSpellData in preview_kin.spells:
			spell_names.append("%s (%d AP)" % [sp.name_key, sp.ap_cost])
		var tag_str: String = GameEnums.ResonanceTag.keys()[preview_kin.resonance_tag]
		var kit_desc: String = orig.option_a_description if use_option_a_graft else orig.option_b_description
		var grafts_str: String = "1 Innesto Iniziale" if use_option_a_graft else "0 Innesti (Run Umana Pura)"
		_summary_label.text = (
			"[b]%s[/b] — [color=#d6b875]%s[/color]\n%s\n\n"
			+ "[b]Arma Base:[/b] %s\n"
			+ "[b]Macro-Scuola:[/b] %s [%s]\n"
			+ "[b]3 Mosse Base:[/b] %s\n"
			+ "[b]Dotazione:[/b] %s — %s\n"
			+ "[b]Memorie Iniziali:[/b] 30 Ricordi Operativi · 6 Ricordi del Nucleo (Zero Telomeri)"
		) % [
			orig.name_key,
			orig.subtitle_key,
			orig.description_key,
			orig.starter_weapon_name,
			preview_kin.name_key,
			tag_str,
			", ".join(spell_names),
			grafts_str,
			kit_desc,
		]
