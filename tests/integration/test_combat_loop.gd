extends GutTest

const COMBAT_SCENE: PackedScene = preload("res://scenes/combat/combat_scene.tscn")
const RAT_MUTANT: EnemyData = preload("res://data/enemies/test_rat_mutant.tres")


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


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

	# Turn 1: Extract from Animal rat (1 AP) + Telekinesis on Hind Legs (SPACE weakness -> Break Refund +1 AP!)
	assert_true(mgr.perform_extract(), "Demo Druid band must extract cleanly from Animal rat.")
	var tele_kinesis: KinesisData = GameState.unlocked_kinesis[1]
	assert_true(mgr.perform_kinesis(tele_kinesis, GameEnums.AnatomicalSlot.LOWER_LIMBS, false))
	assert_true(mgr.break_refund_used_this_turn, "Exploiting SPACE weakness must trigger Break Refund.")
	assert_false(mgr.is_part_alive(GameEnums.AnatomicalSlot.LOWER_LIMBS), "Hind Legs (16 HP) must be destroyed by 1.5x weakness hit.")
	assert_eq(mgr.current_ap, 1, "Break refund restores +1 AP.")

	# Spend last AP on Guard, then execute 0 AP Resonant Overcast with Pyrokinesis on Bloated Torso (PASSION weak!)
	assert_true(mgr.perform_guard())
	assert_eq(mgr.current_ap, 0)

	var pyro_kinesis: KinesisData = GameState.unlocked_kinesis[0]
	var passion_mem: CoreMemoryData = GameState.core_memories[2]
	assert_eq(passion_mem.resonance_tag, GameEnums.ResonanceTag.PASSION)
	assert_true(mgr.perform_overcast(passion_mem, pyro_kinesis, GameEnums.AnatomicalSlot.TORSO))
	assert_true(passion_mem.is_burned)
	assert_gt(MindViceManager.cap_dimenticanza, 0.0)

	# If Torso already fell to Resonant Weakness Overcast, Victory is achieved immediately;
	# otherwise advance turns cleanly until Victory.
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
	assert_eq(GameState.obols, RAT_MUTANT.obol_reward, "Victory must grant enemy Obol reward.")
	assert_false(mgr.is_enemy_brain_intact(), "Pyrokinesis Overcast incinerated target (ADR-011).")
