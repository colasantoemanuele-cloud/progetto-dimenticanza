extends GutTest

var _combat: CombatManager = null


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	_combat = CombatManager.new()
	add_child_autofree(_combat)
	_combat.rng.seed = 4242


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func _make_test_enemy() -> EnemyData:
	var head: AnatomicalPartData = AnatomicalPartData.new()
	head.part_id = &"head"
	head.name_key = "Head"
	head.slot = GameEnums.AnatomicalSlot.HEAD
	head.max_hp = 10
	head.is_brain_housing = true
	head.weak_resonance_tag = GameEnums.ResonanceTag.KNOWLEDGE
	head.available_intents = [&"CORRUPT_GAZE"]

	var arms: AnatomicalPartData = AnatomicalPartData.new()
	arms.part_id = &"arms"
	arms.name_key = "Arms"
	arms.slot = GameEnums.AnatomicalSlot.UPPER_LIMBS
	arms.max_hp = 10
	arms.weak_resonance_tag = GameEnums.ResonanceTag.PASSION
	arms.available_intents = [&"SLASH"]

	var torso: AnatomicalPartData = AnatomicalPartData.new()
	torso.part_id = &"torso"
	torso.name_key = "Torso"
	torso.slot = GameEnums.AnatomicalSlot.TORSO
	torso.max_hp = 80
	torso.available_intents = [&"DEFEND"]

	var legs: AnatomicalPartData = AnatomicalPartData.new()
	legs.part_id = &"legs"
	legs.name_key = "Legs"
	legs.slot = GameEnums.AnatomicalSlot.LOWER_LIMBS
	legs.max_hp = 10
	legs.weak_resonance_tag = GameEnums.ResonanceTag.SPACE
	legs.available_intents = [&"GRAB"]

	var enemy: EnemyData = EnemyData.new()
	enemy.enemy_id = &"unit_dummy"
	enemy.name_key = "Test Dummy"
	enemy.biology_state = GameEnums.TargetBiologyState.ANIMAL
	enemy.parts = [head, arms, torso, legs]
	enemy.base_distance = GameEnums.CombatDistance.MID
	enemy.obol_reward = 10
	enemy.exo_memory_tag = GameEnums.ResonanceTag.PASSION
	enemy.exo_memory_yield = 10
	return enemy


func _make_kinesis(id: StringName, tag: GameEnums.ResonanceTag, incinerates: bool = false) -> KinesisData:
	var kin: KinesisData = KinesisData.new()
	kin.kinesis_id = id
	kin.name_key = String(id)
	kin.resonance_tag = tag
	kin.ap_cost_minor = 1
	kin.ap_cost_heavy = 2
	kin.buffer_cost = 6
	kin.base_damage = 12
	kin.can_incinerate_corpse = incinerates
	return kin


func test_adr027_fixed_two_ap_reset_and_two_ap_action_rejection() -> void:
	_combat.start_combat(_make_test_enemy())
	assert_eq(_combat.current_ap, 2, "Turn must begin with 2 AP.")

	# Spend 1 AP on Guard -> 1 AP remaining
	assert_true(_combat.perform_guard())
	assert_eq(_combat.current_ap, 1)

	# 2 AP action must be rejected when only 1 AP remains
	assert_false(
		_combat.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO),
		"2 AP action must fail when current_ap == 1."
	)
	assert_eq(_combat.current_ap, 1, "Rejected action must not consume AP.")

	# End turn -> next turn resets cleanly to 2 AP
	_combat.end_player_turn()
	assert_eq(_combat.state, CombatManager.CombatState.PLAYER_TURN)
	assert_eq(_combat.current_ap, 2, "Next turn must reset AP to 2.")


func test_adr027_break_refund_grants_plus_one_ap_strictly_once_per_turn() -> void:
	_combat.start_combat(_make_test_enemy())
	assert_eq(_combat.current_ap, 2)
	assert_false(_combat.break_refund_used_this_turn)

	watch_signals(_combat)

	# 1st break: destroy UPPER_LIMBS (10 HP, telegraphing SLASH) with Light Attack (1 AP, 10 dmg)
	# 2 - 1 + 1 (Break Refund) = 2 AP!
	assert_true(_combat.perform_light_attack(GameEnums.AnatomicalSlot.UPPER_LIMBS))
	assert_true(_combat.break_refund_used_this_turn)
	assert_eq(_combat.current_ap, 2, "First break must refund +1 AP (2 - 1 + 1 = 2).")
	assert_signal_emit_count(_combat, "break_refund_triggered", 1)

	# 2nd break in SAME turn: destroy LOWER_LIMBS (10 HP, telegraphing GRAB) with Light Attack (1 AP)
	# Must NOT grant a second +1 AP -> 2 - 1 = 1 AP!
	assert_true(_combat.perform_light_attack(GameEnums.AnatomicalSlot.LOWER_LIMBS))
	assert_eq(_combat.current_ap, 1, "Second break in the same turn must NOT grant another +1 AP.")
	assert_signal_emit_count(_combat, "break_refund_triggered", 1)

	# End turn -> next turn resets break_refund_used_this_turn
	_combat.end_player_turn()
	assert_false(_combat.break_refund_used_this_turn)


func test_adr027_and_adr009_overcast_zero_ap_resonant_vs_dissonant() -> void:
	_combat.start_combat(_make_test_enemy())

	# Spend all 2 AP first so current_ap == 0
	assert_true(_combat.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO))
	assert_eq(_combat.current_ap, 0, "AP must be 0 before Overcast.")

	var pyro: KinesisData = _make_kinesis(&"pyro", GameEnums.ResonanceTag.PASSION, false)
	var mem_resonant: CoreMemoryData = CoreMemoryData.new()
	mem_resonant.memory_id = &"mem_res"
	mem_resonant.title_key = "Resonant Flame"
	mem_resonant.resonance_tag = GameEnums.ResonanceTag.PASSION
	mem_resonant.forgetfulness_weight = 12.0

	var mem_dissonant: CoreMemoryData = CoreMemoryData.new()
	mem_dissonant.memory_id = &"mem_dis"
	mem_dissonant.title_key = "Cold Memory"
	mem_dissonant.resonance_tag = GameEnums.ResonanceTag.STILLNESS
	mem_dissonant.forgetfulness_weight = 10.0

	GameState.core_memories = [mem_resonant, mem_dissonant]

	var torso_hp_before: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(
		_combat.perform_overcast(mem_resonant, pyro, GameEnums.AnatomicalSlot.TORSO),
		"Overcast must execute even at 0 AP."
	)
	var resonant_damage: int = torso_hp_before - _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(mem_resonant.is_burned, "Overcast must permanently burn chosen Core Memory.")
	assert_almost_eq(MindViceManager.cap_dimenticanza, 12.0, 0.001)
	assert_almost_eq(MindViceManager.livello_corruzione, 0.0, 0.001, "Resonant Overcast must add 0 corruption.")

	# Dissonant Overcast at 0 AP deals lower damage and spikes Corruption + Stress
	var torso_hp_mid: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(_combat.perform_overcast(mem_dissonant, pyro, GameEnums.AnatomicalSlot.TORSO))
	var dissonant_damage: int = torso_hp_mid - _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(mem_dissonant.is_burned)
	assert_gt(resonant_damage, dissonant_damage, "Resonant Overcast must out-damage Dissonant Overcast.")
	assert_almost_eq(MindViceManager.cap_dimenticanza, 22.0, 0.001)
	assert_gt(MindViceManager.livello_corruzione, 0.0, "Dissonant Overcast must spike corruption.")
	assert_gt(MindViceManager.stress_sinaptico, 0.0, "Dissonant Overcast must spike synaptic stress.")

	# Already-burned memory cannot be used again
	assert_false(_combat.perform_overcast(mem_resonant, pyro, GameEnums.AnatomicalSlot.TORSO))


func test_adr011_destroying_head_or_incineration_blocks_extraction() -> void:
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())

	# Before head destruction: extraction succeeds
	assert_true(_combat.is_enemy_brain_intact())
	assert_true(_combat.perform_extract(), "Extraction must succeed while brain is intact.")

	# Destroy HEAD (10 HP, is_brain_housing = true) -> break refund gives +1 AP so we can test Extract immediately
	assert_true(_combat.perform_light_attack(GameEnums.AnatomicalSlot.HEAD))
	assert_false(_combat.is_enemy_brain_intact(), "Brain must be ruined once HEAD is destroyed.")
	assert_false(
		_combat.perform_extract(),
		"EXTRACT must be denied after HEAD destruction (ADR-011)."
	)

	# Fresh enemy: incinerating Kinesis also blocks extraction even if HEAD survives
	_combat.start_combat(_make_test_enemy())
	var pyro_incin: KinesisData = _make_kinesis(&"pyro_incin", GameEnums.ResonanceTag.PASSION, true)
	GameState.add_experience(GameEnums.ResonanceTag.PASSION, 40)
	assert_true(_combat.perform_kinesis(pyro_incin, GameEnums.AnatomicalSlot.TORSO, true))
	assert_false(_combat.is_enemy_brain_intact(), "Incineration must ruin extractable brain tissue.")
	_combat.end_player_turn()
	assert_false(_combat.perform_extract(), "EXTRACT must be denied on incinerated target (ADR-011).")


func test_adr013_lying_intents_distort_display_without_altering_real_intents() -> void:
	_combat.start_combat(_make_test_enemy())
	var real_intents: Dictionary = _combat.ai_controller.get_real_intents()

	# Lucid (100%): displayed intents equal real intents
	assert_false(MindViceManager.is_ui_lying())
	var lucid_display: Dictionary = _combat.get_displayed_intents()
	assert_eq(lucid_display, real_intents, "Lucid displayed intents must match real intents.")

	# Drop Lucidity to 20% (FRACTURED) -> is_ui_lying() == true
	MindViceManager.add_corruption(40.0)
	MindViceManager.add_forgetfulness(40.0)
	assert_true(MindViceManager.is_ui_lying())

	var lying_display: Dictionary = _combat.get_displayed_intents()
	assert_eq(_combat.ai_controller.get_real_intents(), real_intents, "Real intents must never mutate.")
	var found_lie: bool = false
	for slot_key: Variant in real_intents.keys():
		if int(real_intents[slot_key]) != EnemyAIController.PartIntent.NONE:
			if lying_display[slot_key] != real_intents[slot_key]:
				found_lie = true
				break
	assert_true(found_lie, "Fractured state (Lucidity <= 30%) must distort displayed intents.")


func test_collapse_episode_does_not_softlock_turn_loop() -> void:
	MindViceManager.add_corruption(50.0)
	MindViceManager.add_synaptic_stress(50.0)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.COLLAPSE)

	_combat.start_combat(_make_test_enemy())
	assert_true(_combat.collapse_episode_active)
	assert_eq(_combat.current_ap, 1, "Collapse episode reduces AP to 1 without softlocking.")
	assert_true(_combat.perform_guard())
	_combat.end_player_turn()
	assert_eq(_combat.state, CombatManager.CombatState.PLAYER_TURN)
