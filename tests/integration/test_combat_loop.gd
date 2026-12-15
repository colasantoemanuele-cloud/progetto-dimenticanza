extends GutTest

const COMBAT_SCENE: PackedScene = preload("res://scenes/combat/combat_scene.tscn")
const RAT_MUTANT: EnemyData = preload("res://data/enemies/test_rat_mutant.tres")


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")


func test_w08c_combat_ui_top_bar_separator_extract_banner_and_no_numeric_hp() -> void:
	var scene: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	scene.auto_start_demo = true
	scene.default_enemy = RAT_MUTANT
	add_child_autofree(scene)

	# 1. Verify Top Bar separates DIST: and MIND: cleanly (never 'MID LUCID'!)
	var top_status: String = scene.get_top_bar_status_text()
	assert_true(top_status.contains("DIST: MID"), "Top bar must prefix distance with 'DIST:'.")
	assert_true(top_status.contains("MIND: LUCID"), "Top bar must prefix mind state with 'MIND:'.")
	assert_false(top_status.contains("MID LUCID"), "Top bar must NEVER display raw 'MID LUCID' adjacent.")

	# 2. Verify zero explicit intents & zero numeric limb HP + qualitative accuracy tag
	var rig: EnemyAnatomicalRig = scene.get_enemy_rig()
	assert_not_null(rig, "CombatScene must mount modular 6-limb EnemyAnatomicalRig.")
	rig.part_hovered.emit(GameEnums.AnatomicalSlot.LEFT_ARM)

	var snapshot: String = scene.get_visible_ui_text_snapshot()
	assert_false(snapshot.contains("Intent:"), "ADR-027 v2: Combat UI must NEVER display explicit enemy intents.")
	assert_false(snapshot.contains("SLASH"), "ADR-027 v2: Combat UI must NEVER forecast SLASH intent.")
	assert_false(snapshot.contains("16/16"), "ADR-027 v2: Combat UI must NEVER expose numeric Cranium HP.")
	assert_false(snapshot.contains("14/14"), "ADR-027 v2: Combat UI must NEVER expose numeric Left Foreclaw HP.")
	assert_false(snapshot.contains("45/45"), "ADR-027 v2: Combat UI must NEVER expose numeric Torso HP.")
	assert_false(snapshot.contains("12/12"), "ADR-027 v2: Combat UI must NEVER expose numeric Hind Leg HP.")

	var tooltip: String = scene.get_aim_tooltip_text()
	assert_true(tooltip.contains("Left Foreclaw"), "Aim tooltip must show specific hovered limb name.")
	assert_true(tooltip.contains("Intact"), "Aim tooltip must show descriptive condition instead of HP.")

	# Hover standing Cranium -> must show [VERY HARD] qualitative difficulty
	rig.part_hovered.emit(GameEnums.AnatomicalSlot.HEAD)
	assert_true(scene.get_aim_tooltip_text().contains("[VERY HARD]"), "Standing Cranium must display [VERY HARD].")

	# 3. Open EXTRACT mode -> Extractor Banner must show band type, requirements, and live [OK] tags!
	scene.open_extract_mode()
	assert_true(scene.is_extract_banner_visible(), "Selecting [EXTRACT] must reveal the Extractor Banner.")
	var banner_txt: String = scene.get_extract_banner_text()
	assert_true(banner_txt.contains("DRUID"), "Extractor Banner must display current Druid extractor.")
	assert_true(banner_txt.contains("LIMBIC PREVERBAL"), "Extractor Banner must display tuned band.")
	assert_true(banner_txt.contains("[OK] Animal"), "Extractor Banner must show real-time Animal check.")
	assert_true(banner_txt.contains("[OK] Brain Intact"), "Extractor Banner must show real-time Brain check.")
	assert_true(banner_txt.contains("RESISTING"), "Healthy active enemy must display qualitative RESISTING odds.")

	# Verify Extractor Banner reacts in real time when brain tissue is scorched/ruined
	scene.get_combat_manager().enemy_incinerated = true
	scene.open_extract_mode()
	assert_true(
		scene.get_extract_banner_text().contains("[BLOCKED] Brain Shattered"),
		"Extractor Banner must immediately flag [BLOCKED] Brain Shattered when brain is ruined."
	)
	scene.get_combat_manager().enemy_incinerated = false

	# Verify IncapacitatedPanel appears in UI when both offensive arms are severed
	var mgr: CombatManager = scene.get_combat_manager()
	var hemato: KinesisData = GameState.unlocked_kinesis[0]
	var sure_art: KinesisSpellData = hemato.spells[2].duplicate(true) as KinesisSpellData
	sure_art.is_sure_hit = true
	sure_art.ap_cost = 1
	assert_true(mgr.perform_kinesis_spell(hemato, sure_art, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_true(mgr.perform_kinesis_spell(hemato, sure_art, GameEnums.AnatomicalSlot.RIGHT_ARM))
	assert_eq(mgr.state, CombatManager.CombatState.ENEMY_INCAPACITATED)
	assert_true(scene.is_incapacitated_panel_visible(), "IncapacitatedPanel must appear when all offensive limbs are severed.")


func test_w08c_six_limb_rig_single_arm_and_protected_tail_on_leg_sever() -> void:
	var scene: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	scene.auto_start_demo = true
	scene.default_enemy = RAT_MUTANT
	add_child_autofree(scene)

	var mgr: CombatManager = scene.get_combat_manager()
	var rig: EnemyAnatomicalRig = scene.get_enemy_rig()

	var l_arm_layer: TextureRect = rig.get_part_layer(GameEnums.AnatomicalSlot.LEFT_ARM)
	var r_arm_layer: TextureRect = rig.get_part_layer(GameEnums.AnatomicalSlot.RIGHT_ARM)
	var l_arm_stump: TextureRect = rig.get_stump_overlay(GameEnums.AnatomicalSlot.LEFT_ARM)
	var r_arm_stump: TextureRect = rig.get_stump_overlay(GameEnums.AnatomicalSlot.RIGHT_ARM)
	var torso_layer: TextureRect = rig.get_part_layer(GameEnums.AnatomicalSlot.TORSO)
	var l_leg_layer: TextureRect = rig.get_part_layer(GameEnums.AnatomicalSlot.LEFT_LEG)
	var r_leg_layer: TextureRect = rig.get_part_layer(GameEnums.AnatomicalSlot.RIGHT_LEG)

	assert_true(l_arm_layer.visible and r_arm_layer.visible)
	assert_false(l_arm_stump.visible or r_arm_stump.visible)

	# Sever ONLY LEFT_ARM using sure-hit Arterial Rupture -> RIGHT_ARM stays visible!
	var hemato: KinesisData = GameState.unlocked_kinesis[0]
	var arterial: KinesisSpellData = hemato.spells[2].duplicate(true) as KinesisSpellData
	arterial.is_sure_hit = true
	assert_true(mgr.perform_kinesis_spell(hemato, arterial, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_false(mgr.is_part_alive(GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_true(mgr.is_part_alive(GameEnums.AnatomicalSlot.RIGHT_ARM), "RIGHT_ARM must remain alive.")

	assert_false(l_arm_layer.visible, "Severing LEFT_ARM must hide LeftArmLayer.")
	assert_true(l_arm_stump.visible, "Severing LEFT_ARM must show StumpLeftArmOverlay.")
	assert_true(r_arm_layer.visible, "RIGHT_ARM layer must stay completely untouched.")
	assert_false(r_arm_stump.visible, "RIGHT_ARM stump must remain hidden.")

	# Sever BOTH legs -> both leg layers vanish, torso_base (with 100% protected tail) stays visible!
	var tele: KinesisData = GameState.unlocked_kinesis[1]
	var snap: KinesisSpellData = tele.spells[0].duplicate(true) as KinesisSpellData
	snap.is_sure_hit = true
	assert_true(mgr.perform_kinesis_spell(tele, snap, GameEnums.AnatomicalSlot.LEFT_LEG))
	mgr.end_player_turn()
	assert_true(mgr.perform_kinesis_spell(tele, snap, GameEnums.AnatomicalSlot.RIGHT_LEG))
	assert_false(l_leg_layer.visible)
	assert_false(r_leg_layer.visible)
	assert_true(torso_layer.visible, "Torso base (including protected tail) must stay visible after leg severing.")
	assert_true(mgr.is_enemy_prone())


func test_w08c_combat_vfx_controller_handles_all_actions_without_leaks() -> void:
	var scene: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	scene.auto_start_demo = true
	scene.default_enemy = RAT_MUTANT
	add_child_autofree(scene)

	var vfx: CombatVFXController = scene.get_vfx_controller()
	assert_not_null(vfx, "CombatScene must mount CombatVFXController.")
	assert_true(vfx.instant_vfx, "Headless GUT run must enable instant_vfx automatically.")

	var effects_to_test: Array[StringName] = [
		&"slash", &"severing_cut", &"charged_snp", &"wide_cleave",
		&"blood_lance", &"coagulate", &"arterial_rupture", &"crimson_siphon",
		&"kinetic_snap", &"vector_shear", &"spatial_ward",
		&"overcast", &"item", &"guard", &"distance", &"enemy_attack", &"miss", &"finish_off",
	]
	for eff: StringName in effects_to_test:
		vfx.play_effect(eff, Vector2(320, 120))
		assert_false(vfx.is_animating, "Instant VFX must finish cleanly without locking input: %s" % String(eff))

	for band_val: int in [
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL,
		GameEnums.ExtractionBand.BETA_GAMMA,
		GameEnums.ExtractionBand.THETA_DELTA,
		GameEnums.ExtractionBand.POST_MORTEM,
	]:
		vfx.play_effect(&"extract", Vector2(320, 90), { "band": band_val })
		assert_false(vfx.is_animating)

	assert_gte(vfx.get_played_effects_count(), effects_to_test.size() + 4)


func test_full_combat_scene_integration_to_victory_without_softlock() -> void:
	var scene: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	assert_not_null(scene, "combat_scene.tscn must instantiate cleanly.")
	scene.auto_start_demo = true
	scene.default_enemy = RAT_MUTANT
	add_child_autofree(scene)

	var mgr: CombatManager = scene.get_combat_manager()
	assert_not_null(mgr)
	assert_eq(mgr.state, CombatManager.CombatState.PLAYER_TURN)
	assert_eq(mgr.enemy_data.enemy_id, &"test_rat_mutant")
	assert_eq(mgr.runtime_parts.size(), 6)
	assert_eq(mgr.current_ap, 2)

	var start_obols: int = GameState.obols

	# Turn 1: Extract (1 AP) + Telekinesis Kinetic Snap (sure-hit copy) on LEFT_LEG (SPACE weakness -> Break Refund!)
	assert_true(mgr.perform_extract(), "Demo Druid band must extract cleanly from Animal rat.")
	var tele_kinesis: KinesisData = GameState.unlocked_kinesis[1]
	var snap: KinesisSpellData = tele_kinesis.spells[0].duplicate(true) as KinesisSpellData
	snap.is_sure_hit = true
	assert_true(mgr.perform_kinesis_spell(tele_kinesis, snap, GameEnums.AnatomicalSlot.LEFT_LEG))
	assert_true(mgr.break_refund_used_this_turn, "Exploiting SPACE weakness must trigger Break Refund.")
	assert_false(mgr.is_part_alive(GameEnums.AnatomicalSlot.LEFT_LEG))
	assert_eq(mgr.current_ap, 1, "Break refund restores +1 AP.")

	# Spend last AP on Hematokinesis Coagulate (self-target), then execute 0 AP Resonant Overcast!
	var hemato: KinesisData = GameState.unlocked_kinesis[0]
	assert_true(mgr.perform_kinesis_spell(hemato, hemato.spells[1]))
	assert_eq(mgr.current_ap, 0)

	var affection_mem: CoreMemoryData = GameState.core_memories[0]
	assert_eq(affection_mem.resonance_tag, GameEnums.ResonanceTag.AFFECTION)
	assert_true(mgr.perform_overcast(affection_mem, hemato, GameEnums.AnatomicalSlot.TORSO))
	assert_true(affection_mem.is_burned)
	assert_gt(MindViceManager.cap_dimenticanza, 0.0)

	var safety_turns: int = 0
	while mgr.state == CombatManager.CombatState.PLAYER_TURN and safety_turns < 14:
		safety_turns += 1
		if mgr.current_ap >= 2:
			mgr.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO)
		elif mgr.current_ap >= 1:
			mgr.perform_light_attack(GameEnums.AnatomicalSlot.TORSO)
		if mgr.state == CombatManager.CombatState.PLAYER_TURN:
			mgr.end_player_turn()

	# W08-D Fix 2: TORSO == 0 with intact HEAD opens MORTALLY_WOUNDED extraction window before VICTORY!
	assert_eq(mgr.state, CombatManager.CombatState.MORTALLY_WOUNDED, "Destroying TORSO with intact HEAD must open MORTALLY_WOUNDED window.")
	assert_true(scene.is_incapacitated_panel_visible(), "MORTALLY_WOUNDED must present the 0 AP Final Choice Panel.")
	assert_true(mgr.perform_extract(), "Guaranteed 0 AP Extract in MORTALLY_WOUNDED must succeed.")
	assert_true(mgr.last_extraction_succeeded)
	assert_true(mgr.perform_end_mortally_wounded_encounter())

	assert_eq(mgr.state, CombatManager.CombatState.VICTORY, "Combat loop must reach VICTORY cleanly.")
	assert_eq(GameState.obols, start_obols + RAT_MUTANT.obol_reward, "Victory must grant enemy Obol reward.")
