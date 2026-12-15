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


func test_combat_ui_hides_explicit_intents_and_numeric_enemy_limb_hp() -> void:
	var scene: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	scene.auto_start_demo = true
	scene.default_enemy = RAT_MUTANT
	add_child_autofree(scene)

	# Trigger hover tooltip on Foreclaws & Cranium
	var rig: EnemyAnatomicalRig = scene.get_enemy_rig()
	assert_not_null(rig, "CombatScene must mount modular EnemyAnatomicalRig.")
	rig.part_hovered.emit(GameEnums.AnatomicalSlot.UPPER_LIMBS)

	var snapshot: String = scene.get_visible_ui_text_snapshot()
	assert_false(snapshot.contains("Intent:"), "ADR-027 v2: Combat UI must NEVER display explicit enemy intents.")
	assert_false(snapshot.contains("SLASH"), "ADR-027 v2: Combat UI must NEVER forecast SLASH intent.")
	assert_false(snapshot.contains("CORRUPT GAZE"), "ADR-027 v2: Combat UI must NEVER forecast CORRUPT GAZE intent.")
	assert_false(snapshot.contains("18/18"), "ADR-027 v2: Combat UI must NEVER expose numeric Cranium HP.")
	assert_false(snapshot.contains("20/20"), "ADR-027 v2: Combat UI must NEVER expose numeric Foreclaws HP.")
	assert_false(snapshot.contains("45/45"), "ADR-027 v2: Combat UI must NEVER expose numeric Torso HP.")
	assert_false(snapshot.contains("16/16"), "ADR-027 v2: Combat UI must NEVER expose numeric Hind Legs HP.")

	var tooltip: String = scene.get_aim_tooltip_text()
	assert_true(tooltip.contains("Foreclaws"), "Aim tooltip must show hovered limb name.")
	assert_true(tooltip.contains("Intact"), "Aim tooltip must show descriptive condition instead of HP.")


func test_enemy_anatomical_rig_hides_upper_limbs_and_activates_stump_on_sever() -> void:
	var scene: CombatScene = COMBAT_SCENE.instantiate() as CombatScene
	scene.auto_start_demo = true
	scene.default_enemy = RAT_MUTANT
	add_child_autofree(scene)

	var mgr: CombatManager = scene.get_combat_manager()
	var rig: EnemyAnatomicalRig = scene.get_enemy_rig()

	var upper_layer: TextureRect = rig.get_part_layer(GameEnums.AnatomicalSlot.UPPER_LIMBS)
	var upper_stump: TextureRect = rig.get_stump_overlay(GameEnums.AnatomicalSlot.UPPER_LIMBS)
	assert_not_null(upper_layer)
	assert_not_null(upper_stump)
	assert_true(upper_layer.visible, "Upper limbs sprite must be visible before dismemberment.")
	assert_false(upper_stump.visible, "Upper limbs bloody stump must be hidden while intact.")

	# Sever Foreclaws (20 HP, 1 armor) using Arterial Rupture (2 AP, 18 * 1.65 = 30 dmg -> instant sever!)
	var hemato: KinesisData = GameState.unlocked_kinesis[0]
	var arterial_rupture: KinesisSpellData = hemato.spells[2]
	assert_true(mgr.perform_kinesis_spell(hemato, arterial_rupture, GameEnums.AnatomicalSlot.UPPER_LIMBS))
	assert_false(mgr.is_part_alive(GameEnums.AnatomicalSlot.UPPER_LIMBS))

	assert_false(upper_layer.visible, "Severing UPPER_LIMBS must hide the upper limbs sprite layer immediately.")
	assert_true(upper_stump.visible, "Severing UPPER_LIMBS must reveal the bloody shoulder stump overlay.")
	assert_true(mgr.break_refund_used_this_turn, "Severing UPPER_LIMBS must grant Break Refund (+1 AP).")
	assert_eq(mgr.current_ap, 1)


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
	assert_eq(mgr.runtime_parts.size(), 4)
	assert_eq(mgr.current_ap, 2)

	var start_obols: int = GameState.obols

	# Turn 1: Extract from Animal rat (1 AP) + Telekinesis Kinetic Snap on Hind Legs (SPACE weakness -> Break Refund +1 AP!)
	assert_true(mgr.perform_extract(), "Demo Druid band must extract cleanly from Animal rat.")
	var tele_kinesis: KinesisData = GameState.unlocked_kinesis[1]
	assert_true(mgr.perform_kinesis_spell(tele_kinesis, tele_kinesis.spells[0], GameEnums.AnatomicalSlot.LOWER_LIMBS))
	assert_true(mgr.break_refund_used_this_turn, "Exploiting SPACE weakness must trigger Break Refund.")
	assert_false(mgr.is_part_alive(GameEnums.AnatomicalSlot.LOWER_LIMBS), "Hind Legs (16 HP) must be severed by 1.5x weakness hit.")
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
	while mgr.state == CombatManager.CombatState.PLAYER_TURN and safety_turns < 10:
		safety_turns += 1
		if mgr.current_ap >= 2:
			mgr.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO)
		elif mgr.current_ap >= 1:
			mgr.perform_light_attack(GameEnums.AnatomicalSlot.TORSO)
		if mgr.state == CombatManager.CombatState.PLAYER_TURN:
			mgr.end_player_turn()

	assert_eq(mgr.state, CombatManager.CombatState.VICTORY, "Combat loop must reach VICTORY cleanly.")
	assert_eq(GameState.obols, start_obols + RAT_MUTANT.obol_reward, "Victory must grant enemy Obol reward.")
