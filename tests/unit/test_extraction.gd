extends GutTest


func test_adr003_ninety_nine_percent_rule_small_medium_large_costs() -> void:
	# Zero cost edge case
	var zero_res: Dictionary = ExtractionSystem.calculate_cast_cost(0.0, 500.0)
	assert_almost_eq(float(zero_res["exo_used"]), 0.0, 0.001)
	assert_almost_eq(float(zero_res["personal_required"]), 0.0, 0.001)

	# Small cost (10.0) with abundant exo-memories -> exo capped at 9.0, personal >= 1.0
	var small_res: Dictionary = ExtractionSystem.calculate_cast_cost(10.0, 999.0)
	assert_lte(float(small_res["exo_used"]), 10.0 * 0.99)
	assert_gte(float(small_res["personal_required"]), 1.0)
	assert_almost_eq(float(small_res["exo_used"]) + float(small_res["personal_required"]), 10.0, 0.001)

	# Tiny cost (1.0) with abundant exo -> 100% personal, 0 exo
	var tiny_res: Dictionary = ExtractionSystem.calculate_cast_cost(1.0, 50.0)
	assert_almost_eq(float(tiny_res["exo_used"]), 0.0, 0.001)
	assert_almost_eq(float(tiny_res["personal_required"]), 1.0, 0.001)

	# Medium cost (100.0) with abundant exo -> max 99.0 exo, min 1.0 personal
	var med_res: Dictionary = ExtractionSystem.calculate_cast_cost(100.0, 500.0)
	assert_almost_eq(float(med_res["exo_used"]), 99.0, 0.001)
	assert_almost_eq(float(med_res["personal_required"]), 1.0, 0.001)

	# Large cost (500.0) with abundant exo -> max 495.0 exo, min 5.0 personal (1%)
	var large_res: Dictionary = ExtractionSystem.calculate_cast_cost(500.0, 1000.0)
	assert_almost_eq(float(large_res["exo_used"]), 495.0, 0.001)
	assert_almost_eq(float(large_res["personal_required"]), 5.0, 0.001)
	assert_gte(float(large_res["personal_required"]), maxf(1.0, 500.0 * 0.01))

	# Partial exo availability (cost 100, exo 40 -> 40 exo + 60 personal)
	var partial_res: Dictionary = ExtractionSystem.calculate_cast_cost(100.0, 40.0)
	assert_almost_eq(float(partial_res["exo_used"]), 40.0, 0.001)
	assert_almost_eq(float(partial_res["personal_required"]), 60.0, 0.001)


func test_adr032_and_adr011_full_five_by_five_extraction_matrix() -> void:
	var bands: Array[GameEnums.ExtractionBand] = [
		GameEnums.ExtractionBand.NONE,
		GameEnums.ExtractionBand.BETA_GAMMA,
		GameEnums.ExtractionBand.THETA_DELTA,
		GameEnums.ExtractionBand.POST_MORTEM,
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL,
	]
	var states: Array[GameEnums.TargetBiologyState] = [
		GameEnums.TargetBiologyState.AWAKE_HUMAN,
		GameEnums.TargetBiologyState.SLEEPING_OR_COMA_HUMAN,
		GameEnums.TargetBiologyState.FRESH_CORPSE,
		GameEnums.TargetBiologyState.ANIMAL,
		GameEnums.TargetBiologyState.AUTOMATON_NON_SENTIENT,
	]

	var expected_allowed: Dictionary = {
		GameEnums.ExtractionBand.BETA_GAMMA: GameEnums.TargetBiologyState.AWAKE_HUMAN,
		GameEnums.ExtractionBand.THETA_DELTA: GameEnums.TargetBiologyState.SLEEPING_OR_COMA_HUMAN,
		GameEnums.ExtractionBand.POST_MORTEM: GameEnums.TargetBiologyState.FRESH_CORPSE,
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL: GameEnums.TargetBiologyState.ANIMAL,
	}

	for band: GameEnums.ExtractionBand in bands:
		for bio: GameEnums.TargetBiologyState in states:
			# Intact brain = true
			var res_intact: Dictionary = ExtractionSystem.can_extract_from(band, bio, true)
			var should_allow: bool = expected_allowed.has(band) and expected_allowed[band] == bio
			assert_eq(
				bool(res_intact["allowed"]),
				should_allow,
				"Matrix mismatch for band=%s bio=%s (brain intact)" % [str(band), str(bio)]
			)

			# Intact brain = false -> ALWAYS denied (ADR-011)
			var res_destroyed: Dictionary = ExtractionSystem.can_extract_from(band, bio, false)
			assert_false(
				bool(res_destroyed["allowed"]),
				"Destroyed brain must ALWAYS block extraction (band=%s bio=%s)" % [str(band), str(bio)]
			)
			assert_eq(String(res_destroyed["reason"]), "BRAIN_DESTROYED_OR_INCINERATED")
