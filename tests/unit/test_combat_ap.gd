extends GutTest

var _combat: CombatManager = null


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")
	_combat = CombatManager.new()
	add_child_autofree(_combat)
	_combat.rng.seed = 4242


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")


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
	arms.available_intents = [&"DEFEND"]  # Non-offensive intent to prove ADR-027 v2 triggers Break Refund on ANY severing!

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

	assert_true(_combat.perform_guard())
	assert_eq(_combat.current_ap, 1)

	assert_false(
		_combat.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO),
		"2 AP action must fail when current_ap == 1."
	)
	assert_eq(_combat.current_ap, 1, "Rejected action must not consume AP.")

	_combat.end_player_turn()
	assert_eq(_combat.state, CombatManager.CombatState.PLAYER_TURN)
	assert_eq(_combat.current_ap, 2, "Next turn must reset AP to 2.")


func test_adr027_v2_break_refund_on_limb_mutilation_and_resonance_max_once_per_turn() -> void:
	_combat.start_combat(_make_test_enemy())
	assert_eq(_combat.current_ap, 2)
	assert_false(_combat.break_refund_used_this_turn)

	watch_signals(_combat)

	# 1st break: sever UPPER_LIMBS (10 HP, non-offensive DEFEND) with Light Attack (1 AP)
	# Under ADR-027 v2, severing ANY anatomical part triggers Break Refund (+1 AP)!
	assert_true(_combat.perform_light_attack(GameEnums.AnatomicalSlot.UPPER_LIMBS))
	assert_true(_combat.break_refund_used_this_turn)
	assert_eq(_combat.current_ap, 2, "First limb severing must refund +1 AP (2 - 1 + 1 = 2).")
	assert_signal_emit_count(_combat, "break_refund_triggered", 1)

	# 2nd break in SAME turn: sever LOWER_LIMBS -> MUST NOT refund a second +1 AP!
	assert_true(_combat.perform_light_attack(GameEnums.AnatomicalSlot.LOWER_LIMBS))
	assert_eq(_combat.current_ap, 1, "Second break in the same turn must NOT grant another +1 AP.")
	assert_signal_emit_count(_combat, "break_refund_triggered", 1)

	# Next turn resets break_refund_used_this_turn and allows Break Refund on Resonance vulnerability
	_combat.end_player_turn()
	assert_false(_combat.break_refund_used_this_turn)
	var know_kin: KinesisData = _make_kinesis(&"know_test", GameEnums.ResonanceTag.KNOWLEDGE, false)
	GameState.add_experience(GameEnums.ResonanceTag.KNOWLEDGE, 20)
	assert_true(_combat.perform_kinesis(know_kin, GameEnums.AnatomicalSlot.HEAD, false))
	assert_true(_combat.break_refund_used_this_turn, "Resonance vulnerability hit must trigger Break Refund.")
	assert_eq(_combat.current_ap, 2, "Resonance weakness Break Refund restores +1 AP.")


func test_adr027_v2_hematokinesis_four_distinct_spells() -> void:
	var hemato: KinesisData = VerticalSliceBootstrap.build_hematokinesis()
	assert_eq(hemato.spells.size(), 4, "Hematokinesis grimoire must define 4 distinct spells.")

	GameState.add_experience(GameEnums.ResonanceTag.AFFECTION, 80)
	_combat.start_combat(_make_test_enemy(), 100)
	# Lower player HP to verify Coagulate & Crimson Siphon healing
	_combat.player_hp = 60

	# 1. Blood Lance (1 AP): piercing damage + applies bleed on TORSO
	var blood_lance: KinesisSpellData = hemato.spells[0]
	assert_eq(blood_lance.spell_id, &"blood_lance")
	var torso_before: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(_combat.perform_kinesis_spell(hemato, blood_lance, GameEnums.AnatomicalSlot.TORSO))
	assert_lt(_combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO), torso_before, "Blood Lance must damage target.")
	assert_true(_combat.is_part_bleeding(GameEnums.AnatomicalSlot.TORSO), "Blood Lance must inflict Bleed.")
	assert_eq(_combat.current_ap, 1)

	# 2. Coagulate (1 AP, self-target): heals HP + grants temporary self armor
	var coagulate: KinesisSpellData = hemato.spells[1]
	assert_eq(coagulate.spell_id, &"coagulate")
	assert_false(coagulate.requires_target, "Coagulate must be a self-target spell.")
	var hp_before_coag: int = _combat.player_hp
	assert_true(_combat.perform_kinesis_spell(hemato, coagulate))
	assert_gt(_combat.player_hp, hp_before_coag, "Coagulate must restore player HP.")
	assert_gt(_combat.player_bonus_armor, 0, "Coagulate must grant temporary armor.")
	assert_eq(_combat.current_ap, 0)

	# Next turn -> 2 AP
	_combat.end_player_turn()
	assert_eq(_combat.current_ap, 2)

	# 3. Arterial Rupture (2 AP): high sever multiplier destroys UPPER_LIMBS (10 HP) & triggers Break Refund!
	var arterial: KinesisSpellData = hemato.spells[2]
	assert_eq(arterial.spell_id, &"arterial_rupture")
	assert_eq(arterial.ap_cost, 2)
	assert_gt(arterial.sever_multiplier, 1.3)
	assert_true(_combat.perform_kinesis_spell(hemato, arterial, GameEnums.AnatomicalSlot.UPPER_LIMBS))
	assert_false(_combat.is_part_alive(GameEnums.AnatomicalSlot.UPPER_LIMBS), "Arterial Rupture must sever limb.")
	assert_eq(_combat.current_ap, 1, "Severing limb via Arterial Rupture grants +1 AP Break Refund (2 - 2 + 1 = 1).")

	# 4. Crimson Siphon (1 AP): damages target, drains life, AND adds Corruption
	var siphon: KinesisSpellData = hemato.spells[3]
	assert_eq(siphon.spell_id, &"crimson_siphon")
	_combat.player_hp = 70
	var cor_before: float = MindViceManager.livello_corruzione
	var torso_mid: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(_combat.perform_kinesis_spell(hemato, siphon, GameEnums.AnatomicalSlot.TORSO))
	assert_lt(_combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO), torso_mid, "Crimson Siphon must damage target.")
	assert_gt(_combat.player_hp, 70, "Crimson Siphon must drain vitality into player.")
	assert_gt(MindViceManager.livello_corruzione, cor_before, "Crimson Siphon must add Corruption.")


func test_adr027_v2_descriptive_part_states_and_fractured_hallucination() -> void:
	_combat.start_combat(_make_test_enemy())

	# Full HP -> Intact (no numeric HP!)
	var state_intact: String = _combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO)
	assert_eq(state_intact, "Intact")
	assert_false(state_intact.contains("/"), "Descriptive state must never expose numeric HP.")

	# Damage TORSO to ~55% -> Bruised / Bleeding
	_combat.part_hp[GameEnums.AnatomicalSlot.TORSO] = 44
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO), "Bruised / Bleeding")

	# Damage TORSO to ~20% -> Mangled / Hanging
	_combat.part_hp[GameEnums.AnatomicalSlot.TORSO] = 16
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO), "Mangled / Hanging")

	# Below 30% Lucidity (FRACTURED) -> hallucinates distorted descriptions & unstable limb names!
	MindViceManager.add_corruption(40.0)
	MindViceManager.add_forgetfulness(40.0)
	assert_true(MindViceManager.is_ui_lying())
	var halluc_state: String = _combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO)
	var halluc_name: String = _combat.get_observed_part_name(GameEnums.AnatomicalSlot.TORSO)
	assert_ne(halluc_state, "Mangled / Hanging", "FRACTURED state must hallucinate anatomical condition.")
	assert_ne(halluc_name, "Torso", "FRACTURED state must hallucinate unstable limb names.")

	# Severed part still resolves cleanly as Severed (and translates cleanly in IT)
	_combat.part_hp[GameEnums.AnatomicalSlot.UPPER_LIMBS] = 0
	_combat.get_part(GameEnums.AnatomicalSlot.UPPER_LIMBS).is_destroyed = true
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.UPPER_LIMBS), "Severed")
	LocalizationManager.set_locale("it")
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.UPPER_LIMBS), "Reciso")
	MindViceManager.reset_for_new_run()
	_combat.part_hp[GameEnums.AnatomicalSlot.HEAD] = _combat.get_part(GameEnums.AnatomicalSlot.HEAD).max_hp
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.HEAD), "Intatto")
	LocalizationManager.set_locale("en")


func test_adr027_and_adr009_overcast_zero_ap_resonant_vs_dissonant() -> void:
	_combat.start_combat(_make_test_enemy())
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
	assert_true(_combat.perform_overcast(mem_resonant, pyro, GameEnums.AnatomicalSlot.TORSO))
	var resonant_damage: int = torso_hp_before - _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(mem_resonant.is_burned)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 12.0, 0.001)
	assert_almost_eq(MindViceManager.livello_corruzione, 0.0, 0.001)

	var torso_hp_mid: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(_combat.perform_overcast(mem_dissonant, pyro, GameEnums.AnatomicalSlot.TORSO))
	var dissonant_damage: int = torso_hp_mid - _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(mem_dissonant.is_burned)
	assert_gt(resonant_damage, dissonant_damage)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 22.0, 0.001)
	assert_gt(MindViceManager.livello_corruzione, 0.0)
	assert_gt(MindViceManager.stress_sinaptico, 0.0)
	assert_false(_combat.perform_overcast(mem_resonant, pyro, GameEnums.AnatomicalSlot.TORSO))


func test_adr011_destroying_head_or_incineration_blocks_extraction() -> void:
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())

	assert_true(_combat.is_enemy_brain_intact())
	assert_true(_combat.perform_extract(), "Extraction must succeed while brain is intact.")

	assert_true(_combat.perform_light_attack(GameEnums.AnatomicalSlot.HEAD))
	assert_false(_combat.is_enemy_brain_intact(), "Brain must be ruined once HEAD is destroyed.")
	assert_false(_combat.perform_extract(), "EXTRACT must be denied after HEAD destruction (ADR-011).")

	_combat.start_combat(_make_test_enemy())
	var pyro_incin: KinesisData = _make_kinesis(&"pyro_incin", GameEnums.ResonanceTag.PASSION, true)
	GameState.add_experience(GameEnums.ResonanceTag.PASSION, 40)
	assert_true(_combat.perform_kinesis(pyro_incin, GameEnums.AnatomicalSlot.TORSO, true))
	assert_false(_combat.is_enemy_brain_intact(), "Incineration must ruin extractable brain tissue.")
	_combat.end_player_turn()
	assert_false(_combat.perform_extract(), "EXTRACT must be denied on incinerated target (ADR-011).")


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
