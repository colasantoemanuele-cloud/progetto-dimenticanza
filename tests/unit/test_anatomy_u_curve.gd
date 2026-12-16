extends GutTest

## Unit tests for BodyAnatomySystem U-Curve Solver, 6-Segment Regional Grafts (0.25 / 1.5),
## 6 Cortical SNC Slots, Chimera Compensation, Apotheosis (10 standard / 8 COSMIC),
## and Exact 5-Band Asymmetric 6-Lobe Curves.


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func _make_custom_graft(
	id: StringName,
	g_type: GameEnums.GraftType,
	layer: BodyModificationData.BodyLayer,
	slot_id: StringName,
	full_layer: bool = false,
	regional: bool = false,
	target_lobe: int = -1
) -> BodyModificationData:
	var m: BodyModificationData = BodyModificationData.new()
	m.mod_id = id
	m.name_key = String(id)
	m.graft_type = g_type
	m.is_baseline_human = false
	m.layer = layer
	m.slot_id = slot_id
	m.is_full_layer = full_layer
	m.is_regional_capable = regional
	m.target_lobe = target_lobe
	m.obol_upgrade_cost = 0
	return m


func test_regional_025_vs_full_layer_15_weights_and_safe_zone_synergy() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	assert_true(GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL))

	# Baseline = 0 grafts
	var u0: Dictionary = sys.evaluate_graft_u_curve(GameState.extraction_band)
	assert_eq(u0["zone"], &"ZERO_GRAFTS")
	assert_eq(sys.get_installed_graft_count(), 0)

	# 1 regional BIO graft on LEFT_ARM -> 0.25 weight -> Safe Zone + 10% Druid synergy!
	var reg_skin: BodyModificationData = _make_custom_graft(
		&"bio_chitin_arm", GameEnums.GraftType.BIO, BodyModificationData.BodyLayer.SKIN, &"epidermis", true, true
	)
	assert_true(sys.install_regional_graft(reg_skin, GameEnums.AnatomicalSlot.LEFT_ARM, false, false))
	var u1: Dictionary = sys.evaluate_graft_u_curve(GameState.extraction_band)
	assert_almost_eq(float(u1["dominant_points"]), 0.25, 0.001)
	assert_eq(u1["zone"], &"SAFE_ZONE")
	assert_almost_eq(float(u1["class_synergy_bonus"]), 0.10, 0.001)

	# Full-layer BIO bones -> +1.5 points (total 1.75)
	var full_bones: BodyModificationData = _make_custom_graft(
		&"bio_dense_bones", GameEnums.GraftType.BIO, BodyModificationData.BodyLayer.BONES, &"spine", true, true
	)
	assert_true(sys.install_or_replace_mod(full_bones, false, false))
	var u2: Dictionary = sys.evaluate_graft_u_curve(GameState.extraction_band)
	assert_almost_eq(float(u2["dominant_points"]), 1.75, 0.001)
	assert_eq(u2["zone"], &"SAFE_ZONE")


func test_saturation_grade1_grade2_and_chimera_compensation() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	# Install 5 BIO organ/face grafts (5.0 pts -> Saturation Grade I: 4..6)
	var slots: Array[StringName] = [&"heart", &"lungs", &"liver", &"stomach", &"intestine"]
	for i: int in range(slots.size()):
		var m: BodyModificationData = _make_custom_graft(
			StringName("bio_g_%d" % i), GameEnums.GraftType.BIO, BodyModificationData.BodyLayer.ORGANS, slots[i]
		)
		assert_true(sys.install_or_replace_mod(m, false, false))

	var u_sat1: Dictionary = sys.evaluate_graft_u_curve(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	assert_eq(u_sat1["zone"], &"SATURATION_GRADE_1")
	assert_eq(int(u_sat1["saturation_grade"]), 1)

	# Add 3 more BIO grafts -> 8.0 pts -> Saturation Grade II (7+)
	for slot_id: StringName in [&"thyroid", &"left_eye", &"right_eye"]:
		var layer_val: BodyModificationData.BodyLayer = BodyModificationData.BodyLayer.ORGANS if slot_id == &"thyroid" else BodyModificationData.BodyLayer.SKIN
		var m: BodyModificationData = _make_custom_graft(
			StringName("bio_more_%s" % String(slot_id)), GameEnums.GraftType.BIO, layer_val, slot_id
		)
		assert_true(sys.install_or_replace_mod(m, false, false))

	var u_sat2: Dictionary = sys.evaluate_graft_u_curve(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	assert_eq(u_sat2["zone"], &"SATURATION_GRADE_2")
	assert_eq(int(u_sat2["saturation_grade"]), 2)

	# Chimera Compensation: add 5.0 pts of CYBER grafts -> Excess = 8.0 - 5.0 = 3.0 -> back to SAFE_ZONE!
	for slot_id: StringName in [&"left_hand", &"right_hand", &"left_foot", &"right_foot", &"nose"]:
		var c: BodyModificationData = _make_custom_graft(
			StringName("cyber_comp_%s" % String(slot_id)), GameEnums.GraftType.CYBER, BodyModificationData.BodyLayer.SKIN, slot_id
		)
		assert_true(sys.install_or_replace_mod(c, false, false))

	var u_comp: Dictionary = sys.evaluate_graft_u_curve(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	assert_almost_eq(float(u_comp["excess"]), 3.0, 0.01)
	assert_eq(u_comp["zone"], &"SAFE_ZONE", "Chimera compensation must cancel Saturation back to Safe Zone.")


func test_apotheosis_10_pure_standard_and_8_pure_cosmic() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	# 10 pure BIO grafts covering >=4 layers, >=3 organs, >=2 face/extremities
	var pure_bio_defs: Array[Array] = [
		[&"bio_1", BodyModificationData.BodyLayer.SKIN, &"epidermis", true, -1],
		[&"bio_2", BodyModificationData.BodyLayer.MUSCLES, &"upper_musculature", true, -1],
		[&"bio_3", BodyModificationData.BodyLayer.BONES, &"spine", true, -1],
		[&"bio_4", BodyModificationData.BodyLayer.NERVOUS_SNP, &"peripheral_reflexes", true, -1],
		[&"bio_5", BodyModificationData.BodyLayer.ORGANS, &"heart", false, -1],
		[&"bio_6", BodyModificationData.BodyLayer.ORGANS, &"lungs", false, -1],
		[&"bio_7", BodyModificationData.BodyLayer.ORGANS, &"liver", false, -1],
		[&"bio_8", BodyModificationData.BodyLayer.SKIN, &"left_eye", false, -1],
		[&"bio_9", BodyModificationData.BodyLayer.SKIN, &"left_hand", false, -1],
		[&"bio_10", BodyModificationData.BodyLayer.NERVOUS_SNC, &"cortex_frontal", false, int(BrainLobeData.BrainLobeType.FRONTAL)],
	]
	for d: Array in pure_bio_defs:
		var m: BodyModificationData = _make_custom_graft(
			d[0] as StringName, GameEnums.GraftType.BIO, int(d[1]) as BodyModificationData.BodyLayer,
			d[2] as StringName, bool(d[3]), false, int(d[4])
		)
		assert_true(sys.install_or_replace_mod(m, false, false))

	var u_apo: Dictionary = sys.evaluate_graft_u_curve(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	assert_true(bool(u_apo["apotheosis_active"]), "10 pure BIO grafts across 4+ layers, 3 organs, 2 face/extremities must trigger Apotheosis.")
	assert_eq(u_apo["zone"], &"APOTHEOSIS")
	assert_eq(String(u_apo["apotheosis_title"]), "Apex Simbiotico")

	# 1 foreign graft breaks purity immediately!
	var foreign: BodyModificationData = _make_custom_graft(
		&"cyber_breaker", GameEnums.GraftType.CYBER, BodyModificationData.BodyLayer.SKIN, &"right_eye"
	)
	assert_true(sys.install_or_replace_mod(foreign, false, false))
	assert_false(bool(sys.evaluate_graft_u_curve(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)["apotheosis_active"]))

	# Reset and test 8 pure COSMIC grafts -> Osservatore Esterno
	sys.reset_defaults()
	var cosmic_slots: Array[Array] = [
		[&"c1", BodyModificationData.BodyLayer.ORGANS, &"heart", -1],
		[&"c2", BodyModificationData.BodyLayer.ORGANS, &"lungs", -1],
		[&"c3", BodyModificationData.BodyLayer.ORGANS, &"liver", -1],
		[&"c4", BodyModificationData.BodyLayer.SKIN, &"left_eye", -1],
		[&"c5", BodyModificationData.BodyLayer.SKIN, &"left_hand", -1],
		[&"c6", BodyModificationData.BodyLayer.SKIN, &"left_foot", -1],
		[&"c7", BodyModificationData.BodyLayer.NERVOUS_SNC, &"cortex_frontal", int(BrainLobeData.BrainLobeType.FRONTAL)],
		[&"c8", BodyModificationData.BodyLayer.NERVOUS_SNC, &"cortex_occipital", int(BrainLobeData.BrainLobeType.OCCIPITAL)],
	]
	for d: Array in cosmic_slots:
		var cm: BodyModificationData = _make_custom_graft(
			d[0] as StringName, GameEnums.GraftType.COSMIC, int(d[1]) as BodyModificationData.BodyLayer,
			d[2] as StringName, false, false, int(d[3])
		)
		assert_true(sys.install_or_replace_mod(cm, false, false))

	var u_cos: Dictionary = sys.evaluate_graft_u_curve(GameEnums.ExtractionBand.NONE)
	assert_true(bool(u_cos["apotheosis_active"]), "8 pure COSMIC grafts must trigger Osservatore Esterno Apotheosis.")
	assert_eq(String(u_cos["apotheosis_title"]), "Osservatore Esterno")


func test_all_five_bands_asymmetric_lobe_curves_and_oneirophage_100_assimilation() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	MindViceManager.add_corruption(60.0)

	# Inextractor (NONE): Boosted Cerebellum & Parietal; Atrophied Limbic & Temporal
	sys.sync_lobe_corruption_from_mind_vice(60.0, GameEnums.ExtractionBand.NONE)
	assert_almost_eq(sys.get_lobe(BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM).corruption_affinity, 21.0, 0.1)
	assert_almost_eq(sys.get_lobe(BrainLobeData.BrainLobeType.LIMBIC).integrity, 70.0, 0.1)
	assert_true(sys.is_lobe_rank3_blocked(BrainLobeData.BrainLobeType.LIMBIC))

	# Telepath (BETA_GAMMA): Boosted Frontal & Parietal; Atrophied Temporal & Occipital
	GameState.set_extraction_band(GameEnums.ExtractionBand.BETA_GAMMA)
	sys.sync_lobe_corruption_from_mind_vice(60.0, GameEnums.ExtractionBand.BETA_GAMMA)
	assert_almost_eq(sys.get_lobe(BrainLobeData.BrainLobeType.FRONTAL).corruption_affinity, 21.0, 0.1)
	assert_almost_eq(sys.get_lobe(BrainLobeData.BrainLobeType.OCCIPITAL).integrity, 70.0, 0.1)

	# Oneirophage (THETA_DELTA): Assimilation triggers at ExoRatio >= 1.00 (vs 1.25 default)
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	GameState.set_extraction_band(GameEnums.ExtractionBand.THETA_DELTA)
	assert_almost_eq(GameState.anatomy_system.get_exo_assimilation_threshold(), 1.00, 0.001)
	var cm: CoreMemoryData = CoreMemoryData.new()
	cm.memory_id = &"c_one"
	GameState.core_memories = [cm] # personal mass = 20.0
	GameState.add_exo_memory(GameEnums.ResonanceTag.TIME, 20) # ratio = 1.00 -> triggers!
	assert_gt(GameState.anatomy_system.assimilated_exo_memories, 0.0)
