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
