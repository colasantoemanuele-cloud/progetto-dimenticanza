extends GutTest

## Unit tests for MindViceManager Threshold Scars (25% / 50% / 75%), 4 Clinical Corruption Stages,
## and Somatic Rejection (>= 70% Dissociation, overridden to 95% with Proprioceptive Anchor).


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func test_corruption_threshold_scars_lock_floor_at_25_50_75() -> void:
	watch_signals(MindViceManager)
	assert_eq(MindViceManager.get_corruption_stage(), GameEnums.CorruptionStage.STABLE)
	assert_almost_eq(MindViceManager.corruption_floor, 0.0, 0.001)

	# Below 25% can still be fully purged
	MindViceManager.add_corruption(20.0)
	MindViceManager.purge_corruption(20.0)
	assert_almost_eq(MindViceManager.livello_corruzione, 0.0, 0.001)

	# Cross 25% -> Tier 1 Scar locks floor at 25.0
	MindViceManager.add_corruption(30.0)
	assert_eq(MindViceManager.get_corruption_stage(), GameEnums.CorruptionStage.INFILTRATED)
	assert_almost_eq(MindViceManager.corruption_floor, 25.0, 0.001)
	MindViceManager.purge_corruption(50.0)
	assert_almost_eq(MindViceManager.livello_corruzione, 25.0, 0.001, "Standard purge must never drop below 25% Scar floor.")

	# Cross 50% -> Tier 2 Scar locks floor at 50.0
	MindViceManager.add_corruption(30.0) # 55%
	assert_eq(MindViceManager.get_corruption_stage(), GameEnums.CorruptionStage.MUTATED)
	assert_almost_eq(MindViceManager.corruption_floor, 50.0, 0.001)
	MindViceManager.purge_corruption(40.0)
	assert_almost_eq(MindViceManager.livello_corruzione, 50.0, 0.001)

	# Cross 75% -> Tier 3 Scar locks floor at 75.0
	MindViceManager.add_corruption(30.0) # 80%
	assert_eq(MindViceManager.get_corruption_stage(), GameEnums.CorruptionStage.OVERWRITTEN)
	assert_almost_eq(MindViceManager.corruption_floor, 75.0, 0.001)
	MindViceManager.purge_corruption(90.0)
	assert_almost_eq(MindViceManager.livello_corruzione, 75.0, 0.001)

	# Radical surgical removal steps floor down 1 tier (75 -> 50) at cost of Somatic Dissociation
	assert_true(MindViceManager.remove_corruption_scar_tier(true, 15.0))
	assert_almost_eq(MindViceManager.corruption_floor, 50.0, 0.001)
	assert_almost_eq(MindViceManager.dissociazione_somatica, 15.0, 0.001)
	MindViceManager.purge_corruption(50.0)
	assert_almost_eq(MindViceManager.livello_corruzione, 50.0, 0.001)


func test_somatic_rejection_threshold_and_proprioceptive_anchor_override() -> void:
	MindViceManager.add_somatic_dissociation(65.0)
	assert_false(MindViceManager.is_somatic_rejection_active())
	MindViceManager.add_somatic_dissociation(5.0) # 70%
	assert_true(MindViceManager.is_somatic_rejection_active(), "Dissociation >= 70% must activate Somatic Rejection.")

	# Install Parietal Proprioceptive Anchor cortical graft -> raises tolerance to 95%
	var anchor: BodyModificationData = BodyModificationData.new()
	anchor.mod_id = &"cortex_proprioceptive_anchor"
	anchor.graft_type = GameEnums.GraftType.CYBER
	anchor.is_baseline_human = false
	anchor.layer = BodyModificationData.BodyLayer.NERVOUS_SNC
	anchor.target_lobe = int(BrainLobeData.BrainLobeType.PARIETAL)
	anchor.passive_tags = [&"proprioceptive_anchor"]
	anchor.obol_upgrade_cost = 0
	assert_true(GameState.anatomy_system.install_or_replace_mod(anchor, false, false))

	assert_false(MindViceManager.is_somatic_rejection_active(), "Proprioceptive Anchor must tolerate up to 95% Dissociation.")
	MindViceManager.add_somatic_dissociation(26.0) # 96%
	assert_true(MindViceManager.is_somatic_rejection_active())
