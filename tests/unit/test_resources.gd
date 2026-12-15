extends GutTest

const TEST_TMP_DIR: String = "user://test_tmp"


func before_each() -> void:
	GameState.reset_state()
	LocalizationManager.set_locale(LocalizationManager.DEFAULT_LOCALE)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_TMP_DIR))


func after_each() -> void:
	_cleanup_test_tmp()
	GameState.reset_state()
	LocalizationManager.set_locale(LocalizationManager.DEFAULT_LOCALE)


func _cleanup_test_tmp() -> void:
	var global_dir: String = ProjectSettings.globalize_path(TEST_TMP_DIR)
	var dir: DirAccess = DirAccess.open(TEST_TMP_DIR)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while not file_name.is_empty():
		if not dir.current_is_dir():
			DirAccess.remove_absolute(global_dir.path_join(file_name))
		file_name = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(global_dir)


func _roundtrip_resource(res: Resource, filename: String) -> Resource:
	var path: String = TEST_TMP_DIR.path_join(filename)
	var save_err: Error = ResourceSaver.save(res, path)
	assert_eq(save_err, OK, "Saving %s must succeed." % filename)
	var loaded: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_not_null(loaded, "Loading %s must succeed." % filename)
	return loaded


func test_all_seven_resources_save_and_load_roundtrip() -> void:
	# 1. CoreMemoryData
	var mem: CoreMemoryData = CoreMemoryData.new()
	mem.memory_id = &"mem_beloved_voice"
	mem.title_key = "MEM_BELOVED_TITLE"
	mem.description_key = "MEM_BELOVED_DESC"
	mem.resonance_tag = GameEnums.ResonanceTag.AFFECTION
	mem.is_beloved_anchor = true
	mem.is_burned = false
	mem.forgetfulness_weight = 12.5
	var loaded_mem: CoreMemoryData = _roundtrip_resource(mem, "core_memory.tres") as CoreMemoryData
	assert_not_null(loaded_mem)
	assert_eq(loaded_mem.memory_id, &"mem_beloved_voice")
	assert_eq(loaded_mem.resonance_tag, GameEnums.ResonanceTag.AFFECTION)
	assert_true(loaded_mem.is_beloved_anchor)
	assert_almost_eq(loaded_mem.forgetfulness_weight, 12.5, 0.001)

	# 2. KinesisData
	var kin: KinesisData = KinesisData.new()
	kin.kinesis_id = &"pyro_flare"
	kin.name_key = "KINESIS_PYRO"
	kin.macro_school = GameEnums.MacroKinesisSchool.ATMOKINESIS
	kin.resonance_tag = GameEnums.ResonanceTag.PASSION
	kin.ap_cost_minor = 1
	kin.ap_cost_heavy = 2
	kin.buffer_cost = 14
	kin.base_damage = 22
	kin.can_incinerate_corpse = true
	kin.valid_distances = [GameEnums.CombatDistance.MELEE, GameEnums.CombatDistance.MID]
	var loaded_kin: KinesisData = _roundtrip_resource(kin, "kinesis.tres") as KinesisData
	assert_not_null(loaded_kin)
	assert_eq(loaded_kin.macro_school, GameEnums.MacroKinesisSchool.ATMOKINESIS)
	assert_true(loaded_kin.can_incinerate_corpse)
	assert_eq(loaded_kin.valid_distances.size(), 2)

	# 3. AnatomicalPartData
	var part: AnatomicalPartData = AnatomicalPartData.new()
	part.part_id = &"skull_cranium"
	part.name_key = "PART_HEAD"
	part.slot = GameEnums.AnatomicalSlot.HEAD
	part.max_hp = 25
	part.armor = 2
	part.is_brain_housing = true
	part.weak_resonance_tag = GameEnums.ResonanceTag.KNOWLEDGE
	part.available_intents = [&"CORRUPT_GAZE"]
	part.is_destroyed = false
	var loaded_part: AnatomicalPartData = _roundtrip_resource(part, "part.tres") as AnatomicalPartData
	assert_not_null(loaded_part)
	assert_eq(loaded_part.slot, GameEnums.AnatomicalSlot.HEAD)
	assert_true(loaded_part.is_brain_housing)
	assert_eq(loaded_part.weak_resonance_tag, GameEnums.ResonanceTag.KNOWLEDGE)

	# 4. EnemyData
	var enemy: EnemyData = EnemyData.new()
	enemy.enemy_id = &"sewer_rat_test"
	enemy.name_key = "ENEMY_RAT"
	enemy.biology_state = GameEnums.TargetBiologyState.ANIMAL
	enemy.parts = [part]
	enemy.base_distance = GameEnums.CombatDistance.MELEE
	enemy.obol_reward = 15
	enemy.exo_memory_tag = GameEnums.ResonanceTag.TIME
	enemy.exo_memory_yield = 8
	enemy.is_boss = false
	var loaded_enemy: EnemyData = _roundtrip_resource(enemy, "enemy.tres") as EnemyData
	assert_not_null(loaded_enemy)
	assert_eq(loaded_enemy.biology_state, GameEnums.TargetBiologyState.ANIMAL)
	assert_eq(loaded_enemy.parts.size(), 1)
	assert_eq(loaded_enemy.obol_reward, 15)

	# 5. ImplantData
	var implant: ImplantData = ImplantData.new()
	implant.implant_id = &"iron_spine"
	implant.name_key = "IMPLANT_IRON_SPINE"
	implant.slot_name = &"spine"
	implant.somatic_dissociation_cost = 15.0
	implant.obol_cost = 60
	implant.attack_bonus = 5
	implant.defense_bonus = 3
	implant.blocks_snc_tuning = true
	var loaded_implant: ImplantData = _roundtrip_resource(implant, "implant.tres") as ImplantData
	assert_not_null(loaded_implant)
	assert_true(loaded_implant.blocks_snc_tuning)
	assert_eq(loaded_implant.attack_bonus, 5)

	# 6. OriginData
	var origin: OriginData = OriginData.new()
	origin.origin_id = &"origin_shell"
	origin.name_key = "ORIGIN_THE_SHELL"
	origin.beloved_name_key = "BELOVED_PARTNER"
	origin.extraction_band = GameEnums.ExtractionBand.NONE
	origin.can_snc_tune = false
	origin.starting_obols = 40
	origin.starting_implants = [implant]
	origin.starting_dissociation = 15.0
	var loaded_origin: OriginData = _roundtrip_resource(origin, "origin.tres") as OriginData
	assert_not_null(loaded_origin)
	assert_false(loaded_origin.can_snc_tune)
	assert_eq(loaded_origin.starting_obols, 40)
	assert_eq(loaded_origin.starting_implants.size(), 1)

	# 7. HubLocationData
	var hub: HubLocationData = HubLocationData.new()
	hub.location_id = &"hub_baths"
	hub.name_key = "HUB_QUIET_BATHS"
	hub.granted_tags = [GameEnums.ResonanceTag.TIME, GameEnums.ResonanceTag.SPACE]
	hub.obol_cost = 12
	hub.saturation_cost = 1
	hub.corruption_delta = 0.0
	hub.stress_recovery = 20.0
	var loaded_hub: HubLocationData = _roundtrip_resource(hub, "hub.tres") as HubLocationData
	assert_not_null(loaded_hub)
	assert_eq(loaded_hub.granted_tags.size(), 2)
	assert_almost_eq(loaded_hub.stress_recovery, 20.0, 0.001)


func test_adr006_mortal_snc_limits_enforced() -> void:
	# Single-Band Surgical Tuning: first tune succeeds, second band overwrite fails.
	assert_true(
		GameState.set_extraction_band(GameEnums.ExtractionBand.BETA_GAMMA),
		"First surgical band tuning must succeed."
	)
	assert_true(GameState.can_extract())
	assert_false(
		GameState.set_extraction_band(GameEnums.ExtractionBand.POST_MORTEM),
		"Overwriting tuned extraction band must fail (ADR-006 / ADR-032)."
	)
	assert_eq(GameState.extraction_band, GameEnums.ExtractionBand.BETA_GAMMA)

	# Max 2 unlocked Kinesis: 1st and 2nd succeed, 3rd returns false.
	var k1: KinesisData = KinesisData.new()
	k1.kinesis_id = &"k_tele"
	k1.macro_school = GameEnums.MacroKinesisSchool.SPACEKINESIS
	var k2: KinesisData = KinesisData.new()
	k2.kinesis_id = &"k_chrono"
	k2.macro_school = GameEnums.MacroKinesisSchool.CHRONOKINESIS
	var k3: KinesisData = KinesisData.new()
	k3.kinesis_id = &"k_void"
	k3.macro_school = GameEnums.MacroKinesisSchool.VOIDKINESIS

	assert_true(GameState.unlock_kinesis(k1), "1st Kinesis must unlock.")
	assert_true(GameState.unlock_kinesis(k2), "2nd Kinesis must unlock.")
	assert_false(GameState.unlock_kinesis(k3), "3rd Kinesis must be rejected (ADR-006).")
	assert_eq(GameState.unlocked_kinesis.size(), 2)


func test_adr032_the_shell_blocks_extraction_but_allows_kinesis() -> void:
	var shell_origin: OriginData = OriginData.new()
	shell_origin.origin_id = &"the_shell"
	shell_origin.can_snc_tune = false
	shell_origin.extraction_band = GameEnums.ExtractionBand.NONE
	shell_origin.starting_obols = 30

	GameState.initialize_from_origin(shell_origin)
	assert_false(GameState.can_extract(), "The Shell must not be able to extract.")
	assert_false(
		GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL),
		"The Shell must reject SNC extraction tuning (ADR-032)."
	)
	assert_eq(GameState.extraction_band, GameEnums.ExtractionBand.NONE)

	var k1: KinesisData = KinesisData.new()
	k1.kinesis_id = &"k_electro"
	k1.macro_school = GameEnums.MacroKinesisSchool.ATMOKINESIS
	assert_true(
		GameState.unlock_kinesis(k1),
		"The Shell must still be allowed to awaken Kinesis (ADR-032)."
	)


func test_adr029_zero_xp_or_level_properties_on_game_state() -> void:
	var props: Array[Dictionary] = GameState.get_property_list()
	for prop: Dictionary in props:
		var prop_name: String = String(prop.get("name", "")).to_lower()
		var tokens: PackedStringArray = prop_name.split("_")
		assert_false(
			"xp" in tokens or "exp" in tokens or prop_name == "experience_points",
			"GameState property '%s' violates ADR-029 (Zero XP)." % prop_name
		)
		if prop_name != "experience_buffer":
			assert_false(
				prop_name.contains("xp"),
				"GameState property '%s' violates ADR-029 (Zero XP substring)." % prop_name
			)
		assert_false(
			prop_name.contains("level"),
			"GameState property '%s' violates ADR-029 (Zero Leveling)." % prop_name
		)


func test_game_state_buffers_and_core_memory_burn() -> void:
	GameState.add_experience(GameEnums.ResonanceTag.KNOWLEDGE, 20)
	assert_eq(GameState.get_experience(GameEnums.ResonanceTag.KNOWLEDGE), 20)
	assert_true(GameState.spend_experience(GameEnums.ResonanceTag.KNOWLEDGE, 8))
	assert_eq(GameState.get_experience(GameEnums.ResonanceTag.KNOWLEDGE), 12)
	assert_false(GameState.spend_experience(GameEnums.ResonanceTag.KNOWLEDGE, 99))

	var mem: CoreMemoryData = CoreMemoryData.new()
	mem.memory_id = &"core_01"
	mem.resonance_tag = GameEnums.ResonanceTag.PASSION
	GameState.core_memories.append(mem)

	watch_signals(GameState)
	assert_true(GameState.burn_core_memory(&"core_01"))
	assert_true(mem.is_burned)
	assert_signal_emitted_with_parameters(
		GameState,
		"core_memory_burned",
		[&"core_01", GameEnums.ResonanceTag.PASSION]
	)
	assert_false(GameState.burn_core_memory(&"core_01"), "Already burned memory cannot burn twice.")


func test_localization_manager_english_first_and_switch() -> void:
	assert_eq(LocalizationManager.get_current_locale(), "en")
	watch_signals(LocalizationManager)
	LocalizationManager.set_locale("it")
	assert_eq(LocalizationManager.get_current_locale(), "it")
	assert_signal_emitted_with_parameters(LocalizationManager, "locale_changed", ["it"])
	assert_eq(LocalizationManager.translate_key("KEY_UNTRANSLATED"), "KEY_UNTRANSLATED")
