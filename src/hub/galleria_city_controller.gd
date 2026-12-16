class_name GalleriaCityController
extends Control

## Main Interactive Controller for Hub "La Galleria" (scenes/hub/galleria_city.tscn — HD 1280x720, Week 10).
## Hosts the 3 Zones x 20 Locations (60 .tres), interactive topological minimap, Balance of Terror Customs,
## 2 Markets, 2 Clinics (SurgicalTableUI), Legal Experiences vs 7 Deadly Sins (Roulette & Fight Pit),
## Roaming Black Pope, Secret Abattoir + Non-Lethal Capture Escape, Civil War, and Mind Vice/Amnesia UI reactivity.

const COMBAT_SCENE_PATH: String = "res://scenes/combat/combat_scene.tscn"
const STATUS_MENU_PATH: String = "res://scenes/ui/status_menu.tscn"
const SURGICAL_TABLE_PATH: String = "res://scenes/ui/surgical_table_ui.tscn"
const ROULETTE_SCENE_PATH: String = "res://scenes/hub/vice_casino.tscn"
const ESCAPE_SCENE_PATH: String = "res://scenes/hub/abattoir_escape.tscn"

var fight_pit_manager: FightPitManager = FightPitManager.new()
var status_menu: StatusMenu = null
var surgical_table: SurgicalTableUI = null
var combat_overlay: CombatScene = null
var roulette_overlay: RouletteMinigame = null
var escape_overlay: AbattoirEscapeController = null

var _active_combat_context: StringName = &"" # &"white_guard", &"fight_pit", &"elite_captor", &"slum_predator"
var _pending_insist_target: StringName = &""
var _selected_pit_rule: FightPitManager.PitRule = FightPitManager.PitRule.STANDARD_CAGE

var _header_label: Label = null
var _stats_label: Label = null
var _phase_buttons: Array[Button] = []
var _minimap_canvas: ZoneMinimapCanvas = null
var _minimap_nodes_layer: Control = null
var _loc_title_label: Label = null
var _loc_desc_label: RichTextLabel = null
var _actions_box: VBoxContainer = null
var _nav_box: HFlowContainer = null
var _log_label: RichTextLabel = null
var _root_panel: PanelContainer = null


func _ready() -> void:
	# Seed a valid Pure Human Druid build if launched directly for immediate playtesting
	if not bool(GameState.get_narrative_flag(&"clinical_intake_completed", false)):
		var fallback_origin: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
		if fallback_origin != null:
			GameState.initialize_from_clinical_intake(fallback_origin, GameEnums.MacroKinesisSchool.BIOKINESIS, false)
			GameState.add_obols(80)
	if HubEconomyManager.get_location(GameState.current_hub_location_id) == null:
		GameState.set_hub_location(GameEnums.CityZone.MIDCITY, &"mid_refuge")

	_build_ui()
	_mount_overlays()
	_append_log("Benvenuto ne La Galleria. Usa la minimappa o i collegamenti a destra per esplorare i 60 luoghi.")
	refresh_all()


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.04, 0.038, 0.045, 1.0)
	add_child(bg)

	_root_panel = PanelContainer.new()
	_root_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_panel.offset_left = 14.0
	_root_panel.offset_top = 12.0
	_root_panel.offset_right = -14.0
	_root_panel.offset_bottom = -12.0
	add_child(_root_panel)

	var margin: MarginContainer = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	_root_panel.add_child(margin)

	var main_vbox: VBoxContainer = VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 8)
	margin.add_child(main_vbox)

	# --- TOP BAR ---
	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)

	_header_label = Label.new()
	_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_header_label.add_theme_font_size_override("font_size", 18)
	_header_label.add_theme_color_override("font_color", Color(0.88, 0.74, 0.44, 1.0))
	top_bar.add_child(_header_label)

	# Discrete Phase Test Switcher (F1..F4)
	var phase_lbl: Label = Label.new()
	phase_lbl.text = "Fase:"
	phase_lbl.add_theme_font_size_override("font_size", 13)
	top_bar.add_child(phase_lbl)
	for p_idx: int in range(4):
		var pbtn: Button = Button.new()
		pbtn.text = "F%d" % (p_idx + 1)
		pbtn.custom_minimum_size = Vector2(36, 28)
		pbtn.pressed.connect(_on_debug_phase_selected.bind(p_idx as GameEnums.CityPhase))
		top_bar.add_child(pbtn)
		_phase_buttons.append(pbtn)

	var status_btn: Button = Button.new()
	status_btn.text = "[TAB] STATO"
	status_btn.pressed.connect(func() -> void:
		if status_menu != null:
			status_menu.open_menu()
	)
	top_bar.add_child(status_btn)
	main_vbox.add_child(top_bar)

	_stats_label = Label.new()
	_stats_label.add_theme_font_size_override("font_size", 14)
	_stats_label.add_theme_color_override("font_color", Color(0.84, 0.82, 0.76, 1.0))
	main_vbox.add_child(_stats_label)

	# --- BODY SPLIT (LEFT: 20-NODE MINIMAP, RIGHT: LOCATION DETAILS & ACTIONS) ---
	var body_hbox: HBoxContainer = HBoxContainer.new()
	body_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_hbox.add_theme_constant_override("separation", 14)
	main_vbox.add_child(body_hbox)

	# Left Minimap Column
	var map_col: VBoxContainer = VBoxContainer.new()
	map_col.custom_minimum_size = Vector2(520, 0)
	map_col.add_theme_constant_override("separation", 6)
	body_hbox.add_child(map_col)

	var map_title: Label = Label.new()
	map_title.text = "MINIMAPPA DI ZONA (20 LUOGHI) — Clicca un nodo adiacente per spostarti"
	map_title.add_theme_font_size_override("font_size", 13)
	map_title.add_theme_color_override("font_color", Color(0.74, 0.70, 0.62, 1.0))
	map_col.add_child(map_title)

	var map_holder: Control = Control.new()
	map_holder.custom_minimum_size = Vector2(510, 390)
	map_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_col.add_child(map_holder)

	_minimap_canvas = ZoneMinimapCanvas.new()
	_minimap_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_holder.add_child(_minimap_canvas)

	_minimap_nodes_layer = Control.new()
	_minimap_nodes_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_holder.add_child(_minimap_nodes_layer)

	var legend_lbl: Label = Label.new()
	legend_lbl.text = "Legenda: [QUI] Posizione · [!] Rischio Agguato · [PN] Papa Nero · [↑/↓] Varco Zona"
	legend_lbl.add_theme_font_size_override("font_size", 12)
	legend_lbl.add_theme_color_override("font_color", Color(0.68, 0.65, 0.60, 1.0))
	map_col.add_child(legend_lbl)

	# Right Location Panel Column
	var right_col: VBoxContainer = VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	body_hbox.add_child(right_col)

	_loc_title_label = Label.new()
	_loc_title_label.add_theme_font_size_override("font_size", 20)
	_loc_title_label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.60, 1.0))
	right_col.add_child(_loc_title_label)

	_loc_desc_label = RichTextLabel.new()
	_loc_desc_label.fit_content = true
	_loc_desc_label.custom_minimum_size = Vector2(0, 74)
	_loc_desc_label.add_theme_font_size_override("normal_font_size", 15)
	right_col.add_child(_loc_desc_label)

	var act_scroll: ScrollContainer = ScrollContainer.new()
	act_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	act_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_col.add_child(act_scroll)

	_actions_box = VBoxContainer.new()
	_actions_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_actions_box.add_theme_constant_override("separation", 6)
	act_scroll.add_child(_actions_box)

	var nav_hdr: Label = Label.new()
	nav_hdr.text = "COLLEGAMENTI ADIACENTI:"
	nav_hdr.add_theme_font_size_override("font_size", 13)
	nav_hdr.add_theme_color_override("font_color", Color(0.84, 0.72, 0.44, 1.0))
	right_col.add_child(nav_hdr)

	_nav_box = HFlowContainer.new()
	_nav_box.add_theme_constant_override("h_separation", 8)
	_nav_box.add_theme_constant_override("v_separation", 6)
	right_col.add_child(_nav_box)

	# --- BOTTOM EVENT LOG ---
	_log_label = RichTextLabel.new()
	_log_label.custom_minimum_size = Vector2(0, 88)
	_log_label.scroll_following = true
	_log_label.add_theme_font_size_override("normal_font_size", 13)
	main_vbox.add_child(_log_label)


func _mount_overlays() -> void:
	var st_packed: PackedScene = ResourceLoader.load(STATUS_MENU_PATH) as PackedScene
	if st_packed != null:
		status_menu = st_packed.instantiate() as StatusMenu
		add_child(status_menu)

	var surg_packed: PackedScene = ResourceLoader.load(SURGICAL_TABLE_PATH) as PackedScene
	if surg_packed != null:
		surgical_table = surg_packed.instantiate() as SurgicalTableUI
		surgical_table.table_closed.connect(func() -> void: refresh_all())
		add_child(surgical_table)

	var roul_packed: PackedScene = ResourceLoader.load(ROULETTE_SCENE_PATH) as PackedScene
	if roul_packed != null:
		roulette_overlay = roul_packed.instantiate() as RouletteMinigame
		roulette_overlay.visible = false
		roulette_overlay.closed.connect(func() -> void:
			roulette_overlay.visible = false
			refresh_all()
		)
		add_child(roulette_overlay)

	var esc_packed: PackedScene = ResourceLoader.load(ESCAPE_SCENE_PATH) as PackedScene
	if esc_packed != null:
		escape_overlay = esc_packed.instantiate() as AbattoirEscapeController
		escape_overlay.visible = false
		escape_overlay.escape_completed.connect(func(_dest: StringName) -> void:
			escape_overlay.visible = false
			_append_log("Fuga completata: sei riemerso nel Vicolo degli Scarti nei Bassifondi.")
			refresh_all()
		)
		add_child(escape_overlay)

	var cs_packed: PackedScene = ResourceLoader.load(COMBAT_SCENE_PATH) as PackedScene
	if cs_packed != null:
		combat_overlay = cs_packed.instantiate() as CombatScene
		combat_overlay.auto_start_demo = false
		combat_overlay.visible = false
		add_child(combat_overlay)
		if combat_overlay.combat_manager != null:
			combat_overlay.combat_manager.combat_ended.connect(_on_combat_finished)


func _format_obols(amount: int) -> String:
	if MemoryChainManager != null and MemoryChainManager.is_domain_forgotten(&"currency_oboli"):
		return "???"
	return str(amount)


func _format_signage(text: String) -> String:
	if GameState.is_core_memory_tag_burned(GameEnums.ResonanceTag.KNOWLEDGE):
		return "???"
	return text


func _zone_name(z: GameEnums.CityZone) -> String:
	match z:
		GameEnums.CityZone.MIDCITY:
			return "ZONA 1 — CITTÀ DI MEZZO"
		GameEnums.CityZone.UPPER_QUARTER:
			return "ZONA 2 — QUARTIERE ALTO"
		GameEnums.CityZone.SLUMS:
			return "ZONA 3 — BASSIFONDI"
	return "LA GALLERIA"


func _phase_name(p: GameEnums.CityPhase) -> String:
	match p:
		GameEnums.CityPhase.PHASE_1_ROTTEN_PEACE:
			return "Fase 1: Pace Marcia"
		GameEnums.CityPhase.PHASE_2_ATROCITY:
			return "Fase 2: Atrocità & Sospetto"
		GameEnums.CityPhase.PHASE_3_CIVIL_WAR:
			return "Fase 3: Guerra Civile"
		GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE:
			return "Fase 4: Collasso Cuciture"
	return ""


func refresh_all() -> void:
	var loc: HubLocationData = HubEconomyManager.get_location(GameState.current_hub_location_id)
	if loc == null:
		return

	# Apply UICorruptionDirector atmospheric tint if Corruption >= 50%
	var corr_profile: Dictionary = UICorruptionDirector.get_active_profile(int(GameState.extraction_band), MindViceManager.livello_corruzione)
	if _root_panel != null:
		_root_panel.modulate = corr_profile.get("tint", Color.WHITE) as Color

	_header_label.text = "LA GALLERIA  |  %s  |  %s" % [
		_zone_name(loc.zone),
		_phase_name(GameState.city_phase),
	]
	for i: int in range(_phase_buttons.size()):
		_phase_buttons[i].modulate = Color(1.0, 0.88, 0.45, 1.0) if i == int(GameState.city_phase) else Color(0.7, 0.7, 0.7, 1.0)

	var customs_state: Dictionary = HubEconomyManager.is_upper_quarter_accessible()
	_stats_label.text = (
		"HP: %d/%d  |  OBOLI: %s  |  CORR: %.0f%%  |  SATURAZIONE: %d/%d  |  FIDUCIA: %d  |  OSTILITÀ: %d  |  DOGANA: %s  |  GUERRA: %s (%+d)"
		% [
			GameState.player_hp,
			GameState.player_max_hp,
			_format_obols(GameState.obols),
			MindViceManager.livello_corruzione,
			HubEconomyManager.get_remaining_saturation(),
			HubEconomyManager.get_max_cycle_saturation(),
			GameState.aristocrat_trust,
			GameState.aristocrat_enmity,
			"OK" if bool(customs_state.get("allowed", false)) else "BLOCCATA",
			GameEnums.CivilWarStance.keys()[GameState.civil_war_stance],
			GameState.war_balance,
		]
	)

	_loc_title_label.text = _format_signage(loc.name_key)
	var raw_desc: String = loc.get_description_for_phase(GameState.city_phase)
	# Necromancer >= 50% Corruption visual horror reactivity: sees living patrons as stiff corpses
	if GameState.extraction_band == GameEnums.ExtractionBand.POST_MORTEM and MindViceManager.livello_corruzione >= 50.0:
		raw_desc += "\n[PERCEZIONE NECROMANTE >=50%]: I passanti attorno a te appaiono come cadaveri grigi che si ostinano a camminare."
	if PapaNeroRoamer.is_present_at(loc.location_id):
		raw_desc += "\n[PRESENZA]: Il Papa Nero osserva in silenzio da un angolo d'ombra."
	_loc_desc_label.text = DialogueFilter.filter_line(raw_desc)

	_refresh_minimap(loc)
	_refresh_location_actions(loc)
	_refresh_adjacent_nav(loc)


func _refresh_minimap(current_loc: HubLocationData) -> void:
	for c: Node in _minimap_nodes_layer.get_children():
		if c is CanvasItem:
			(c as CanvasItem).visible = false
		c.queue_free()

	var space_burned: bool = GameState.is_core_memory_tag_burned(GameEnums.ResonanceTag.SPACE)
	var zone_locs: Array[HubLocationData] = HubEconomyManager.get_locations_in_zone(current_loc.zone)
	var loc_map: Dictionary = {}
	for zl: HubLocationData in zone_locs:
		loc_map[zl.location_id] = zl

	# Build visible edge list inside the current zone
	var edges: Array[Dictionary] = []
	var seen_edges: Dictionary = {}
	for zl: HubLocationData in zone_locs:
		if zl.is_hidden_until_discovered and not GameState.abattoir_discovered:
			continue
		for cid: StringName in zl.connected_location_ids:
			if not loc_map.has(cid):
				continue
			var dst: HubLocationData = loc_map[cid] as HubLocationData
			if dst.is_hidden_until_discovered and not GameState.abattoir_discovered:
				continue
			var k1: String = "%s->%s" % [String(zl.location_id), String(cid)]
			var k2: String = "%s->%s" % [String(cid), String(zl.location_id)]
			if seen_edges.has(k1) or seen_edges.has(k2):
				continue
			seen_edges[k1] = true
			var is_adj: bool = (zl.location_id == current_loc.location_id or cid == current_loc.location_id)
			edges.append({ "from": zl.map_coords, "to": dst.map_coords, "active": is_adj, "one_way": zl.is_one_way_exit })

	_minimap_canvas.set_graph_edges(edges, space_burned)

	if space_burned:
		var fade_lbl: Label = Label.new()
		fade_lbl.text = "MAPPA SVUOTATA\n(Ricordo Nucleo [SPAZIO] bruciato)"
		fade_lbl.position = Vector2(120, 165)
		fade_lbl.add_theme_color_override("font_color", Color(0.85, 0.35, 0.35, 1.0))
		_minimap_nodes_layer.add_child(fade_lbl)
		return

	for zl: HubLocationData in zone_locs:
		if zl.is_hidden_until_discovered and not GameState.abattoir_discovered:
			continue
		var is_curr: bool = (zl.location_id == current_loc.location_id)
		var is_adj: bool = (zl.location_id in current_loc.connected_location_ids)
		var btn: Button = Button.new()
		var short_name: String = _format_signage(zl.name_key)
		if short_name.length() > 14:
			short_name = short_name.substr(0, 13) + "…"
		var badge: String = ""
		if is_curr:
			badge = "[QUI] "
		elif PapaNeroRoamer.is_present_at(zl.location_id):
			badge = "[PN] "
		elif zl.has_street_ambush_risk:
			badge = "[!] "
		elif zl.role == GameEnums.HubLocationRole.TRANSIT_GATE:
			badge = "[↕] "
		btn.text = "%s%s" % [badge, short_name]
		btn.add_theme_font_size_override("font_size", 10)
		btn.custom_minimum_size = Vector2(90, 26)
		btn.position = zl.map_coords - Vector2(45, 13)
		btn.disabled = (not is_adj and not is_curr)
		if is_curr:
			btn.modulate = Color(1.0, 0.45, 0.38, 1.0)
		elif is_adj:
			btn.modulate = Color(1.0, 0.90, 0.55, 1.0)
		else:
			btn.modulate = Color(0.62, 0.62, 0.65, 0.85)
		btn.pressed.connect(_on_travel_requested.bind(zl.location_id))
		_minimap_nodes_layer.add_child(btn)


func _refresh_location_actions(loc: HubLocationData) -> void:
	for c: Node in _actions_box.get_children():
		if c is CanvasItem:
			(c as CanvasItem).visible = false
		c.queue_free()

	# Pending Customs Insistence Choice
	if not _pending_insist_target.is_empty():
		var warn: Label = Label.new()
		warn.text = "RESPINTI DALLA GUARDIA BIANCA: le tue modifiche superano la soglia tollerata dal Quartiere Alto."
		warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		warn.add_theme_color_override("font_color", Color(0.95, 0.42, 0.38, 1.0))
		_actions_box.add_child(warn)
		_add_action_button("RITIRATI (Mantieni la calma)", func() -> void:
			_pending_insist_target = &""
			_append_log("Ti ritiri dalla Dogana d'Ottone senza provocare la Guardia Bianca.")
			refresh_all()
		)
		_add_action_button("INSISTI / FORZA L'INGRESSO -> Combatti Guardia Bianca (+20 Ostilità)", func() -> void:
			var target: StringName = _pending_insist_target
			_pending_insist_target = &""
			var res: Dictionary = HubEconomyManager.insist_against_denial(target)
			var enemy: EnemyData = res.get("enemy", null) as EnemyData
			_append_log("Forzi il blocco alla Dogana! La Guardia Bianca ti attacca (+20 Ostilità Aristocratica).")
			if enemy != null:
				_launch_combat(enemy, &"white_guard")
		)
		return

	match loc.role:
		GameEnums.HubLocationRole.REFUGE:
			_add_action_button("INCISORE MNEMONICO — Salva Stato (JSON v2 — ZERO cure gratuite)", func() -> void:
				var r: Dictionary = HubEconomyManager.use_refuge_rest_or_etcher(1)
				_append_log(String(r.get("message", "")))
				refresh_all()
			)
			_add_action_button("CARICA ULTIMA INCISIONE (Slot 1)", func() -> void:
				var loaded: Dictionary = MetaSaveManager.load_game(1)
				_append_log("Incisione caricata (v%d)." % int(loaded.get("version", 0)) if not loaded.is_empty() else "Nessuna incisione trovata.")
				refresh_all()
			)
			_add_action_button("DEPOSITO RIFUGIO — Deposita 1 Benda (In cassa: %d)" % GameState.hub_storage_items.size(), func() -> void:
				var ok: bool = HubEconomyManager.deposit_storage_item(&"bandage")
				_append_log("Benda depositata nel Rifugio." if ok else "Nessuna benda disponibile da depositare.")
				refresh_all()
			)

		GameEnums.HubLocationRole.ELEVATOR_TERMINAL:
			_add_action_button("SIMULA RIENTRO DA SPEDIZIONE (Resetta Saturazione & Ruota Papa Nero)", func() -> void:
				HubEconomyManager.reset_cycle_saturation()
				var next_pn: StringName = PapaNeroRoamer.rotate_location()
				var pn_loc: HubLocationData = HubEconomyManager.get_location(next_pn)
				_append_log("Nuovo ciclo spedizione: Saturazione Sinaptica azzerata. Il Papa Nero è stato avvistato presso: %s." % (pn_loc.name_key if pn_loc != null else String(next_pn)))
				refresh_all()
			)

		GameEnums.HubLocationRole.MARKET_LEGAL, GameEnums.HubLocationRole.MARKET_BLACK:
			var is_black: bool = (loc.role == GameEnums.HubLocationRole.MARKET_BLACK)
			var catalog: Array[Dictionary] = HubEconomyManager.get_black_market_catalog() if is_black else HubEconomyManager.get_legal_market_catalog()
			for entry: Dictionary in catalog:
				var eid: StringName = entry["id"] as StringName
				var price: int = int(entry["price"])
				var disc: String = " [-15% UMANO PURO]" if bool(entry.get("pure_human_discount", false)) else ""
				_add_action_button("ACQUISTA: %s — %s Oboli%s" % [String(entry["name"]), _format_obols(price), disc], func() -> void:
					var r: Dictionary = HubEconomyManager.buy_market_item(is_black, eid)
					_append_log("Acquistato %s." % String(entry["name"]) if bool(r.get("ok", false)) else "Acquisto fallito: %s." % String(r.get("reason", "")))
					refresh_all()
				)

		GameEnums.HubLocationRole.CLINIC_LEGAL:
			_add_action_button("SUTURA STERILE COMPLETA (30 Oboli -> 100% HP, 0 rischi)", func() -> void:
				var r: Dictionary = HubEconomyManager.use_legal_clinic_treatment(&"full_clean_heal")
				_append_log(String(r.get("message", r.get("reason", ""))))
				refresh_all()
			)
			_add_action_button("DIALISI CLINICA PULITA (35 Oboli -> Azzera Stomaco/Fegato/Polmoni)", func() -> void:
				var r: Dictionary = HubEconomyManager.use_legal_clinic_treatment(&"clean_dialysis")
				_append_log(String(r.get("message", r.get("reason", ""))))
				refresh_all()
			)
			var note: Label = Label.new()
			note.text = "Regola Clinica Legale: accetta SOLO innesti civili [CYBER] base; rifiuta [BIO], [NECRO], [ONIRICO] e [COSMICO]."
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_actions_box.add_child(note)

		GameEnums.HubLocationRole.CLINIC_ILLEGAL:
			_add_action_button("APRI TAVOLO CHIRURGICO CLANDESTINO (Tutte le 6 Tipologie)", func() -> void:
				if surgical_table != null:
					surgical_table.open_table()
			)
			_add_action_button("ASPORTAZIONE RADICALE CICATRICE DI SOGLIA (25 Oboli, -18 HP, +10 Stress)", func() -> void:
				var r: Dictionary = HubEconomyManager.use_illegal_clinic_scar_excision()
				_append_log(String(r.get("message", r.get("reason", ""))))
				refresh_all()
			)

		GameEnums.HubLocationRole.LEGAL_EXPERIENCE:
			var pct: int = int(round(HubEconomyManager.get_legal_experience_chance(loc.location_id) * 100.0))
			_add_action_button("PARTECIPA (%s Oboli, 0%% rischi, Prob. Ricordo: %d%%)" % [_format_obols(loc.obol_cost), pct], func() -> void:
				var r: Dictionary = HubEconomyManager.perform_legal_experience(loc.location_id)
				if not bool(r.get("ok", false)):
					_append_log("Impossibile: %s" % String(r.get("reason", "")))
				else:
					var msg: String = "Esperienza legale conclusa: +1 Ricordo Operativo!" if bool(r.get("memory_generated", false)) else "Esperienza piacevole ma troppo debole: nessun Ricordo Operativo generato (Assuefazione)."
					_append_log(msg)
				refresh_all()
			)

		GameEnums.HubLocationRole.SIN_GREED:
			_add_action_button("SIEDITI ALLA ROULETTE EUROPEA (0–36)", func() -> void:
				if roulette_overlay != null:
					roulette_overlay.visible = true
					roulette_overlay.refresh_ui()
			)

		GameEnums.HubLocationRole.SIN_WRATH:
			for cfg: Dictionary in fight_pit_manager.get_fighter_roster():
				var t: int = int(cfg["tier"])
				var fee: int = int(cfg["entry_fee"])
				var prize: int = int(cfg["prize_obols"])
				_add_action_button("SFIDA TIER %d: %s (Quota %s Oboli | Premio %s Oboli)" % [t, String(cfg["name"]), _format_obols(fee), _format_obols(prize)], func() -> void:
					var r: Dictionary = fight_pit_manager.enter_bout(t, _selected_pit_rule)
					if not bool(r.get("ok", false)):
						_append_log("Fossa di Ferro: %s" % String(r.get("reason", "")))
					else:
						_launch_combat(r["enemy"] as EnemyData, &"fight_pit")
				)

		GameEnums.HubLocationRole.SIN_LUST, GameEnums.HubLocationRole.SIN_ENVY, GameEnums.HubLocationRole.SIN_GLUTTONY, GameEnums.HubLocationRole.SIN_SLOTH, GameEnums.HubLocationRole.SIN_PRIDE:
			_add_action_button("ABBANDONATI AL PECCATO (%s Oboli | Alta resa Ricordo, 45–65%% RISCHI REALI)" % _format_obols(loc.obol_cost), func() -> void:
				var r: Dictionary = HubEconomyManager.perform_sin_experience(loc.location_id)
				if not bool(r.get("ok", false)):
					_append_log("Impossibile: %s" % String(r.get("reason", "")))
				else:
					var msg: String = "Ricordo Operativo inciso!" if bool(r.get("memory_generated", false)) else "Nessun ricordo inciso."
					if bool(r.get("negative_triggered", false)):
						msg += "  " + String(r.get("negative_detail", ""))
					_append_log(msg)
				refresh_all()
			)

		GameEnums.HubLocationRole.PATRON_SALON:
			_add_action_button("CORTEGGIA I PATRONI (20 Oboli -> +20 Fiducia; sblocca Mattatoio a 50)", func() -> void:
				if GameState.obols < 20:
					_append_log("Oboli insufficienti.")
					return
				GameState.spend_obols(20)
				GameState.add_aristocrat_trust(20)
				_append_log("Fiducia Aristocratica salita a %d%s." % [GameState.aristocrat_trust, " — MATTATOIO VIP SBLOCCATO!" if AbattoirAndCaptureSystem.is_vip_unlocked() else ""])
				refresh_all()
			)
			_add_action_button("PROVOCA I PATRONI (+25 Ostilità -> Sicari Catturatori a >=50)", func() -> void:
				GameState.add_aristocrat_enmity(25)
				_append_log("Ostilità Aristocratica salita a %d." % GameState.aristocrat_enmity)
				if AbattoirAndCaptureSystem.should_trigger_captor_ambush():
					var cap: EnemyData = AbattoirAndCaptureSystem.load_elite_captor()
					if cap != null:
						_append_log("I Sicari Catturatori dei Patroni ti circondano con siringhe d'etere!")
						_launch_combat(cap, &"elite_captor")
				refresh_all()
			)

		GameEnums.HubLocationRole.SECRET_ABATTOIR:
			var is_inex: bool = (GameState.extraction_band == GameEnums.ExtractionBand.NONE)
			var ex_btn: Button = _add_action_button(
				"ESTRAZIONE VIP SICURA 100%% (45 Oboli -> +3 Exo Tag Scuola)%s" % (" [BLOCCATA: INESTRATTORE]" if is_inex else ""),
				func() -> void:
					var tag: GameEnums.ResonanceTag = GameEnums.get_tag_for_school(GameState.selected_macro_school)
					var r: Dictionary = AbattoirAndCaptureSystem.perform_vip_safe_extraction(tag)
					_append_log("Estrazione VIP riuscita (+3 Exo)." if bool(r.get("ok", false)) else "Negato: %s" % String(r.get("reason", "")))
					refresh_all()
			)
			ex_btn.disabled = is_inex or not AbattoirAndCaptureSystem.is_vip_unlocked()
			_add_action_button("CAMERE DELLE ATROCITÀ (60 Oboli | 0%% danno fisico, 100%% Ricordo, +12%% Corruzione)", func() -> void:
				var r: Dictionary = AbattoirAndCaptureSystem.perform_atrocity_chamber()
				_append_log("Camera delle Atrocità completata (+1 Ricordo, +%.0f Stress di rigetto)." % float(r.get("affection_rejection_stress", 0.0)) if bool(r.get("ok", false)) else "Negato: %s" % String(r.get("reason", "")))
				refresh_all()
			)

		GameEnums.HubLocationRole.ABATTOIR_DRAIN:
			_add_action_button("SCIVOLA NELLO SCARICO DI SERVIZIO (Senso Unico -> Vicolo degli Scarti)", func() -> void:
				var r: Dictionary = AbattoirAndCaptureSystem.complete_drain_escape()
				_append_log(String(r.get("message", "")))
				refresh_all()
			)

	# --- CIVIL WAR STANCE & OBJECTIVES (PHASE 3+) ---
	if GameState.city_phase == GameEnums.CityPhase.PHASE_3_CIVIL_WAR or GameState.city_phase == GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE:
		if loc.location_id == &"slum_town_square" and GameState.civil_war_stance != GameEnums.CivilWarStance.REVOLUTIONARIES:
			_add_action_button("GUERRA CIVILE: SCHIERATI CON I RIVOLUZIONARI", func() -> void:
				CivilWarManager.set_stance(GameEnums.CivilWarStance.REVOLUTIONARIES)
				_append_log("Ti sei schierato con i Rivoluzionari dei Bassifondi.")
				refresh_all()
			)
		elif loc.location_id == &"up_patrons_salon" and GameState.civil_war_stance != GameEnums.CivilWarStance.ARISTOCRATS:
			_add_action_button("GUERRA CIVILE: SCHIERATI CON GLI ARISTOCRATICI", func() -> void:
				CivilWarManager.set_stance(GameEnums.CivilWarStance.ARISTOCRATS)
				_append_log("Ti sei schierato con i Patroni del Quartiere Alto.")
				refresh_all()
			)
		for obj_id: StringName in CivilWarManager.WAR_OBJECTIVES.keys():
			var ocfg: Dictionary = CivilWarManager.WAR_OBJECTIVES[obj_id] as Dictionary
			if ocfg["location_id"] == loc.location_id and not GameState.war_objectives_completed.has(String(obj_id)):
				var oid_copy: StringName = obj_id
				_add_action_button("OBIETTIVO GUERRA [%s]: Consegna ai RIVOLUZIONARI" % String(ocfg["name"]), func() -> void:
					CivilWarManager.complete_war_objective(oid_copy, false)
					_append_log("Obiettivo completato a favore dei Rivoluzionari (Bilancio: %+d)." % GameState.war_balance)
					refresh_all()
				)
				_add_action_button("OBIETTIVO GUERRA [%s]: Consegna agli ARISTOCRATICI" % String(ocfg["name"]), func() -> void:
					CivilWarManager.complete_war_objective(oid_copy, true)
					_append_log("Obiettivo completato a favore degli Aristocratici (Bilancio: %+d)." % GameState.war_balance)
					refresh_all()
				)

	# --- ROAMING BLACK POPE ACTIONS ---
	if PapaNeroRoamer.is_present_at(loc.location_id):
		var pn_hdr: Label = Label.new()
		pn_hdr.text = "— IL PAPA NERO (ITINERANTE) —"
		pn_hdr.add_theme_color_override("font_color", Color(0.76, 0.56, 0.92, 1.0))
		_actions_box.add_child(pn_hdr)
		if not GameState.is_kinesis_awakened:
			_add_action_button("PAPA NERO: Risveglia la tua Macro-Scuola Cinetica", func() -> void:
				GameState.awaken_kinesis()
				_append_log("Il Papa Nero spezza il sigillo sinaptico: la tua Cinesi è risvegliata.")
				refresh_all()
			)
		elif not GameState.unlocked_kinesis.is_empty():
			var kin: KinesisData = GameState.unlocked_kinesis[0]
			for sp: KinesisSpellData in GameState.get_active_combat_spells_for_kinesis(kin):
				var cur_r: int = GameState.anatomy_system.get_spell_rank(sp.spell_id)
				var sid_copy: StringName = sp.spell_id
				_add_action_button("PAPA NERO: Potenzia %s [Rank %d/3 | %d AP] (20 Oboli)" % [sp.name_key, cur_r, sp.ap_cost], func() -> void:
					var r: Dictionary = PapaNeroRoamer.upgrade_spell_rank(sid_copy, 20)
					_append_log("Cinesi potenziata a Rank %d!" % int(r.get("new_rank", 1)) if bool(r.get("ok", false)) else "Potenziamento bloccato (Oboli o requisiti Lobo).")
					refresh_all()
				)


func _refresh_adjacent_nav(loc: HubLocationData) -> void:
	for c: Node in _nav_box.get_children():
		if c is CanvasItem:
			(c as CanvasItem).visible = false
		c.queue_free()

	for cid: StringName in loc.connected_location_ids:
		var dst: HubLocationData = HubEconomyManager.get_location(cid)
		if dst == null:
			continue
		if dst.is_hidden_until_discovered and not GameState.abattoir_discovered:
			continue
		var z_tag: String = ""
		if dst.zone != loc.zone:
			z_tag = " -> [%s]" % GameEnums.CityZone.keys()[dst.zone]
		var btn: Button = Button.new()
		btn.text = "%s%s" % [_format_signage(dst.name_key), z_tag]
		btn.pressed.connect(_on_travel_requested.bind(cid))
		_nav_box.add_child(btn)


func _add_action_button(txt: String, cb: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = txt
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.custom_minimum_size = Vector2(0, 34)
	btn.pressed.connect(cb)
	_actions_box.add_child(btn)
	return btn


func _on_travel_requested(target_id: StringName) -> void:
	if target_id == GameState.current_hub_location_id:
		return
	var res: Dictionary = HubEconomyManager.try_enter_location(target_id, false)
	if not bool(res.get("ok", false)):
		if bool(res.get("can_insist", false)):
			_pending_insist_target = target_id
			_append_log("Bloccato alla Dogana d'Ottone (%s). Puoi ritirarti o insistere." % String(res.get("reason", "")))
		else:
			_append_log("Impossibile raggiungere %s (%s)." % [String(target_id), String(res.get("reason", ""))])
		refresh_all()
		return

	_pending_insist_target = &""
	var loc: HubLocationData = res["location"] as HubLocationData
	_append_log("Arrivato a: %s." % loc.name_key)

	var street_ev: Dictionary = res.get("street_event", {}) as Dictionary
	if not street_ev.is_empty():
		_append_log(String(street_ev.get("message", "")))
		if (street_ev.get("type", &"") as StringName) == &"predator_ambush" and street_ev.get("enemy", null) != null:
			_launch_combat(street_ev["enemy"] as EnemyData, &"slum_predator")
		elif (street_ev.get("type", &"") as StringName) == &"npc_extraction_scavenge":
			GameState.add_obols(int(street_ev.get("obols_found", 8)))
	refresh_all()


func _on_debug_phase_selected(phase: GameEnums.CityPhase) -> void:
	CivilWarManager.advance_to_phase(phase)
	_append_log("Città aggiornata a: %s." % _phase_name(phase))
	if phase == GameEnums.CityPhase.PHASE_4_SEAMS_COLLAPSE:
		_append_log("ESITO GUERRA CIVILE: %s" % CivilWarManager.get_outcome_summary(GameState.civil_war_outcome))
	refresh_all()


func _launch_combat(enemy: EnemyData, context: StringName) -> void:
	if combat_overlay == null or enemy == null:
		return
	_active_combat_context = context
	combat_overlay.visible = true
	combat_overlay.start_encounter(enemy)


func _on_combat_finished(final_state: CombatManager.CombatState) -> void:
	if combat_overlay != null:
		combat_overlay.visible = false
	var ctx: StringName = _active_combat_context
	_active_combat_context = &""

	if ctx == &"fight_pit":
		var r: Dictionary = fight_pit_manager.resolve_bout_result(final_state)
		_append_log("Fossa di Ferro conclusa: +%d Oboli." % int(r.get("payout_obols", 0)) if bool(r.get("won", false)) else "Sconfitto nella Fossa di Ferro.")
	elif ctx == &"elite_captor" and (final_state == CombatManager.CombatState.CAPTURED or final_state == CombatManager.CombatState.DEFEAT):
		AbattoirAndCaptureSystem.trigger_non_lethal_capture()
		_append_log("Catturato dai Sicari dei Patroni! Risveglio nell'Ala Detenzione del Mattatoio...")
		if escape_overlay != null:
			escape_overlay.visible = true
			escape_overlay.start_escape_sequence()
	elif ctx == &"white_guard" and final_state == CombatManager.CombatState.VICTORY:
		GameState.set_hub_location(GameEnums.CityZone.UPPER_QUARTER, &"up_high_customs_plaza")
		_append_log("Guardia Bianca abbattuta: hai forzato l'ingresso nel Quartiere Alto.")
	refresh_all()


func _append_log(msg: String) -> void:
	if _log_label == null or msg.is_empty():
		return
	_log_label.append_text("• %s\n" % msg)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_status_menu") and status_menu != null:
		if not (combat_overlay != null and combat_overlay.visible) and not (roulette_overlay != null and roulette_overlay.visible):
			get_viewport().set_input_as_handled()
			if status_menu.visible:
				status_menu.close_menu()
			else:
				status_menu.open_menu()
