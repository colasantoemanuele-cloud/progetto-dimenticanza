extends GutTest

## Exhaustive unit tests for Direct Clinical Intake (character_creation.tscn & 5 Origin .tres):
## Validates ALL 5 Origins x 2 Kit Options (Option A Graft vs Option B 0-Graft Tool) x 6 Macro-Schools = 60 runs!

const CHARACTER_CREATION_SCENE: String = "res://scenes/ui/character_creation.tscn"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func test_all_5_origin_tres_files_load_cleanly_without_questionnaire() -> void:
	var expected_ids: Array[StringName] = [
		&"origin_necromancer",
		&"origin_oneirophage",
		&"origin_telepath",
		&"origin_druid",
		&"origin_inextractor",
	]
	for i: int in range(CharacterCreationUI.ORIGIN_PATHS.size()):
		var path: String = CharacterCreationUI.ORIGIN_PATHS[i]
		assert_true(ResourceLoader.exists(path), "Origin resource must exist: %s" % path)
		var orig: OriginData = ResourceLoader.load(path) as OriginData
		assert_not_null(orig, "Origin must load as OriginData: %s" % path)
		assert_eq(orig.origin_id, expected_ids[i])
		assert_false(orig.starter_weapon_id.is_empty())
		assert_gt(orig.option_a_graft_ids.size(), 0, "Origin %s must define Option A graft(s)." % path)
		assert_false(orig.option_b_tool_id.is_empty(), "Origin %s must define Option B 0-graft tool." % path)


func test_exhaustive_60_clinical_intake_combinations_including_pure_human_zero_grafts() -> void:
	var packed: PackedScene = ResourceLoader.load(CHARACTER_CREATION_SCENE) as PackedScene
	assert_not_null(packed, "character_creation.tscn must load.")
	var ui: CharacterCreationUI = packed.instantiate() as CharacterCreationUI
	add_child_autofree(ui)

	assert_eq(ui.origins.size(), 5, "UI must load all 5 Origins.")
	var tested_count: int = 0

	for orig_idx: int in range(ui.origins.size()):
		var orig: OriginData = ui.origins[orig_idx]
		for school: GameEnums.MacroKinesisSchool in CharacterCreationUI.SCHOOL_ORDER:
			for use_opt_a: bool in [false, true]:
				ui.select_origin_index(orig_idx)
				ui.select_macro_school(school)
				ui.select_kit_option(use_opt_a, 0)
				var res: Dictionary = ui.confirm_selection()

				assert_true(bool(res["ok"]), "Combination %s / %d / optA=%s must succeed." % [String(orig.origin_id), int(school), str(use_opt_a)])
				assert_eq(GameState.origin_data.origin_id, orig.origin_id)
				assert_eq(GameState.extraction_band, orig.extraction_band)
				assert_eq(GameState.selected_macro_school, school)
				assert_eq(GameState.unlocked_kinesis.size(), 1)
				assert_eq(GameState.unlocked_kinesis[0].spells.size(), 3, "Each Macro-School must grant 3 Base Spells.")
				assert_eq(MemoryChainManager.get_intact_operational_count(), 30, "Must initialize exactly 30 Operational Memories.")
				assert_eq(GameState.core_memories.size(), 6, "Must initialize exactly 6 Core Memories.")
				assert_not_null(GameState.inventory_system.equipped_weapon)
				assert_not_null(GameState.inventory_system.equipped_armor)

				if use_opt_a:
					assert_eq(GameState.anatomy_system.get_installed_graft_count(), 1, "Option A must install exactly 1 starter graft.")
				else:
					assert_eq(GameState.anatomy_system.get_installed_graft_count(), 0, "Option B must guarantee 0 grafts (Pure Human Run) for %s." % String(orig.origin_id))
					assert_true(GameState.inventory_system.has_tool(orig.option_b_tool_id), "Option B must grant equivalent tool.")
					assert_almost_eq(MindViceManager.livello_corruzione, 0.0, 0.001)
					assert_almost_eq(MindViceManager.dissociazione_somatica, 0.0, 0.001)

				if orig.origin_id == &"origin_inextractor":
					assert_false(GameState.can_extract(), "Inextractor must remain unable to extract.")
				else:
					assert_true(GameState.can_extract(), "Extraction origin must be able to extract.")

				tested_count += 1

	assert_eq(tested_count, 60, "Must exhaustively verify all 5 Origins x 6 Macro-Schools x 2 Kit Options = 60 runs.")
