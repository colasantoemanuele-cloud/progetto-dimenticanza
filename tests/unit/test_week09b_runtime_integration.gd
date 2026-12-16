extends GutTest

## Milestone 1 (Week 09B) Runtime Integration Unit & Integration Test Suite:
## Covers Pre-Awakening Prologue, Dynamic Operational Memories & Irreversibility,
## CombatManager + MemoryChainManager + Equipment + SurgicalLoot, Forced Tuning,
## WorldInteractable world_tags, UICorruptionDirector (5 paths x 2 bands),
## DialogueFilter Inextractor redaction, and MetaSaveManager JSON v2 round-trip.

const TEST_SAVE_ROOT: String = "user://test_w09b_saves/"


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


func _make_test_enemy(enemy_id: StringName, bio_state: GameEnums.TargetBiologyState, exo_tag: GameEnums.ResonanceTag) -> EnemyData:
	var enemy: EnemyData = EnemyData.new()
	enemy.enemy_id = enemy_id
	enemy.name_key = "Clinical Specimen"
	enemy.enemy_tier = 2
	enemy.biology_state = bio_state
	enemy.exo_memory_tag = exo_tag
	enemy.exo_memory_yield = 12
	enemy.obol_reward = 15

	var head: AnatomicalPartData = AnatomicalPartData.new()
	head.part_id = &"head"
	head.name_key = "Cranium"
	head.slot = GameEnums.AnatomicalSlot.HEAD
	head.max_hp = 20
	head.is_brain_housing = true
	head.clean_excision_graft_id = &"graft_vitrified_eye"
	head.damaged_material_id = &"mat_necrotic_sample"

	var arm: AnatomicalPartData = AnatomicalPartData.new()
	arm.part_id = &"arm"
	arm.name_key = "Right Arm"
	arm.slot = GameEnums.AnatomicalSlot.RIGHT_ARM
	arm.max_hp = 20
	arm.available_intents = [&"SLASH"]
	arm.clean_excision_graft_id = &"graft_bone_phalanges"
	arm.damaged_material_id = &"mat_bio_tissue"

	var torso: AnatomicalPartData = AnatomicalPartData.new()
	torso.part_id = &"torso"
	torso.name_key = "Torso"
	torso.slot = GameEnums.AnatomicalSlot.TORSO
	torso.max_hp = 24
	torso.clean_excision_graft_id = &"mod_brass_heart"
	torso.damaged_material_id = &"mat_brass_alloy"

	enemy.parts = [head, arm, torso]
	return enemy


func test_pre_awakening_prologue_locks_kinesis_until_awaken_kinesis() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
	var init_res: Dictionary = GameState.initialize_from_clinical_intake(
		orig, GameEnums.MacroKinesisSchool.BIOKINESIS, false
	)
	assert_true(bool(init_res["ok"]))
	assert_false(GameState.is_kinesis_awakened, "Clinical intake must start sealed for physical-only prologue.")

	var enemy: EnemyData = _make_test_enemy(&"enemy_chimera", GameEnums.TargetBiologyState.ANIMAL, GameEnums.ResonanceTag.AFFECTION)
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.rng.seed = 7
	cm.start_combat(enemy)

	GameState.add_exo_memory(GameEnums.ResonanceTag.AFFECTION, 5)
	var kin: KinesisData = GameState.unlocked_kinesis[0]
	var sp: KinesisSpellData = kin.spells[0]

	# Pre-awakening: Kinesis & Overcast MUST fail, physical attack succeeds!
	assert_false(cm.perform_kinesis_spell(kin, sp, GameEnums.AnatomicalSlot.TORSO, [&"op_enemy_rat"]))
	assert_false(cm.perform_overcast(GameState.core_memories[0], kin, GameEnums.AnatomicalSlot.TORSO))
	assert_true(cm.perform_light_attack(GameEnums.AnatomicalSlot.TORSO))

	# Trigger Awakening -> Kinesis unlocks cleanly!
	watch_signals(GameState)
	assert_true(GameState.awaken_kinesis())
	assert_false(GameState.awaken_kinesis(), "Awakening is idempotent (fires once).")
	assert_true(GameState.is_kinesis_awakened)
	assert_signal_emitted_with_parameters(GameState, "kinesis_awakened", [GameEnums.MacroKinesisSchool.BIOKINESIS])

	assert_true(cm.perform_kinesis_spell(kin, sp, GameEnums.AnatomicalSlot.TORSO, [&"op_enemy_rat"]))
	assert_true(MemoryChainManager.is_entity_forgotten(&"enemy_rat"), "Operational memory spent in combat must permanently mask entity.")


func test_dynamic_operational_memory_acquisition_and_irreversibility_invariant() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_telepath.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.MATERIOKINESIS, false)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 30)

	# 1. New Weapon -> unlocks 1 Operational Memory
	var saw: WeaponData = WeaponData.new()
	saw.item_id = &"weapon_chainsaw_pneumatic"
	saw.name_key = "Sega a Catena Pneumatica"
	GameState.inventory_system.equip_weapon(saw)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 31)

	# Re-equipping same weapon does NOT grant a duplicate memory
	GameState.inventory_system.equip_weapon(saw)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 31)

	# 2. Burn that memory -> permanently forgotten & CANNOT be re-learned!
	assert_true(MemoryChainManager.burn_operational_memory(&"op_item_weapon_chainsaw_pneumatic"))
	assert_true(MemoryChainManager.is_entity_forgotten(&"weapon_chainsaw_pneumatic"))
	assert_false(MemoryChainManager.try_unlock_for_item(saw), "Burned Operational Memory must NEVER be re-learned in the same run.")
	GameState.inventory_system.equip_weapon(saw)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 30)

	# 3. Strong Experience -> safe fuel memory (once per experience_id)
	assert_true(MemoryChainManager.register_strong_experience(&"survived_primary_boss", "Sopravvissuto al Primario"))
	assert_false(MemoryChainManager.register_strong_experience(&"survived_primary_boss", "Sopravvissuto al Primario"))
	assert_eq(MemoryChainManager.get_intact_operational_count(), 31)

	# 4. New Enemy species in Combat -> unlocks bestiary Operational Memory
	var enemy: EnemyData = _make_test_enemy(&"enemy_goliath_chimera", GameEnums.TargetBiologyState.ANIMAL, GameEnums.ResonanceTag.PASSION)
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.start_combat(enemy)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 32)


func test_forced_tuning_vs_tactical_induction_and_surgical_excision_victory() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.VOIDKINESIS, false)
	GameState.awaken_kinesis()

	var enemy: EnemyData = _make_test_enemy(&"enemy_hound_elite", GameEnums.TargetBiologyState.ANIMAL, GameEnums.ResonanceTag.PASSION)
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.rng.seed = 1
	cm.start_combat(enemy)
	# Force incapacitated/guaranteed extraction window by severing only the arm
	cm.part_hp[GameEnums.AnatomicalSlot.RIGHT_ARM] = 0
	cm.get_part(GameEnums.AnatomicalSlot.RIGHT_ARM).is_destroyed = true
	cm.state = CombatManager.CombatState.ENEMY_INCAPACITATED

	# Forced Tuning guarantees player's school Tag ([VOID]) at -25% yield (12 * 0.75 = 9), +4 Cor, +8 Stress, shreds brain!
	watch_signals(cm)
	var cor_before: float = MindViceManager.livello_corruzione
	var stress_before: float = MindViceManager.stress_sinaptico
	assert_true(cm.perform_extract(ExtractionSystem.ExtractionMode.FORCED_TUNING))
	assert_signal_emitted(cm, "forced_tuning_executed")
	assert_eq(GameState.get_exo_memory(GameEnums.ResonanceTag.VOID), 9, "Forced Tuning must guarantee player school Tag at -25% yield.")
	assert_almost_eq(MindViceManager.livello_corruzione, cor_before + 9.0, 0.1) # 5 base + 4 forced
	assert_almost_eq(MindViceManager.stress_sinaptico, stress_before + 8.0, 0.1)
	assert_false(cm.is_enemy_brain_intact(), "Forced Tuning must irreversibly destroy victim brain.")

	# Finish off -> Victory -> SurgicalLootSystem harvests intact Head (>=50%) while Arm (0%) is destroyed!
	assert_true(cm.perform_finish_off())
	assert_eq(cm.state, CombatManager.CombatState.VICTORY)
	assert_signal_emitted(cm, "surgical_loot_harvested")
	assert_true(&"graft_vitrified_eye" in GameState.inventory_system.harvested_grafts)


func test_world_interactable_world_tags_and_rank_gating() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_telepath.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.ATMOKINESIS, false)

	var idata: InteractableData = InteractableData.new()
	idata.interactable_id = &"ward_breaker_box"
	idata.title_key = "Quadro Elettrico Clinico"
	idata.inspect_text_key = "Spento."
	idata.outcome_type = GameEnums.InteractionOutcomeType.GOOD_MAJOR
	idata.one_shot = true
	idata.reactive_world_tags = {
		&"power_circuit": {
			"min_rank": 2,
			"outcome_type": int(GameEnums.InteractionOutcomeType.GOOD_MAJOR),
			"outcome_text_key": "Il quadro si riattiva alimentando l'ascensore.",
			"sets_flag": &"elevator_powered",
			"grants_obols": 15,
			"grants_lore_memory_id": &"lore_ward_schematic",
		},
	}

	var wi: WorldInteractable = WorldInteractable.new()
	wi.data = idata
	add_child_autofree(wi)

	var thermal_pulse: KinesisSpellData = GameState.unlocked_kinesis[0].spells[0]
	assert_true(&"power_circuit" in thermal_pulse.world_tags)

	# Pre-awakening -> blocked
	var pre_res: Dictionary = wi.try_apply_kinesis_spell(thermal_pulse, 2)
	assert_false(bool(pre_res["ok"]))
	assert_eq(String(pre_res["reason"]), "KINESIS_NOT_AWAKENED")

	# Awakened but Rank 1 < min_rank 2 -> blocked
	GameState.awaken_kinesis()
	var r1_res: Dictionary = wi.try_apply_kinesis_spell(thermal_pulse, 1)
	assert_false(bool(r1_res["ok"]))
	assert_eq(String(r1_res["reason"]), "INSUFFICIENT_SPELL_RANK")

	# Awakened & Rank 2 -> succeeds, sets flag, grants obols & lore memory!
	var r2_res: Dictionary = wi.try_apply_kinesis_spell(thermal_pulse, 2)
	assert_true(bool(r2_res["ok"]))
	assert_true(bool(GameState.get_narrative_flag(&"elevator_powered", false)))
	assert_true(bool(r2_res["unlocked_lore_memory"]))


func test_ui_corruption_director_five_paths_and_inextractor_dialogue_redaction() -> void:
	var all_bands: Array[GameEnums.ExtractionBand] = [
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL,
		GameEnums.ExtractionBand.POST_MORTEM,
		GameEnums.ExtractionBand.THETA_DELTA,
		GameEnums.ExtractionBand.BETA_GAMMA,
		GameEnums.ExtractionBand.NONE,
	]
	var seen_styles_b1: Dictionary = {}
	var seen_styles_b2: Dictionary = {}
	for band: GameEnums.ExtractionBand in all_bands:
		var p0: Dictionary = UICorruptionDirector.get_active_profile(int(band), 20.0)
		assert_eq(int(p0["fascia"]), 0)
		var p1: Dictionary = UICorruptionDirector.get_active_profile(int(band), 55.0)
		assert_eq(int(p1["fascia"]), 1)
		seen_styles_b1[p1["border_style"]] = true
		var p2: Dictionary = UICorruptionDirector.get_active_profile(int(band), 80.0)
		assert_eq(int(p2["fascia"]), 2)
		seen_styles_b2[p2["border_style"]] = true

	assert_eq(seen_styles_b1.size(), 5, "All 5 paths must have unique Band 1 UI horror profiles.")
	assert_eq(seen_styles_b2.size(), 5, "All 5 paths must have unique Band 2 UI horror profiles.")

	# Inextractor Band 2 clinical redaction in DialogueFilter
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MindViceManager.add_corruption(80.0)
	var line: String = DialogueFilter.filter_line("I still remember love and hope in the ward.")
	assert_true(line.contains("██████"), "Inextractor >=75% Corruption must redact emotive words with ██████.")
	assert_true(line.contains("COMPONENTE #03"))


func test_meta_save_v2_roundtrip_preserves_scars_memories_inventory_and_anatomy() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_necromancer.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.CHRONOKINESIS, true, 0)
	GameState.awaken_kinesis()
	GameState.add_obols(42)

	# Mutate every v2 subsystem
	assert_true(MemoryChainManager.burn_operational_memory(&"op_item_morphine"))
	assert_true(MemoryChainManager.register_strong_experience(&"boss_survival_01", "Sopravvissuto"))
	MindViceManager.add_corruption(55.0) # Locks Scar floor at 50%
	GameState.inventory_system.hepatic_toxicity = 45.0
	GameState.inventory_system.add_harvested_graft(&"graft_hound_mucosa", "Mucosa Segugio")
	var reg_mod: BodyModificationData = BodyModificationData.new()
	reg_mod.mod_id = &"reg_necro_arm"
	reg_mod.graft_type = GameEnums.GraftType.NECRO
	reg_mod.layer = BodyModificationData.BodyLayer.SKIN
	reg_mod.is_regional_capable = true
	reg_mod.obol_upgrade_cost = 0
	assert_true(GameState.anatomy_system.install_regional_graft(reg_mod, GameEnums.AnatomicalSlot.LEFT_ARM, false, false))

	assert_true(MetaSaveManager.save_game(1, Vector2(120.0, 240.0), "res://scenes/vertical_slice/vs_hub_refuge.tscn"))

	# Wipe runtime state and reload
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()

	var loaded: Dictionary = MetaSaveManager.load_game(1)
	assert_eq(int(loaded.get("version", 0)), 2)
	assert_true(GameState.is_kinesis_awakened)
	assert_eq(GameState.selected_macro_school, GameEnums.MacroKinesisSchool.CHRONOKINESIS)
	assert_true(MemoryChainManager.is_entity_forgotten(&"morphine"), "Burned Operational Memory must persist across Save/Load.")
	assert_not_null(MemoryChainManager.get_operational_memory(&"op_exp_boss_survival_01"))
	assert_almost_eq(MindViceManager.corruption_floor, 50.0, 0.01, "50% Corruption Scar floor must persist.")
	assert_almost_eq(GameState.inventory_system.hepatic_toxicity, 45.0, 0.01)
	assert_true(&"graft_hound_mucosa" in GameState.inventory_system.harvested_grafts)
	assert_eq(GameState.anatomy_system.get_regional_mod(BodyModificationData.BodyLayer.SKIN, GameEnums.AnatomicalSlot.LEFT_ARM).mod_id, &"reg_necro_arm")


func test_combat_manager_casts_kinesis_without_exo_in_pure_personal_mode() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_telepath.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.ATMOKINESIS, false)
	GameState.awaken_kinesis()
	assert_eq(GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION), 0)

	var enemy: EnemyData = _make_test_enemy(&"enemy_test_pure", GameEnums.TargetBiologyState.AWAKE_HUMAN, GameEnums.ResonanceTag.PASSION)
	enemy.parts[2].max_hp = 120 # Ensure enemy survives all 3 cast verification strikes
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.rng.seed = 42
	cm.start_combat(enemy)

	var kin: KinesisData = GameState.unlocked_kinesis[0]
	var sp_1ap: KinesisSpellData = kin.spells[0] # Impulso Termico (1 AP)
	var sp_2ap: KinesisSpellData = kin.spells[1] # Onda Barometrica (2 AP)
	assert_eq(sp_1ap.ap_cost, 1)
	assert_eq(sp_2ap.ap_cost, 2)

	# 0 Exo: 1 AP spell with 1 Op fails; with 2 Op succeeds
	assert_false(cm.perform_kinesis_spell(kin, sp_1ap, GameEnums.AnatomicalSlot.TORSO, [&"op_enemy_rat"], false, true))
	assert_true(cm.perform_kinesis_spell(kin, sp_1ap, GameEnums.AnatomicalSlot.TORSO, [&"op_enemy_rat", &"op_enemy_hound"], false, true))
	assert_eq(MemoryChainManager.get_intact_operational_count(), 29) # +1 enemy_test_pure discovered, -2 burned

	# Next turn: 2 AP spell with 0 Exo requires 3 Operational Memories
	cm.current_ap = 2
	assert_false(cm.perform_kinesis_spell(kin, sp_2ap, GameEnums.AnatomicalSlot.TORSO, [&"op_item_morphine", &"op_item_bandage"], false, true))
	assert_true(cm.perform_kinesis_spell(kin, sp_2ap, GameEnums.AnatomicalSlot.TORSO, [&"op_item_morphine", &"op_item_bandage", &"op_item_splint"], false, true))
	assert_eq(MemoryChainManager.get_intact_operational_count(), 26)

	# With Exo available: Hybrid Mode burns 1 Op + 1 Exo
	GameState.add_exo_memory(GameEnums.ResonanceTag.PASSION, 1)
	cm.current_ap = 2
	assert_true(cm.perform_kinesis_spell(kin, sp_2ap, GameEnums.AnatomicalSlot.TORSO, [&"op_combat_odds"], false, true))
	assert_eq(GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION), 0)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 25)
