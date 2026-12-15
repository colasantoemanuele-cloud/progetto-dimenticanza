extends GutTest

var _combat: CombatManager = null


func before_each() -> void:
	GameState.reset_state()
	GameState.is_kinesis_awakened = true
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
	head.evasion_penalty = -0.60
	head.is_brain_housing = true
	head.weak_resonance_tag = GameEnums.ResonanceTag.KNOWLEDGE
	head.available_intents = []

	var left_arm: AnatomicalPartData = AnatomicalPartData.new()
	left_arm.part_id = &"left_arm"
	left_arm.name_key = "Left Arm"
	left_arm.slot = GameEnums.AnatomicalSlot.LEFT_ARM
	left_arm.max_hp = 10
	left_arm.evasion_penalty = -0.10
	left_arm.weak_resonance_tag = GameEnums.ResonanceTag.PASSION
	left_arm.available_intents = [&"SLASH"]

	var right_arm: AnatomicalPartData = AnatomicalPartData.new()
	right_arm.part_id = &"right_arm"
	right_arm.name_key = "Right Arm"
	right_arm.slot = GameEnums.AnatomicalSlot.RIGHT_ARM
	right_arm.max_hp = 10
	right_arm.evasion_penalty = -0.10
	right_arm.available_intents = [&"SLASH"]

	var torso: AnatomicalPartData = AnatomicalPartData.new()
	torso.part_id = &"torso"
	torso.name_key = "Torso"
	torso.slot = GameEnums.AnatomicalSlot.TORSO
	torso.max_hp = 80
	torso.evasion_penalty = 0.0
	torso.available_intents = [&"DEFEND"]

	var left_leg: AnatomicalPartData = AnatomicalPartData.new()
	left_leg.part_id = &"left_leg"
	left_leg.name_key = "Left Leg"
	left_leg.slot = GameEnums.AnatomicalSlot.LEFT_LEG
	left_leg.max_hp = 10
	left_leg.evasion_penalty = -0.05
	left_leg.weak_resonance_tag = GameEnums.ResonanceTag.SPACE
	left_leg.available_intents = [&"DEFEND"]

	var right_leg: AnatomicalPartData = AnatomicalPartData.new()
	right_leg.part_id = &"right_leg"
	right_leg.name_key = "Right Leg"
	right_leg.slot = GameEnums.AnatomicalSlot.RIGHT_LEG
	right_leg.max_hp = 10
	right_leg.evasion_penalty = -0.05
	right_leg.weak_resonance_tag = GameEnums.ResonanceTag.SPACE
	right_leg.available_intents = [&"DEFEND"]

	var enemy: EnemyData = EnemyData.new()
	enemy.enemy_id = &"unit_dummy"
	enemy.name_key = "Test Dummy"
	enemy.biology_state = GameEnums.TargetBiologyState.ANIMAL
	enemy.parts = [head, left_arm, right_arm, torso, left_leg, right_leg]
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


func _make_sure_hit_spell(id: StringName, damage: int, ap_cost: int = 1, sever_mult: float = 1.0) -> KinesisSpellData:
	var sp: KinesisSpellData = KinesisSpellData.new()
	sp.spell_id = id
	sp.name_key = String(id)
	sp.ap_cost = ap_cost
	sp.buffer_cost = 0
	sp.base_damage = damage
	sp.sever_multiplier = sever_mult
	sp.base_accuracy = 1.0
	sp.is_sure_hit = true
	sp.requires_target = true
	return sp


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


func test_w08c_six_independent_anatomical_slots_single_limb_dismemberment() -> void:
	_combat.start_combat(_make_test_enemy())
	assert_eq(_combat.runtime_parts.size(), 6, "Enemy must expose 6 independent anatomical parts.")

	var kin: KinesisData = _make_kinesis(&"test_kin", GameEnums.ResonanceTag.AFFECTION)
	var sure_cut: KinesisSpellData = _make_sure_hit_spell(&"sure_cut", 14, 1, 1.0)

	# Sever LEFT_ARM -> RIGHT_ARM must remain completely intact!
	assert_true(_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_false(_combat.is_part_alive(GameEnums.AnatomicalSlot.LEFT_ARM), "LEFT_ARM must be severed.")
	assert_true(_combat.is_part_alive(GameEnums.AnatomicalSlot.RIGHT_ARM), "RIGHT_ARM must remain intact when only LEFT_ARM is struck.")
	assert_eq(_combat.get_part_hp(GameEnums.AnatomicalSlot.RIGHT_ARM), 10)

	# Sever LEFT_LEG -> RIGHT_LEG must remain completely intact!
	assert_true(_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.LEFT_LEG))
	assert_false(_combat.is_part_alive(GameEnums.AnatomicalSlot.LEFT_LEG), "LEFT_LEG must be severed.")
	assert_true(_combat.is_part_alive(GameEnums.AnatomicalSlot.RIGHT_LEG), "RIGHT_LEG must remain intact when only LEFT_LEG is struck.")
	assert_true(_combat.is_enemy_staggered(), "Severing 1 leg must set STAGGERED state.")
	assert_false(_combat.is_enemy_prone(), "1 leg intact must not be PRONE yet.")


func test_w08c_accuracy_miss_prone_head_synergy_and_enemy_miss() -> void:
	_combat.start_combat(_make_test_enemy())

	# 1. Standing HEAD hit chance is very low (~0.25) and qualitative tag is [VERY HARD]
	var head_chance_standing: float = _combat.calculate_player_hit_chance(GameEnums.AnatomicalSlot.HEAD, CombatManager.LIGHT_ATTACK_ACCURACY, false)
	assert_almost_eq(head_chance_standing, 0.25, 0.001, "Standing HEAD accuracy must be 0.85 - 0.60 = 0.25.")
	assert_eq(_combat.get_qualitative_accuracy_key(GameEnums.AnatomicalSlot.HEAD, CombatManager.LIGHT_ATTACK_ACCURACY, false), "COMBAT_ACC_VERY_HARD")

	# Verify deterministic misses occur when attacking standing HEAD with seeded RNG
	var head_misses: int = 0
	var head_hits: int = 0
	for trial: int in range(30):
		_combat.rng.seed = 1000 + trial
		_combat.start_combat(_make_test_enemy())
		_combat.perform_light_attack(GameEnums.AnatomicalSlot.HEAD)
		if _combat.last_action_hit:
			head_hits += 1
		else:
			head_misses += 1
	assert_gt(head_misses, head_hits, "Standing HEAD shots must miss far more often than they hit.")

	# 2. Severing 1 leg -> STAGGERED (+0.25 HEAD accuracy); severing 2 legs -> PRONE (+0.65 -> 0.90 [EXPOSED]!)
	_combat.start_combat(_make_test_enemy())
	var kin: KinesisData = _make_kinesis(&"leg_kin", GameEnums.ResonanceTag.SPACE)
	var sure_hit: KinesisSpellData = _make_sure_hit_spell(&"leg_cut", 14, 1, 1.0)
	assert_true(_combat.perform_kinesis_spell(kin, sure_hit, GameEnums.AnatomicalSlot.LEFT_LEG))
	assert_almost_eq(
		_combat.calculate_player_hit_chance(GameEnums.AnatomicalSlot.HEAD, CombatManager.LIGHT_ATTACK_ACCURACY, false),
		0.50,
		0.001,
		"1 severed leg (STAGGERED) must add +0.25 HEAD accuracy."
	)
	assert_true(_combat.perform_kinesis_spell(kin, sure_hit, GameEnums.AnatomicalSlot.RIGHT_LEG))
	assert_true(_combat.is_enemy_prone(), "Both legs severed must apply PRONE.")
	var head_chance_prone: float = _combat.calculate_player_hit_chance(GameEnums.AnatomicalSlot.HEAD, CombatManager.LIGHT_ATTACK_ACCURACY, false)
	assert_almost_eq(head_chance_prone, 0.90, 0.001, "PRONE must raise HEAD accuracy to 0.90.")
	assert_eq(_combat.get_qualitative_accuracy_key(GameEnums.AnatomicalSlot.HEAD, CombatManager.LIGHT_ATTACK_ACCURACY, false), "COMBAT_ACC_EXPOSED")

	# 3. Enemy attacks can miss (especially with GUARD + FAR distance)
	var enemy_misses: int = 0
	for trial: int in range(25):
		_combat.rng.seed = 5000 + trial
		_combat.start_combat(_make_test_enemy())
		_combat.perform_change_distance(GameEnums.CombatDistance.FAR)
		_combat.perform_guard()
		var hp_before: int = _combat.player_hp
		_combat.end_player_turn()
		if _combat.player_hp == hp_before:
			enemy_misses += 1
	assert_gt(enemy_misses, 0, "Enemy attacks must be able to MISS against guarded/distant player.")


func test_w08c_lethal_decapitation_and_incapacitated_tactical_choices() -> void:
	# 1. Lethal Decapitation kills immediately and permanently blocks Extraction!
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())
	watch_signals(_combat)

	var kin: KinesisData = _make_kinesis(&"decap_kin", GameEnums.ResonanceTag.KNOWLEDGE)
	var sure_decap: KinesisSpellData = _make_sure_hit_spell(&"sure_decap", 16, 1, 1.0)
	assert_true(_combat.perform_kinesis_spell(kin, sure_decap, GameEnums.AnatomicalSlot.HEAD))
	assert_eq(_combat.state, CombatManager.CombatState.VICTORY, "Destroying mortal brain-housing HEAD must immediately kill enemy.")
	assert_signal_emitted(_combat, "enemy_decapitated")
	assert_false(_combat.is_enemy_brain_intact(), "Decapitation must ruin brain and block Extraction.")
	assert_false(_combat.perform_extract(), "Extraction must fail after decapitation.")

	# 2. Severing BOTH offensive arms (while Head & Torso intact) triggers ENEMY_INCAPACITATED!
	_combat.start_combat(_make_test_enemy())
	var obols_before: int = GameState.obols
	var sure_limb: KinesisSpellData = _make_sure_hit_spell(&"sure_limb", 14, 1, 1.0)
	assert_true(_combat.perform_kinesis_spell(kin, sure_limb, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_eq(_combat.state, CombatManager.CombatState.PLAYER_TURN, "1 arm remaining must keep combat active.")
	assert_true(_combat.perform_kinesis_spell(kin, sure_limb, GameEnums.AnatomicalSlot.RIGHT_ARM))
	assert_eq(_combat.state, CombatManager.CombatState.ENEMY_INCAPACITATED, "Severing all offensive limbs must enter ENEMY_INCAPACITATED.")
	assert_true(_combat.is_part_alive(GameEnums.AnatomicalSlot.TORSO), "Torso must still be intact on entering ENEMY_INCAPACITATED.")

	# 0 AP safe Extract while incapacitated, then Finish Off -> VICTORY preserving intact brain!
	assert_true(_combat.perform_extract(), "0 AP Extract must work on incapacitated compatible living target.")
	assert_false(_combat.perform_extract(), "Cannot extract twice from same incapacitated target.")
	assert_true(_combat.perform_finish_off(), "0 AP Finish Off must end incapacitated encounter in VICTORY.")
	assert_eq(_combat.state, CombatManager.CombatState.VICTORY)
	assert_true(_combat.is_enemy_brain_intact(), "Finish Off must preserve intact brain.")
	assert_eq(GameState.obols, obols_before + 10)

	# 3. Verify [LEAVE IT] option from ENEMY_INCAPACITATED ends encounter cleanly as SPARED_INCAPACITATED (not FLED!)
	_combat.start_combat(_make_test_enemy())
	assert_true(_combat.perform_kinesis_spell(kin, sure_limb, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_true(_combat.perform_kinesis_spell(kin, sure_limb, GameEnums.AnatomicalSlot.RIGHT_ARM))
	assert_eq(_combat.state, CombatManager.CombatState.ENEMY_INCAPACITATED)
	assert_true(_combat.perform_leave_it(), "0 AP Leave It must spare incapacitated creature.")
	assert_eq(_combat.state, CombatManager.CombatState.SPARED_INCAPACITATED)


func test_w08d_torso_zero_with_intact_head_opens_mortally_wounded_extraction_window() -> void:
	# 1. Druid (LIMBIC_PREVERBAL): destroying TORSO while HEAD intact -> MORTALLY_WOUNDED -> 100% Extract -> Finish Off -> VICTORY
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())
	var kin: KinesisData = _make_kinesis(&"torso_kin", GameEnums.ResonanceTag.PASSION)
	var heavy_sure: KinesisSpellData = _make_sure_hit_spell(&"torso_kill", 95, 1, 1.0)
	assert_true(_combat.perform_kinesis_spell(kin, heavy_sure, GameEnums.AnatomicalSlot.TORSO))
	assert_eq(_combat.state, CombatManager.CombatState.MORTALLY_WOUNDED, "TORSO == 0 with intact HEAD must enter MORTALLY_WOUNDED.")
	assert_almost_eq(_combat.get_extraction_success_chance(), 1.0, 0.001, "MORTALLY_WOUNDED extraction must be 100% guaranteed.")

	var exo_before: int = GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION)
	assert_true(_combat.perform_extract(), "0 AP Extract must succeed 100% in MORTALLY_WOUNDED.")
	assert_true(_combat.last_extraction_succeeded)
	assert_gt(GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION), exo_before)
	assert_true(_combat.perform_end_mortally_wounded_encounter())
	assert_eq(_combat.state, CombatManager.CombatState.VICTORY)

	# 2. Necromancer (POST_MORTEM): Finish Off converts to FRESH_CORPSE & keeps window open for guaranteed Post-Mortem Extract!
	GameState.reset_state()
	GameState.is_kinesis_awakened = true
	GameState.set_extraction_band(GameEnums.ExtractionBand.POST_MORTEM)
	_combat.start_combat(_make_test_enemy())
	assert_true(_combat.perform_kinesis_spell(kin, heavy_sure, GameEnums.AnatomicalSlot.TORSO))
	assert_eq(_combat.state, CombatManager.CombatState.MORTALLY_WOUNDED)
	assert_false(_combat.perform_extract(), "Necromancer cannot extract before Finish Off turns target into FRESH_CORPSE.")
	assert_true(_combat.perform_finish_off(), "Finish Off must prepare FRESH_CORPSE for Post-Mortem Necromancer.")
	assert_eq(_combat.state, CombatManager.CombatState.MORTALLY_WOUNDED, "Necromancer must get Post-Mortem extraction window before closing.")
	assert_eq(_combat.enemy_data.biology_state, GameEnums.TargetBiologyState.FRESH_CORPSE)
	assert_true(_combat.perform_extract(), "Post-Mortem extraction must succeed 100% on FRESH_CORPSE.")
	assert_true(_combat.last_extraction_succeeded)
	assert_true(_combat.perform_end_mortally_wounded_encounter())
	assert_eq(_combat.state, CombatManager.CombatState.VICTORY)


func test_w08d_dynamic_extraction_probability_active_vs_helpless() -> void:
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())

	# 1. Healthy intact enemy in active combat -> 0.25 base (RESISTING — LOW)
	assert_almost_eq(_combat.get_extraction_success_chance(), 0.25, 0.001, "Healthy active enemy extraction chance must be 0.25.")
	assert_eq(ExtractionSystem.get_extraction_odds_label_key(0.25), "COMBAT_EXT_CHANCE_LOW")

	# Seeded trials on healthy enemy must resist frequently, spend AP, yield 0 exo, and add +5 Stress
	var resisted_count: int = 0
	var success_count: int = 0
	for trial: int in range(25):
		GameState.reset_state()
		MindViceManager.reset_for_new_run()
		GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
		_combat.rng.seed = 9000 + trial
		_combat.start_combat(_make_test_enemy())
		var stress_before: float = MindViceManager.stress_sinaptico
		assert_true(_combat.perform_extract())
		assert_eq(_combat.current_ap, 1, "Active Extraction must spend 1 AP whether succeeded or resisted.")
		if _combat.last_extraction_succeeded:
			success_count += 1
		else:
			resisted_count += 1
			assert_eq(GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION), 0, "Resisted extraction must yield 0 Exo-Memory.")
			assert_almost_eq(MindViceManager.stress_sinaptico, stress_before + CombatManager.EXTRACTION_FAIL_STRESS_PENALTY, 0.001)
	assert_gt(resisted_count, success_count, "Healthy enemy at 0.25 odds must resist more often than succeed.")

	# 2. Mutilating legs + arms scales odds upward, clamped at 0.85 max in active combat
	GameState.reset_state()
	GameState.is_kinesis_awakened = true
	MindViceManager.reset_for_new_run()
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())
	var kin: KinesisData = _make_kinesis(&"ext_kin", GameEnums.ResonanceTag.SPACE)
	var sure_cut: KinesisSpellData = _make_sure_hit_spell(&"sure_cut", 14, 1, 1.0)
	_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.LEFT_LEG)
	# 1 leg severed (+0.15) + STAGGERED (+0.10) = 0.50
	assert_almost_eq(_combat.get_extraction_success_chance(), 0.50, 0.001)
	_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.RIGHT_LEG)
	# 2 legs severed (+0.30) + PRONE (+0.25) = 0.80
	assert_almost_eq(_combat.get_extraction_success_chance(), 0.80, 0.001)
	_combat.end_player_turn()
	_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.LEFT_ARM)
	# 3 limbs severed + PRONE -> clamped to 0.85 max while enemy can still act!
	assert_almost_eq(_combat.get_extraction_success_chance(), 0.85, 0.001, "Active combat extraction chance must cap at 0.85.")
	assert_eq(ExtractionSystem.get_extraction_odds_label_key(0.85), "COMBAT_EXT_CHANCE_HIGH")

	# Sever final offensive arm -> ENEMY_INCAPACITATED -> 1.0 GUARANTEED!
	_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.RIGHT_ARM)
	assert_eq(_combat.state, CombatManager.CombatState.ENEMY_INCAPACITATED)
	assert_almost_eq(_combat.get_extraction_success_chance(), 1.0, 0.001)
	assert_eq(ExtractionSystem.get_extraction_odds_label_key(1.0), "COMBAT_EXT_CHANCE_GUARANTEED")


func test_adr027_v2_break_refund_on_limb_mutilation_and_resonance_max_once_per_turn() -> void:
	_combat.start_combat(_make_test_enemy())
	assert_eq(_combat.current_ap, 2)
	assert_false(_combat.break_refund_used_this_turn)

	watch_signals(_combat)
	var kin: KinesisData = _make_kinesis(&"brk_kin", GameEnums.ResonanceTag.AFFECTION)
	var sure_cut: KinesisSpellData = _make_sure_hit_spell(&"sure_cut", 12, 1, 1.0)

	# 1st break: sever LEFT_LEG (non-offensive DEFEND) -> Break Refund +1 AP (2 - 1 + 1 = 2)
	assert_true(_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.LEFT_LEG))
	assert_true(_combat.break_refund_used_this_turn)
	assert_eq(_combat.current_ap, 2, "First limb severing must refund +1 AP.")
	assert_signal_emit_count(_combat, "break_refund_triggered", 1)

	# 2nd break in SAME turn: sever RIGHT_LEG -> MUST NOT refund a second +1 AP!
	assert_true(_combat.perform_kinesis_spell(kin, sure_cut, GameEnums.AnatomicalSlot.RIGHT_LEG))
	assert_eq(_combat.current_ap, 1, "Second break in the same turn must NOT grant another +1 AP.")
	assert_signal_emit_count(_combat, "break_refund_triggered", 1)

	# Next turn resets break_refund_used_this_turn and allows Break Refund on Resonance vulnerability
	_combat.end_player_turn()
	assert_false(_combat.break_refund_used_this_turn)
	var passion_kin: KinesisData = _make_kinesis(&"pass_test", GameEnums.ResonanceTag.PASSION, false)
	var sure_weak: KinesisSpellData = _make_sure_hit_spell(&"sure_weak", 4, 1, 1.0)
	assert_true(_combat.perform_kinesis_spell(passion_kin, sure_weak, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_true(_combat.break_refund_used_this_turn, "Resonance vulnerability hit must trigger Break Refund.")
	assert_eq(_combat.current_ap, 2, "Resonance weakness Break Refund restores +1 AP.")


func test_adr027_v2_hematokinesis_four_distinct_spells() -> void:
	var hemato: KinesisData = VerticalSliceBootstrap.build_hematokinesis()
	assert_eq(hemato.spells.size(), 4, "Hematokinesis grimoire must define 4 distinct spells.")

	GameState.add_experience(GameEnums.ResonanceTag.AFFECTION, 80)
	_combat.start_combat(_make_test_enemy(), 100)
	_combat.player_hp = 60

	# Use sure-hit copies or guaranteed-hit seed to test all 4 spell payloads deterministically
	var blood_lance: KinesisSpellData = hemato.spells[0].duplicate(true) as KinesisSpellData
	blood_lance.is_sure_hit = true
	var torso_before: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(_combat.perform_kinesis_spell(hemato, blood_lance, GameEnums.AnatomicalSlot.TORSO))
	assert_lt(_combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO), torso_before, "Blood Lance must damage target.")
	assert_true(_combat.is_part_bleeding(GameEnums.AnatomicalSlot.TORSO), "Blood Lance must inflict Bleed.")
	assert_eq(_combat.current_ap, 1)

	# 2. Coagulate (1 AP, self-target, naturally is_sure_hit = true)
	var coagulate: KinesisSpellData = hemato.spells[1]
	assert_eq(coagulate.spell_id, &"coagulate")
	assert_true(coagulate.is_sure_hit, "Coagulate must be sure-hit.")
	assert_false(coagulate.requires_target, "Coagulate must be a self-target spell.")
	var hp_before_coag: int = _combat.player_hp
	assert_true(_combat.perform_kinesis_spell(hemato, coagulate))
	assert_gt(_combat.player_hp, hp_before_coag, "Coagulate must restore player HP.")
	assert_gt(_combat.player_bonus_armor, 0, "Coagulate must grant temporary armor.")
	assert_eq(_combat.current_ap, 0)

	_combat.end_player_turn()
	assert_eq(_combat.current_ap, 2)

	# 3. Arterial Rupture (2 AP)
	var arterial: KinesisSpellData = hemato.spells[2].duplicate(true) as KinesisSpellData
	arterial.is_sure_hit = true
	assert_eq(arterial.spell_id, &"arterial_rupture")
	assert_eq(arterial.ap_cost, 2)
	assert_gt(arterial.sever_multiplier, 1.3)
	assert_true(_combat.perform_kinesis_spell(hemato, arterial, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_false(_combat.is_part_alive(GameEnums.AnatomicalSlot.LEFT_ARM), "Arterial Rupture must sever limb.")
	assert_eq(_combat.current_ap, 1, "Severing limb via Arterial Rupture grants +1 AP Break Refund (2 - 2 + 1 = 1).")

	# 4. Crimson Siphon (1 AP)
	var siphon: KinesisSpellData = hemato.spells[3].duplicate(true) as KinesisSpellData
	siphon.is_sure_hit = true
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

	var state_intact: String = _combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO)
	assert_eq(state_intact, "Intact")
	assert_false(state_intact.contains("/"), "Descriptive state must never expose numeric HP.")

	_combat.part_hp[GameEnums.AnatomicalSlot.TORSO] = 44
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO), "Bruised / Bleeding")

	_combat.part_hp[GameEnums.AnatomicalSlot.TORSO] = 16
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO), "Mangled / Hanging")

	MindViceManager.add_corruption(40.0)
	MindViceManager.add_forgetfulness(40.0)
	assert_true(MindViceManager.is_ui_lying())
	var halluc_state: String = _combat.get_observed_part_state(GameEnums.AnatomicalSlot.TORSO)
	var halluc_name: String = _combat.get_observed_part_name(GameEnums.AnatomicalSlot.TORSO)
	assert_ne(halluc_state, "Mangled / Hanging", "FRACTURED state must hallucinate anatomical condition.")
	assert_ne(halluc_name, "Torso", "FRACTURED state must hallucinate unstable limb names.")

	_combat.part_hp[GameEnums.AnatomicalSlot.LEFT_ARM] = 0
	_combat.get_part(GameEnums.AnatomicalSlot.LEFT_ARM).is_destroyed = true
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.LEFT_ARM), "Severed")
	LocalizationManager.set_locale("it")
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.LEFT_ARM), "Reciso")
	MindViceManager.reset_for_new_run()
	_combat.part_hp[GameEnums.AnatomicalSlot.HEAD] = _combat.get_part(GameEnums.AnatomicalSlot.HEAD).max_hp
	assert_eq(_combat.get_observed_part_state(GameEnums.AnatomicalSlot.HEAD), "Intatto")
	LocalizationManager.set_locale("en")


func test_adr027_and_adr009_overcast_zero_ap_sure_hit_resonant_vs_dissonant() -> void:
	_combat.start_combat(_make_test_enemy())
	assert_true(_combat.perform_guard())
	assert_true(_combat.perform_guard())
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
	mem_dissonant.resonance_tag = GameEnums.ResonanceTag.TIME
	mem_dissonant.forgetfulness_weight = 10.0

	GameState.core_memories = [mem_resonant, mem_dissonant]

	var torso_hp_before: int = _combat.get_part_hp(GameEnums.AnatomicalSlot.TORSO)
	assert_true(_combat.perform_overcast(mem_resonant, pyro, GameEnums.AnatomicalSlot.TORSO))
	assert_true(_combat.last_action_hit, "Overcast must always be Sure-Hit.")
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


func test_adr011_incineration_blocks_extraction() -> void:
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	_combat.start_combat(_make_test_enemy())
	assert_true(_combat.is_enemy_brain_intact())
	var check_ok: Dictionary = ExtractionSystem.can_extract_from(
		GameState.extraction_band,
		_combat.enemy_data.biology_state,
		_combat.is_enemy_brain_intact()
	)
	assert_true(bool(check_ok["allowed"]), "Extraction must be allowed while brain is intact.")

	_combat.start_combat(_make_test_enemy())
	var pyro_incin: KinesisData = _make_kinesis(&"pyro_incin", GameEnums.ResonanceTag.PASSION, true)
	var sp_incin: KinesisSpellData = _make_sure_hit_spell(&"flame_incin", 12, 2, 1.0)
	sp_incin.can_incinerate_corpse = true
	assert_true(_combat.perform_kinesis_spell(pyro_incin, sp_incin, GameEnums.AnatomicalSlot.TORSO))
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
