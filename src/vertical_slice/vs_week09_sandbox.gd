class_name Week09Sandbox
extends Node2D

## Integrated Week 09 Playtest Sandbox (1280x720 gothic-clinical — Milestone 3).
## Hosts all 6 interactive verification stations in one room:
## 1. Awaken Kinesis Trigger (Prologue Physical-Only -> Awakened Kinesis)
## 2. Surgical Table (opens SurgicalTableUI)
## 3. Mnemonic Etcher (Save/Load JSON v2 slot 1)
## 4. 2 Real SSOT Enemies (enemy_rat.tres & enemy_guard.tres)
## 5. 1 Unseen Lore Ledger (live Operational Memory unlock)
## 6. 4 Reactive WorldInteractables (suture_flesh, power_circuit, cut_metal, reveal_void)

const ENEMY_RAT_PATH: String = "res://data/enemies/ssot/enemy_rat.tres"
const ENEMY_GUARD_PATH: String = "res://data/enemies/ssot/enemy_guard.tres"
const INTERACTABLE_PATHS: Array[String] = [
	"res://data/interactables/ssot/int_bio_01_organic_membrane.tres",
	"res://data/interactables/ssot/int_atmo_01_power_panel.tres",
	"res://data/interactables/ssot/int_space_02_steel_chains.tres",
	"res://data/interactables/ssot/int_void_01_invisible_threshold.tres",
]
const COMBAT_SCENE_PATH: String = "res://scenes/combat/combat_scene.tscn"
const STATUS_MENU_PATH: String = "res://scenes/ui/status_menu.tscn"
const SURGICAL_TABLE_PATH: String = "res://scenes/ui/surgical_table_ui.tscn"
const CHARACTER_CREATION_PATH: String = "res://scenes/ui/character_creation.tscn"

var status_menu: StatusMenu = null
var surgical_table: SurgicalTableUI = null
var combat_overlay: CombatScene = null
var interactables: Array[WorldInteractable] = []
var lore_interactable: WorldInteractable = null
var enemy_rat: EnemyData = null
var enemy_guard: EnemyData = null

var _hud_layer: CanvasLayer = null
var _status_banner: Label = null
var _log_label: RichTextLabel = null
var _awaken_btn: Button = null


func _ready() -> void:
	# If launched directly without going through character_creation.tscn, seed a valid Pure Human Druid intake
	if not bool(GameState.get_narrative_flag(&"clinical_intake_completed", false)):
		var fallback_origin: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
		if fallback_origin != null:
			GameState.initialize_from_clinical_intake(fallback_origin, GameEnums.MacroKinesisSchool.BIOKINESIS, false)

	_load_ssot_assets()
	_build_world_nodes()
	_build_sandbox_hud()
	_refresh_sandbox_ui()


func _load_ssot_assets() -> void:
	enemy_rat = ResourceLoader.load(ENEMY_RAT_PATH) as EnemyData
	enemy_guard = ResourceLoader.load(ENEMY_GUARD_PATH) as EnemyData


func _build_world_nodes() -> void:
	# 1. Lore Discovery Interactable (unseen ledger -> unlocks new Operational Memory live!)
	var lore_data: InteractableData = InteractableData.new()
	lore_data.interactable_id = &"lore_sandbox_clinical_ledger"
	lore_data.title_key = "Referto Clinico Inedito #W09"
	lore_data.inspect_text_key = "Annotazioni cifrate sul protocollo di Escissione e sui limiti del Falso Vuoto."
	lore_data.outcome_type = GameEnums.InteractionOutcomeType.GOOD_MAJOR
	lore_data.one_shot = true

	lore_interactable = WorldInteractable.new()
	lore_interactable.name = "LoreLedgerInteractable"
	lore_interactable.data = lore_data
	add_child(lore_interactable)

	# 2. 4 Reactive SSOT WorldInteractables (world_tags)
	interactables.clear()
	for idx: int in range(INTERACTABLE_PATHS.size()):
		var res: InteractableData = ResourceLoader.load(INTERACTABLE_PATHS[idx]) as InteractableData
		if res == null:
			continue
		var wi: WorldInteractable = WorldInteractable.new()
		wi.name = "ReactiveInteractable_%d" % idx
		wi.data = res.duplicate(true) as InteractableData
		add_child(wi)
		interactables.append(wi)


func _build_sandbox_hud() -> void:
	_hud_layer = CanvasLayer.new()
	add_child(_hud_layer)

	var bg: ColorRect = ColorRect.new()
	bg.color = Color(0.05, 0.048, 0.058, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_layer.add_child(bg)

	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	_hud_layer.add_child(margin)

	var root_v: VBoxContainer = VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	margin.add_child(root_v)

	var header: Label = Label.new()
	header.text = "SANDBOX PLAYTEST — SETTIMANA 09 (PHASE 2.5 SSOT)"
	header.add_theme_font_size_override("font_size", 22)
	header.add_theme_color_override("font_color", Color(0.84, 0.72, 0.46, 1.0))
	root_v.add_child(header)

	_status_banner = Label.new()
	_status_banner.add_theme_font_size_override("font_size", 14)
	_status_banner.add_theme_color_override("font_color", Color(0.82, 0.86, 0.82, 1.0))
	root_v.add_child(_status_banner)

	# Interactive Stations Grid
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	root_v.add_child(grid)

	# Station 1: Awaken Kinesis
	_awaken_btn = _add_station_btn(grid, "1. RISVEGLIA CINESI (Prologo -> Risveglio)", _on_awaken_pressed)
	# Station 2: Surgical Table
	_add_station_btn(grid, "2. TAVOLO CHIRURGICO (Innesti / Lobi / Rank)", _on_open_surgical_table)
	# Station 3: Status Menu (Anatomy + U-Curve + Memories)
	_add_station_btn(grid, "3. MENU STATO [TAB] (Anatomia & Memorie)", _on_open_status_menu)
	# Station 4: Mnemonic Etcher Save / Load JSON v2
	_add_station_btn(grid, "4A. INCISORE MNEMONICO — SALVA (JSON v2)", _on_save_pressed)
	_add_station_btn(grid, "4B. INCISORE MNEMONICO — CARICA (JSON v2)", _on_load_pressed)
	# Station 5: Unseen Lore Ledger
	_add_station_btn(grid, "5. LEGGI REFERTO INEDITO (+1 Ricordo Op.)", _on_read_lore_pressed)
	# Station 6: 2 Real SSOT Enemies
	_add_station_btn(grid, "6A. COMBATTI: Ratto del Condotto (.tres)", func() -> void: launch_combat(enemy_rat))
	_add_station_btn(grid, "6B. COMBATTI: Guardia de La Tela (.tres)", func() -> void: launch_combat(enemy_guard))
	_add_station_btn(grid, "CARTELLA CLINICA (Nuova Build)", _on_back_to_creation)

	# 4 Reactive WorldInteractables Row
	var wi_row: HBoxContainer = HBoxContainer.new()
	wi_row.add_theme_constant_override("separation", 10)
	root_v.add_child(wi_row)
	for wi: WorldInteractable in interactables:
		var w_ref: WorldInteractable = wi
		var btn: Button = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 44)
		btn.text = "CINESI MAPPA: %s" % wi.data.title_key
		btn.pressed.connect(func() -> void: trigger_world_interactable_with_active_kinesis(w_ref))
		wi_row.add_child(btn)

	# Live Event Log
	var log_panel: PanelContainer = PanelContainer.new()
	log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(log_panel)
	_log_label = RichTextLabel.new()
	_log_label.bbcode_enabled = true
	_log_label.scroll_following = true
	_log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_panel.add_child(_log_label)

	# Mount StatusMenu & SurgicalTableUI overlays
	var sm_packed: PackedScene = ResourceLoader.load(STATUS_MENU_PATH) as PackedScene
	if sm_packed != null:
		status_menu = sm_packed.instantiate() as StatusMenu
		_hud_layer.add_child(status_menu)

	var st_packed: PackedScene = ResourceLoader.load(SURGICAL_TABLE_PATH) as PackedScene
	if st_packed != null:
		surgical_table = st_packed.instantiate() as SurgicalTableUI
		surgical_table.table_closed.connect(_refresh_sandbox_ui)
		_hud_layer.add_child(surgical_table)


func _add_station_btn(parent: Node, label: String, callback: Callable) -> Button:
	var btn: Button = Button.new()
	btn.text = label
	btn.custom_minimum_size = Vector2(0, 44)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn


func _append_log(msg: String) -> void:
	if _log_label != null:
		_log_label.append_text("• %s\n" % msg)


func _refresh_sandbox_ui() -> void:
	if _status_banner == null:
		return
	var orig_name: String = GameState.origin_data.name_key if GameState.origin_data != null else "Nessuna Origine"
	var school_name: String = GameEnums.get_school_display_name(GameState.selected_macro_school)
	var awk_txt: String = "RISVEGLIATA" if GameState.is_kinesis_awakened else "SIGILLATA (Prologo Fisico)"
	var grafts_cnt: int = GameState.anatomy_system.get_installed_graft_count() if GameState.anatomy_system != null else 0
	var op_cnt: int = MemoryChainManager.get_intact_operational_count() if MemoryChainManager != null else 0
	var u_zone: String = String(GameState.anatomy_system.evaluate_graft_u_curve(GameState.extraction_band)["zone"])
	_status_banner.text = "%s | %s [%s] | HP %d/%d | Oboli: %d | Innesti: %d (%s) | Ricordi Op.: %d" % [
		orig_name, school_name, awk_txt, GameState.player_hp, GameState.player_max_hp,
		GameState.obols, grafts_cnt, u_zone, op_cnt,
	]
	if _awaken_btn != null:
		_awaken_btn.disabled = GameState.is_kinesis_awakened
		_awaken_btn.text = "1. CINESI RISVEGLIATA [OK]" if GameState.is_kinesis_awakened else "1. RISVEGLIA CINESI (Prologo -> Risveglio)"


func _on_awaken_pressed() -> void:
	if GameState.awaken_kinesis():
		_append_log("[color=#d6b875]RISVEGLIO COMPLETATO:[/color] La tua Macro-Scuola (%s) è ora attiva in combattimento e in mappa." % GameEnums.get_school_display_name(GameState.selected_macro_school))
	_refresh_sandbox_ui()


func _on_open_surgical_table() -> void:
	if surgical_table != null:
		surgical_table.open_table()


func _on_open_status_menu() -> void:
	if status_menu != null:
		status_menu.open_menu()


func _on_save_pressed() -> void:
	var ok: bool = MetaSaveManager.save_game(1, Vector2.ZERO, "res://scenes/vertical_slice/vs_week09_sandbox.tscn")
	_append_log("Incisore Mnemonico: Salvataggio JSON v2 %s." % ("riuscito" if ok else "fallito"))
	_refresh_sandbox_ui()


func _on_load_pressed() -> void:
	var data: Dictionary = MetaSaveManager.load_game(1)
	_append_log("Incisore Mnemonico: Caricamento JSON v2 %s." % ("riuscito" if not data.is_empty() else "vuoto"))
	_refresh_sandbox_ui()


func _on_read_lore_pressed() -> void:
	if lore_interactable == null:
		return
	var res: Dictionary = lore_interactable.interact()
	_append_log("Referto Inedito: %s (Nuovo Ricordo Operativo: %s)" % [String(res["text"]), str(res.get("unlocked_lore_memory", false))])
	_refresh_sandbox_ui()


func trigger_world_interactable_with_active_kinesis(wi: WorldInteractable) -> Dictionary:
	if wi == null or GameState.unlocked_kinesis.is_empty():
		return { "ok": false, "reason": "NO_KINESIS" }
	var kin: KinesisData = GameState.unlocked_kinesis[0]
	var last_res: Dictionary = { "ok": false, "reason": "NO_MATCHING_WORLD_TAG" }
	for sp: KinesisSpellData in GameState.get_active_combat_spells_for_kinesis(kin):
		var rank: int = GameState.anatomy_system.get_spell_rank(sp.spell_id)
		var res: Dictionary = wi.try_apply_kinesis_spell(sp, rank)
		if bool(res.get("ok", false)):
			_append_log("WorldInteractable [%s] risolto con %s (%s): %s" % [wi.data.title_key, sp.name_key, String(res["matched_tag"]), String(res["text"])])
			_refresh_sandbox_ui()
			return res
		last_res = res
	_append_log("WorldInteractable [%s]: %s" % [wi.data.title_key, String(last_res.get("reason", "BLOCKED"))])
	_refresh_sandbox_ui()
	return last_res


func launch_combat(enemy: EnemyData) -> void:
	if enemy == null:
		return
	if combat_overlay != null:
		combat_overlay.queue_free()
		combat_overlay = null
	var packed: PackedScene = ResourceLoader.load(COMBAT_SCENE_PATH) as PackedScene
	if packed == null:
		return
	combat_overlay = packed.instantiate() as CombatScene
	combat_overlay.auto_start_demo = false
	_hud_layer.add_child(combat_overlay)
	combat_overlay.start_encounter(enemy)
	combat_overlay.combat_manager.combat_ended.connect(func(final_state: CombatManager.CombatState) -> void:
		_append_log("Scontro concluso (%d) — Oboli: %d, Innesti lootati: %d" % [
			int(final_state), GameState.obols, GameState.inventory_system.harvested_grafts.size()
		])
		if combat_overlay != null:
			combat_overlay.queue_free()
			combat_overlay = null
		_refresh_sandbox_ui()
	)


func _on_back_to_creation() -> void:
	get_tree().change_scene_to_file(CHARACTER_CREATION_PATH)
