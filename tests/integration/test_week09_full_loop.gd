extends GutTest

## End-to-End Week 09 Full Loop Integration Test (Milestone 3):
## Simulates BOTH Option A (Grafted) and Option B (0-Graft Pure Human Run) through:
## 1. Direct Clinical Intake (character_creation.tscn)
## 2. Pre-Awakening Prologue (Kinesis strictly blocked)
## 3. Trigger awaken_kinesis()
## 4. Live Dynamic Operational Memory Unlock (Lore Ledger + Strong Experience)
## 5. Exploration + Reactive WorldInteractable (world_tags)
## 6. Combat + Operational Memory Sacrifice ("???") + Forced Tuning + Surgical Excision Harvest
## 7. Surgical Table Installation + Live U-Curve Preview + Lobe/Spell Rank Upgrade
## 8. Save & Load JSON v2 round-trip integrity

const CHAR_CREATION_SCENE: String = "res://scenes/ui/character_creation.tscn"
const SANDBOX_SCENE: String = "res://scenes/vertical_slice/vs_week09_sandbox.tscn"
const TEST_SAVE_ROOT: String = "user://test_w09_full_loop/"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()
	MetaSaveManager.set_storage_root(TEST_SAVE_ROOT)
	MetaSaveManager.reset_runtime_exploration_tracking()
	MetaSaveManager.reset_telemetry_for_tests()


func after_each() -> void:
	_cleanup_save_dir()
	MetaSaveManager.set_storage_root(MetaSaveManager.DEFAULT_STORAGE_ROOT)
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func _cleanup_save_dir() -> void:
	var root_abs: String = ProjectSettings.globalize_path(TEST_SAVE_ROOT)
	var saves_abs: String = root_abs.path_join("saves")
	for dir_path: String in [saves_abs, root_abs]:
		var d: DirAccess = DirAccess.open(dir_path)
		if d == null:
			continue
		d.list_dir_begin()
		var fname: String = d.get_next()
		while not fname.is_empty():
			if not d.current_is_dir():
				DirAccess.remove_absolute(dir_path.path_join(fname))
			fname = d.get_next()
		d.list_dir_end()
		DirAccess.remove_absolute(dir_path)


func test_week09_full_loop_pure_human_and_option_a_end_to_end() -> void:
	for use_opt_a: bool in [false, true]:
		GameState.reset_state()
		MindViceManager.reset_for_new_run()

		# 1. Character Creation (Druid + Biokinesis)
		var cc_packed: PackedScene = ResourceLoader.load(CHAR_CREATION_SCENE) as PackedScene
		var cc: CharacterCreationUI = cc_packed.instantiate() as CharacterCreationUI
		add_child_autofree(cc)
		assert_true(cc.select_origin_by_id(&"origin_druid"))
		cc.select_macro_school(GameEnums.MacroKinesisSchool.BIOKINESIS)
		cc.select_kit_option(use_opt_a, 0)
		var intake: Dictionary = cc.confirm_selection()
		assert_true(bool(intake["ok"]))
		assert_false(GameState.is_kinesis_awakened, "Kinesis must start sealed in prologue.")
		assert_eq(GameState.anatomy_system.get_installed_graft_count(), 1 if use_opt_a else 0)

		# 2. Launch Sandbox & verify Pre-Awakening blocks WorldInteractable Kinesis
		var sb_packed: PackedScene = ResourceLoader.load(SANDBOX_SCENE) as PackedScene
		var sb: Week09Sandbox = sb_packed.instantiate() as Week09Sandbox
		add_child_autofree(sb)
		assert_eq(sb.interactables.size(), 4, "Sandbox must mount all 4 reactive WorldInteractables.")
		assert_not_null(sb.enemy_rat, "Sandbox must load real SSOT enemy_rat.tres.")
		assert_not_null(sb.enemy_guard, "Sandbox must load real SSOT enemy_guard.tres.")

		var pre_wi: Dictionary = sb.trigger_world_interactable_with_active_kinesis(sb.interactables[0])
		assert_false(bool(pre_wi["ok"]), "WorldInteractable Kinesis must fail before Awakening.")

		# 3. Trigger Awakening -> unlock Kinesis
		assert_true(GameState.awaken_kinesis())
		assert_true(GameState.is_kinesis_awakened)

		# 4. Dynamic Operational Memory Discovery (Unseen Lore + Strong Experience)
		var lore_res: Dictionary = sb.lore_interactable.interact()
		assert_true(bool(lore_res["executed"]))
		assert_true(bool(lore_res["unlocked_lore_memory"]))
		assert_true(MemoryChainManager.register_strong_experience(&"sandbox_trial", "Prova Clinica Superata"))
		assert_eq(MemoryChainManager.get_intact_operational_count(), 32)

		# 5. Reactive WorldInteractable via Biokinesis suture_flesh world_tag
		var post_wi: Dictionary = sb.trigger_world_interactable_with_active_kinesis(sb.interactables[0])
		assert_true(bool(post_wi["ok"]), "Awakened Biokinesis must resolve organic membrane via suture_flesh.")
		assert_eq(post_wi["matched_tag"], &"suture_flesh")

		# 6. Combat with real SSOT enemy_rat.tres + Operational Memory Sacrifice ("???") + Forced Tuning + Excision
		GameState.add_exo_memory(GameEnums.ResonanceTag.AFFECTION, 3)
		var cm: CombatManager = CombatManager.new()
		add_child_autofree(cm)
		cm.rng.seed = 99
		cm.start_combat(sb.enemy_rat)

		var kin: KinesisData = GameState.unlocked_kinesis[0]
		var blood_lance: KinesisSpellData = kin.spells[0]
		assert_true(cm.perform_kinesis_spell(kin, blood_lance, GameEnums.AnatomicalSlot.TORSO, [&"op_combat_odds"]))
		assert_true(MemoryChainManager.is_domain_forgotten(&"combat_odds"), "Burning op_combat_odds must mask combat odds to ???.")
		assert_eq(cm.get_observed_accuracy_label(GameEnums.AnatomicalSlot.TORSO, 0.85, false), "???%")

		# Incapacitate and perform Forced Tuning + Finish Off -> Surgical Excision harvests clean graft!
		cm.part_hp[GameEnums.AnatomicalSlot.LEFT_ARM] = 0
		cm.get_part(GameEnums.AnatomicalSlot.LEFT_ARM).is_destroyed = true
		cm.part_hp[GameEnums.AnatomicalSlot.RIGHT_ARM] = 0
		cm.get_part(GameEnums.AnatomicalSlot.RIGHT_ARM).is_destroyed = true
		cm.state = CombatManager.CombatState.ENEMY_INCAPACITATED

		assert_true(cm.perform_extract(ExtractionSystem.ExtractionMode.FORCED_TUNING))
		assert_false(cm.is_enemy_brain_intact(), "Forced Tuning must destroy enemy brain.")
		assert_true(cm.perform_finish_off())
		assert_eq(cm.state, CombatManager.CombatState.VICTORY)
		assert_gt(GameState.inventory_system.harvested_grafts.size(), 0, "Surgical Excision must harvest intact grafts.")

		# 7. Surgical Table UI: preview & install harvested graft + verify StatusMenu Read-Only U-Curve
		GameState.add_obols(50)
		sb.surgical_table.open_table()
		var harvested_id: StringName = GameState.inventory_system.harvested_grafts[0]
		var graft_res: BodyModificationData = ResourceLoader.load("res://data/grafts/%s.tres" % String(harvested_id)) as BodyModificationData
		assert_not_null(graft_res)
		var preview: Dictionary = sb.surgical_table.preview_graft_installation(graft_res, false)
		assert_true(preview.has("projected_zone"))
		assert_true(sb.surgical_table.install_selected_graft(graft_res, false, GameEnums.AnatomicalSlot.TORSO, true))
		sb.surgical_table.close_table()

		sb.status_menu.open_menu()
		assert_false(sb.status_menu.has_any_upgrade_button_in_anatomy(), "StatusMenu Anatomy tab must remain strictly Read-Only.")
		sb.status_menu.close_menu()

		# 8. Save & Load JSON v2 round-trip
		assert_true(MetaSaveManager.save_game(1, Vector2(32.0, 48.0), SANDBOX_SCENE))
		var saved_graft_count: int = GameState.anatomy_system.get_installed_graft_count()
		GameState.reset_state()
		MindViceManager.reset_for_new_run()
		var loaded: Dictionary = MetaSaveManager.load_game(1)
		assert_eq(int(loaded.get("version", 0)), 2)
		assert_true(GameState.is_kinesis_awakened)
		assert_true(MemoryChainManager.is_domain_forgotten(&"combat_odds"))
		assert_eq(GameState.anatomy_system.get_installed_graft_count(), saved_graft_count)


func test_all_six_macro_schools_propagate_from_character_creation_to_sandbox_and_combat_scene() -> void:
	const COMBAT_SCENE_PATH: String = "res://scenes/combat/combat_scene.tscn"
	var expected_base_spells: Dictionary = {
		GameEnums.MacroKinesisSchool.BIOKINESIS: ["Lancia Ematica", "Lussazione", "Sifone Viscerale"],
		GameEnums.MacroKinesisSchool.ATMOKINESIS: ["Impulso Termico", "Onda Barometrica", "Velo Pressurizzato"],
		GameEnums.MacroKinesisSchool.SPACEKINESIS: ["Strappo Vettoriale", "Piano Monomolecolare", "Morsa Gravitazionale"],
		GameEnums.MacroKinesisSchool.CHRONOKINESIS: ["Senescenza", "Stasi Locale", "Frazione di Secondo"],
		GameEnums.MacroKinesisSchool.MATERIOKINESIS: ["Filo di Sutura", "Lacerazione Vitrea", "Tempra d'Ottone"],
		GameEnums.MacroKinesisSchool.VOIDKINESIS: ["Taglio Silente", "Amnesia Motoria", "Sguardo del Vuoto"],
	}
	var expected_druid_path_spell: Dictionary = {
		GameEnums.MacroKinesisSchool.BIOKINESIS: "Spore Sedative",
		GameEnums.MacroKinesisSchool.ATMOKINESIS: "Viscosità Abissale",
		GameEnums.MacroKinesisSchool.SPACEKINESIS: "Tremore Tellurico",
		GameEnums.MacroKinesisSchool.CHRONOKINESIS: "Torpore Invernale",
		GameEnums.MacroKinesisSchool.MATERIOKINESIS: "Morsura Corrosiva",
		GameEnums.MacroKinesisSchool.VOIDKINESIS: "Fame Primordiale",
	}

	var cc_packed: PackedScene = ResourceLoader.load(CHAR_CREATION_SCENE) as PackedScene
	var sb_packed: PackedScene = ResourceLoader.load(SANDBOX_SCENE) as PackedScene
	var cs_packed: PackedScene = ResourceLoader.load(COMBAT_SCENE_PATH) as PackedScene

	for school_key: Variant in expected_base_spells.keys():
		var school: GameEnums.MacroKinesisSchool = school_key as GameEnums.MacroKinesisSchool
		GameState.reset_state()
		MindViceManager.reset_for_new_run()

		# 1. Character Creation selects Druid + target Macro-School
		var cc: CharacterCreationUI = cc_packed.instantiate() as CharacterCreationUI
		add_child_autofree(cc)
		assert_true(cc.select_origin_by_id(&"origin_druid"))
		cc.select_macro_school(school)
		cc.select_kit_option(false, 0)
		var intake: Dictionary = cc.confirm_selection()
		assert_true(bool(intake["ok"]))
		assert_eq(GameState.selected_macro_school, school)

		# 2. Launch Sandbox -> MUST NOT overwrite GameState's chosen Macro-School!
		var sb: Week09Sandbox = sb_packed.instantiate() as Week09Sandbox
		add_child_autofree(sb)
		assert_eq(GameState.selected_macro_school, school, "Sandbox must preserve chosen Macro-School from Clinical Intake.")
		assert_true(GameState.awaken_kinesis())

		# 3. Launch CombatScene -> MUST expose exact 3 authentic Base Spells + matching Druid Path Spell
		var cs: CombatScene = cs_packed.instantiate() as CombatScene
		add_child_autofree(cs)
		cs.start_encounter(sb.enemy_rat)

		var displayed_names: Array[String] = cs.get_displayed_kinesis_spell_names()
		assert_eq(displayed_names.size(), 4, "CombatScene must expose 3 Base + 1 Extraction Path Spell for %s." % GameEnums.MacroKinesisSchool.keys()[school])
		for expected_name: String in (expected_base_spells[school] as Array):
			assert_true(expected_name in displayed_names, "Missing base spell '%s' for school %s (got %s)." % [expected_name, GameEnums.MacroKinesisSchool.keys()[school], str(displayed_names)])
		var path_name: String = String(expected_druid_path_spell[school])
		assert_true(path_name in displayed_names, "Missing Druid path spell '%s' for school %s (got %s)." % [path_name, GameEnums.MacroKinesisSchool.keys()[school], str(displayed_names)])
		if school != GameEnums.MacroKinesisSchool.BIOKINESIS:
			assert_false("Lancia Ematica" in displayed_names, "Biokinesis spell must NOT leak into %s." % GameEnums.MacroKinesisSchool.keys()[school])

		# Free per-iteration UI nodes cleanly before next loop
		cs.queue_free()
		sb.queue_free()
		cc.queue_free()


func test_combat_scene_sacrifice_picker_scroll_container_and_multi_select() -> void:
	const COMBAT_SCENE_PATH: String = "res://scenes/combat/combat_scene.tscn"
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_telepath.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.SPACEKINESIS, false)
	GameState.awaken_kinesis()

	var rat: EnemyData = ResourceLoader.load("res://data/enemies/ssot/enemy_rat.tres") as EnemyData
	assert_not_null(rat, "SSOT enemy_rat.tres must load cleanly.")
	var cs_packed: PackedScene = ResourceLoader.load(COMBAT_SCENE_PATH) as PackedScene
	var cs: CombatScene = cs_packed.instantiate() as CombatScene
	add_child_autofree(cs)
	cs.start_encounter(rat)

	# 1. Verify ScrollContainer structure & scrolling flags
	var scroll: ScrollContainer = cs.get_sub_scroll_container()
	assert_not_null(scroll, "SubMenuPanel must contain a valid SubScroll ScrollContainer.")
	assert_true(scroll.follow_focus, "SubScroll must enable follow_focus for keyboard/gamepad navigation.")
	assert_eq(scroll.horizontal_scroll_mode, ScrollContainer.SCROLL_MODE_DISABLED)
	assert_eq(scroll.vertical_scroll_mode, ScrollContainer.SCROLL_MODE_SHOW_ALWAYS)

	# 2. Open sacrifice picker for a 1 AP Spacekinesis spell with 0 Exo -> requires 2 Operational Memories!
	var kin: KinesisData = GameState.unlocked_kinesis[0]
	var sp: KinesisSpellData = kin.spells[0]
	cs._open_operational_sacrifice_picker(kin, sp)

	var items_list: VBoxContainer = scroll.get_node("SubItemsList") as VBoxContainer
	assert_not_null(items_list)
	var intact_total: int = MemoryChainManager.get_intact_operational_count()
	assert_gte(intact_total, 30, "Must have at least 30 intact Operational Memories.")
	var visible_items: int = 0
	for child: Node in items_list.get_children():
		if child is CanvasItem and (child as CanvasItem).visible:
			visible_items += 1
	assert_eq(visible_items, intact_total, "Sacrifice picker MUST list ALL intact Operational Memories without truncation.")

	# 3. Verify multi-select requires 2 selections before enabling CONFERMA SACRIFICIO
	var footer: HBoxContainer = cs.get_node("SubMenuPanel/SubVBox/SubFooterRow") as HBoxContainer
	var confirm_btn: Button = footer.get_child(footer.get_child_count() - 1) as Button
	assert_true(confirm_btn.disabled, "Confirm button must be disabled at 0/2 selected.")

	cs._on_toggle_sacrifice_memory(&"op_enemy_rat", 2)
	confirm_btn = footer.get_child(footer.get_child_count() - 1) as Button
	assert_true(confirm_btn.disabled, "Confirm button must remain disabled at 1/2 selected.")

	cs._on_toggle_sacrifice_memory(&"op_enemy_hound", 2)
	confirm_btn = footer.get_child(footer.get_child_count() - 1) as Button
	assert_false(confirm_btn.disabled, "Confirm button must enable once 2/2 memories are selected.")

	# 4. With matching Exo >= 1: picker exposes IBRIDO vs SOLO MIEI mode buttons & defaults to Hybrid (1 Op)
	GameState.add_exo_memory(GameEnums.ResonanceTag.SPACE, 1)
	cs._open_operational_sacrifice_picker(kin, sp)
	var has_hybrid_btn: bool = false
	var has_pure_btn: bool = false
	for child: Node in footer.get_children():
		if child is Button and (child as Button).visible:
			var btxt: String = (child as Button).text
			if btxt.begins_with("IBRIDO"):
				has_hybrid_btn = true
			elif btxt.begins_with("SOLO MIEI"):
				has_pure_btn = true
	assert_true(has_hybrid_btn, "Footer must expose IBRIDO payment mode button when matching Exo >= 1.")
	assert_true(has_pure_btn, "Footer must expose SOLO MIEI payment mode button when matching Exo >= 1.")
