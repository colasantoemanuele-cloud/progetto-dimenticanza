class_name SurgicalTableUI
extends Control

## Surgical Table Interface (1280x720 gothic-clinical — Milestone 3).
## Allows:
## 1. Installing harvested or catalog grafts (Full Layer 1.5 pts vs Regional Segment 0.25 pts,
##    plus Face / Hands / Feet / Organs / 6 SNC Cortical Lobes) with live U-Curve & Cost Preview.
## 2. Upgrading the 6 Cerebral Lobes (Rank 0 -> 3) respecting atrophy locks (>=50% Cor).
## 3. Upgrading Kinesis Spells (Rank 1 -> 3) respecting Frontal/Lobe gates with AP invariance.

signal table_closed()
signal graft_installed(mod_id: StringName, slot_id: StringName)

enum TableTab {
	GRAFTS = 0,
	LOBES = 1,
	SPELLS = 2,
}

var active_tab: TableTab = TableTab.GRAFTS
var selected_graft_id: StringName = &""
var selected_segment: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.LEFT_ARM
var install_as_regional: bool = false

var _tab_buttons: Array[Button] = []
var _left_list: VBoxContainer = null
var _right_box: VBoxContainer = null
var _feedback_label: Label = null


func _ready() -> void:
	visible = false
	_build_ui()


func open_table() -> void:
	visible = true
	refresh_all()


func close_table() -> void:
	visible = false
	table_closed.emit()


func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.04, 0.04, 0.05, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root_v: VBoxContainer = VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	margin.add_child(root_v)

	# Header
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	root_v.add_child(top_bar)

	var title: Label = Label.new()
	title.text = "TAVOLO CHIRURGICO — INNESTI, LOBI & CINESI"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.84, 0.72, 0.46, 1.0))
	top_bar.add_child(title)

	var close_btn: Button = Button.new()
	close_btn.text = "CHIUDI [ESC]"
	close_btn.pressed.connect(close_table)
	top_bar.add_child(close_btn)

	# Tabs
	var tab_row: HBoxContainer = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	root_v.add_child(tab_row)
	var tab_titles: Array[String] = ["1. INNESTI (CURVA U)", "2. LOBI CEREBRALI (0->3)", "3. CINESI (RANK 1->3)"]
	_tab_buttons.clear()
	for i: int in range(tab_titles.size()):
		var tb: Button = Button.new()
		tb.text = tab_titles[i]
		var idx: int = i
		tb.pressed.connect(func() -> void: select_tab(idx as TableTab))
		tab_row.add_child(tb)
		_tab_buttons.append(tb)

	_feedback_label = Label.new()
	_feedback_label.text = ""
	_feedback_label.add_theme_font_size_override("font_size", 14)
	_feedback_label.add_theme_color_override("font_color", Color(0.55, 0.88, 0.65, 1.0))
	root_v.add_child(_feedback_label)

	# Split Body
	var split: HBoxContainer = HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	root_v.add_child(split)

	var left_panel: PanelContainer = PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(left_panel)

	var left_scroll: ScrollContainer = ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)

	_left_list = VBoxContainer.new()
	_left_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_list.add_theme_constant_override("separation", 6)
	left_scroll.add_child(_left_list)

	var right_panel: PanelContainer = PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(right_panel)

	var right_margin: MarginContainer = MarginContainer.new()
	right_margin.add_theme_constant_override("margin_left", 12)
	right_margin.add_theme_constant_override("margin_right", 12)
	right_margin.add_theme_constant_override("margin_top", 12)
	right_margin.add_theme_constant_override("margin_bottom", 12)
	right_panel.add_child(right_margin)

	_right_box = VBoxContainer.new()
	_right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_right_box.add_theme_constant_override("separation", 10)
	right_margin.add_child(_right_box)


func select_tab(tab: TableTab) -> void:
	active_tab = tab
	refresh_all()


func refresh_all() -> void:
	if _left_list == null or _right_box == null:
		return
	for c: Node in _left_list.get_children():
		c.queue_free()
	for c: Node in _right_box.get_children():
		c.queue_free()

	for i: int in range(_tab_buttons.size()):
		_tab_buttons[i].modulate = Color(1.0, 0.92, 0.68, 1.0) if i == int(active_tab) else Color(0.72, 0.72, 0.72, 1.0)

	match active_tab:
		TableTab.GRAFTS:
			_render_grafts_tab()
		TableTab.LOBES:
			_render_lobes_tab()
		TableTab.SPELLS:
			_render_spells_tab()


func _collect_installable_grafts() -> Array[BodyModificationData]:
	var out: Array[BodyModificationData] = []
	var seen: Dictionary = {}
	# 1. Harvested grafts from Surgical Excision (loaded from data/grafts/*.tres)
	if GameState.inventory_system != null:
		for gid: StringName in GameState.inventory_system.harvested_grafts:
			if seen.has(gid):
				continue
			var path: String = "res://data/grafts/%s.tres" % String(gid)
			if ResourceLoader.exists(path):
				var res: BodyModificationData = ResourceLoader.load(path) as BodyModificationData
				if res != null:
					out.append(res)
					seen[gid] = true
			elif GameState.anatomy_system != null:
				var cat_mod: BodyModificationData = GameState.anatomy_system.find_catalog_mod(gid)
				if cat_mod != null:
					out.append(cat_mod)
					seen[gid] = true
	# 2. Clinic baseline catalog grafts
	if GameState.anatomy_system != null:
		for mod: BodyModificationData in GameState.anatomy_system.available_mods:
			if mod != null and not seen.has(mod.mod_id):
				out.append(mod)
				seen[mod.mod_id] = true
	return out


func _render_grafts_tab() -> void:
	var grafts: Array[BodyModificationData] = _collect_installable_grafts()
	var selected_mod: BodyModificationData = null
	var surgery_forgotten: bool = MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"surgery_basics")

	for mod: BodyModificationData in grafts:
		if selected_graft_id.is_empty():
			selected_graft_id = mod.mod_id
		if mod.mod_id == selected_graft_id:
			selected_mod = mod
		var display_name: String = "???" if (surgery_forgotten and mod.tier == 1) else mod.name_key
		var gt_str: String = GameEnums.GraftType.keys()[mod.graft_type]
		var btn: Button = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "[%s] %s (%d Oboli)" % [gt_str, display_name, mod.obol_upgrade_cost]
		btn.modulate = Color(1.0, 0.92, 0.68, 1.0) if mod.mod_id == selected_graft_id else Color(0.8, 0.8, 0.8, 1.0)
		var mid_copy: StringName = mod.mod_id
		btn.pressed.connect(func() -> void:
			selected_graft_id = mid_copy
			refresh_all()
		)
		_left_list.add_child(btn)

	if selected_mod == null:
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Nessun innesto disponibile."
		_right_box.add_child(empty_lbl)
		return

	var preview_title: Label = Label.new()
	preview_title.text = "%s  [%s]" % [selected_mod.name_key, GameEnums.GraftType.keys()[selected_mod.graft_type]]
	preview_title.add_theme_font_size_override("font_size", 18)
	preview_title.add_theme_color_override("font_color", Color(0.84, 0.72, 0.46, 1.0))
	_right_box.add_child(preview_title)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = selected_mod.description_key
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_right_box.add_child(desc_lbl)

	# Modular Layer Regional vs Full Toggle
	var is_modular: bool = selected_mod.layer in BodyAnatomySystem.MODULAR_LAYERS and selected_mod.is_regional_capable
	if is_modular:
		var mode_row: HBoxContainer = HBoxContainer.new()
		var full_btn: Button = Button.new()
		full_btn.text = "COMPLETO 6/6 (1.5 pts)"
		full_btn.modulate = Color(1.0, 0.92, 0.68, 1.0) if not install_as_regional else Color(0.7, 0.7, 0.7, 1.0)
		full_btn.pressed.connect(func() -> void: install_as_regional = false; refresh_all())
		var reg_btn: Button = Button.new()
		reg_btn.text = "REGIONALE 1 ARTO (0.25 pts)"
		reg_btn.modulate = Color(1.0, 0.92, 0.68, 1.0) if install_as_regional else Color(0.7, 0.7, 0.7, 1.0)
		reg_btn.pressed.connect(func() -> void: install_as_regional = true; refresh_all())
		mode_row.add_child(full_btn)
		mode_row.add_child(reg_btn)
		_right_box.add_child(mode_row)

		if install_as_regional:
			var seg_row: HBoxContainer = HBoxContainer.new()
			for seg: GameEnums.AnatomicalSlot in BodyAnatomySystem.MODULAR_SEGMENTS:
				var sbtn: Button = Button.new()
				sbtn.text = String(GameEnums.get_slot_key(seg)).to_upper().replace("_", " ")
				sbtn.modulate = Color(1.0, 0.92, 0.68, 1.0) if seg == selected_segment else Color(0.7, 0.7, 0.7, 1.0)
				var seg_c: GameEnums.AnatomicalSlot = seg
				sbtn.pressed.connect(func() -> void: selected_segment = seg_c; refresh_all())
				seg_row.add_child(sbtn)
			_right_box.add_child(seg_row)

	# Live U-Curve & Cost Preview
	var preview: Dictionary = preview_graft_installation(selected_mod, is_modular and install_as_regional)
	var prev_lbl: Label = Label.new()
	prev_lbl.text = (
		"ANTEPRIMA INTERVENTO:\n"
		+ "• Costo Oboli: %d (Disponibili: %d)\n"
		+ "• Costo Fisiologico: +%.1f%% Corruzione · +%.1f%% Dissociazione\n"
		+ "• Curva 'a U' Attuale -> Prevista: %s -> %s (Eccesso: %.2f -> %.2f)"
	) % [
		int(preview["obol_cost"]),
		GameState.obols,
		float(preview["corruption_delta"]),
		float(preview["dissociation_delta"]),
		String(preview["current_zone"]),
		String(preview["projected_zone"]),
		float(preview["current_excess"]),
		float(preview["projected_excess"]),
	]
	prev_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_right_box.add_child(prev_lbl)

	var install_btn: Button = Button.new()
	install_btn.text = "ESEGUI INNESTO CHIRURGICO"
	install_btn.custom_minimum_size = Vector2(260, 42)
	install_btn.pressed.connect(func() -> void:
		var ok: bool = install_selected_graft(selected_mod, is_modular and install_as_regional, selected_segment, true)
		_feedback_label.text = "Innesto installato: %s." % selected_mod.name_key if ok else "Impossibile installare (Oboli insufficienti o già presente)."
		refresh_all()
	)
	_right_box.add_child(install_btn)


func preview_graft_installation(mod: BodyModificationData, regional: bool = false) -> Dictionary:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	var cur_u: Dictionary = sys.evaluate_graft_u_curve(GameState.extraction_band)
	var mult: float = 0.25 if regional else 1.0
	var added_weight: float = 0.25 if regional else mod.get_u_curve_weight()
	var pts: Dictionary = (cur_u["points_by_type"] as Dictionary).duplicate()
	var gt_int: int = int(mod.graft_type)
	pts[gt_int] = float(pts.get(gt_int, 0.0)) + added_weight
	var dom_pts: float = 0.0
	var tot_pts: float = 0.0
	for k: Variant in pts.keys():
		var v: float = float(pts[k])
		tot_pts += v
		if v > dom_pts:
			dom_pts = v
	var proj_excess: float = maxf(0.0, dom_pts - (tot_pts - dom_pts))
	var proj_zone: StringName = &"SAFE_ZONE"
	if proj_excess >= BodyAnatomySystem.U_CURVE_SATURATION_G2_MIN:
		proj_zone = &"SATURATION_GRADE_2"
	elif proj_excess > BodyAnatomySystem.U_CURVE_SAFE_MAX_EXCESS:
		proj_zone = &"SATURATION_GRADE_1"
	return {
		"obol_cost": maxi(1, int(round(float(mod.obol_upgrade_cost) * mult))) if mod.obol_upgrade_cost > 0 else 0,
		"corruption_delta": mod.corruption_cost * mult,
		"dissociation_delta": mod.dissociation_cost * mult,
		"current_zone": cur_u["zone"],
		"projected_zone": proj_zone,
		"current_excess": float(cur_u["excess"]),
		"projected_excess": proj_excess,
	}


func install_selected_graft(
	mod: BodyModificationData,
	regional: bool = false,
	segment: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.LEFT_ARM,
	pay_obols: bool = true
) -> bool:
	if mod == null or GameState.anatomy_system == null:
		return false
	var ok: bool = false
	if regional:
		ok = GameState.anatomy_system.install_regional_graft(mod, segment, pay_obols, true)
	else:
		ok = GameState.anatomy_system.install_or_replace_mod(mod, pay_obols, true)
	if ok:
		graft_installed.emit(mod.mod_id, mod.slot_id)
	return ok


func _render_lobes_tab() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	for lobe: BrainLobeData in sys.get_all_lobes_ordered():
		var blocked: bool = (lobe.upgrade_level == 2 and sys.is_lobe_rank3_blocked(lobe.lobe_type))
		var btn: Button = Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "%s — Rank %d/3 | Integrità %d%% %s" % [
			lobe.name_key,
			lobe.upgrade_level,
			int(round(lobe.integrity)),
			"[RANK 3 BLOCCATO DA ATROFIA]" if blocked else "(+12 Oboli)",
		]
		btn.disabled = (lobe.upgrade_level >= 3 or blocked or GameState.obols < 12)
		var lt_copy: BrainLobeData.BrainLobeType = lobe.lobe_type
		btn.pressed.connect(func() -> void:
			var ok: bool = sys.upgrade_brain_lobe(lt_copy, 12)
			_feedback_label.text = "Lobo potenziato!" if ok else "Potenziamento bloccato."
			refresh_all()
		)
		_left_list.add_child(btn)

	var note: Label = Label.new()
	note.text = "I Lobi atrofizzati dalla tua Via Estrattiva bloccano il Rank 3 quando la Corruzione >= 50%."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_right_box.add_child(note)


func _render_spells_tab() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	for kin: KinesisData in GameState.unlocked_kinesis:
		if kin == null:
			continue
		for sp: KinesisSpellData in GameState.get_active_combat_spells_for_kinesis(kin):
			if sp == null:
				continue
			var r: int = sys.get_spell_rank(sp.spell_id)
			var btn: Button = Button.new()
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.text = "%s [Rank %d/3 | %d AP INVARIANTE | Dmg %d] — Potenzia (10 Oboli)" % [
				sp.name_key, r, sp.ap_cost, sp.base_damage
			]
			btn.disabled = (r >= 3 or GameState.obols < 10)
			var sid_copy: StringName = sp.spell_id
			btn.pressed.connect(func() -> void:
				var ok: bool = sys.upgrade_kinesis_spell(sid_copy, 10)
				_feedback_label.text = "Cinesi potenziata (costo AP invariato)!" if ok else "Requisiti Lobo/Oboli non soddisfatti."
				refresh_all()
			)
			_left_list.add_child(btn)

	var note: Label = Label.new()
	note.text = "Rank 2 richiede Lobo Frontale >= 50% integrità. Rank 3 richiede Lobo pertinente >= Lv. 2 (non atrofizzato). Il costo AP non scende mai."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_right_box.add_child(note)
