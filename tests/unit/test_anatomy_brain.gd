extends GutTest

const TEST_ENEMY_PATH: String = "res://data/enemies/test_rat_mutant.tres"
const STATUS_MENU_SCENE: String = "res://scenes/ui/status_menu.tscn"
const REFUGE_SCENE: String = "res://scenes/vertical_slice/vs_hub_refuge.tscn"
const CORRIDOR_SCENE: String = "res://scenes/vertical_slice/vs_sector1_corridor.tscn"
const GRAYBOX_SCENE: String = "res://scenes/sectors/graybox_room.tscn"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func _make_core_memory(id: StringName, tag: GameEnums.ResonanceTag) -> CoreMemoryData:
	var mem: CoreMemoryData = CoreMemoryData.new()
	mem.memory_id = id
	mem.title_key = String(id)
	mem.description_key = "Test core memory"
	mem.resonance_tag = tag
	mem.is_burned = false
	return mem


func _make_hemokinesis() -> KinesisData:
	var kin: KinesisData = KinesisData.new()
	kin.kinesis_id = &"hematokinesis"
	kin.macro_school = GameEnums.MacroKinesisSchool.BIOKINESIS
	kin.name_key = "KINESIS_HEMATOKINESIS"
	kin.resonance_tag = GameEnums.ResonanceTag.PASSION
	kin.ap_cost_minor = 1
	kin.buffer_cost = 6
	kin.base_damage = 13

	var blood_lance: KinesisSpellData = KinesisSpellData.new()
	blood_lance.spell_id = &"blood_lance"
	blood_lance.name_key = "SPELL_BLOOD_LANCE"
	blood_lance.description_key = "SPELL_BLOOD_LANCE_DESC"
	blood_lance.ap_cost = 1
	blood_lance.buffer_cost = 6
	blood_lance.base_damage = 13
	blood_lance.sever_multiplier = 1.0
	blood_lance.base_accuracy = 0.90
	blood_lance.is_sure_hit = false
	blood_lance.requires_target = true

	kin.spells = [blood_lance]
	return kin


func test_five_body_layers_and_snp_snc_installation_impacts_gameplay() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	assert_not_null(sys, "GameState must initialize BodyAnatomySystem.")

	# Verify all 5 layers + distinct SNP vs SNC slots exist by default
	assert_gt(sys.get_mods_for_layer(BodyModificationData.BodyLayer.SKIN).size(), 0)
	assert_gt(sys.get_mods_for_layer(BodyModificationData.BodyLayer.MUSCLES).size(), 0)
	assert_gt(sys.get_mods_for_layer(BodyModificationData.BodyLayer.ORGANS).size(), 0)
	assert_gt(sys.get_mods_for_layer(BodyModificationData.BodyLayer.BONES).size(), 0)
	assert_gt(sys.get_mods_for_layer(BodyModificationData.BodyLayer.NERVOUS_SNP).size(), 0)
	assert_gt(sys.get_mods_for_layer(BodyModificationData.BodyLayer.NERVOUS_SNC).size(), 0)

	# Domain mutation APIs remain intact for Phase 3 Surgical Tables/Clinics
	GameState.add_obols(60)
	var brass_heart: BodyModificationData = null
	var myelin_snp: BodyModificationData = null
	var chitin_skin: BodyModificationData = null
	for m: BodyModificationData in sys.available_mods:
		if m.mod_id == &"mod_brass_heart":
			brass_heart = m
		elif m.mod_id == &"mod_myelin_conduit":
			myelin_snp = m
		elif m.mod_id == &"mod_chitin_skin":
			chitin_skin = m

	assert_not_null(brass_heart)
	assert_not_null(myelin_snp)
	assert_not_null(chitin_skin)

	var base_max_hp: int = GameState.player_max_hp
	var base_dissoc: float = MindViceManager.dissociazione_somatica
	assert_true(sys.install_or_replace_mod(brass_heart, true))
	assert_eq(GameState.player_max_hp, base_max_hp + 22)
	assert_almost_eq(MindViceManager.dissociazione_somatica, base_dissoc + 6.0, 0.01)

	assert_true(sys.install_or_replace_mod(chitin_skin, true))
	assert_eq(sys.get_total_damage_reduction(), 1)
	assert_almost_eq(MindViceManager.dissociazione_somatica, base_dissoc + 6.0, 0.01)

	assert_true(sys.install_or_replace_mod(myelin_snp, true))
	var expected_acc_bonus: float = 0.12 + sys.get_lobe(BrainLobeData.BrainLobeType.PARIETAL).sense_bonus
	assert_almost_eq(sys.get_total_accuracy_bonus(), expected_acc_bonus, 0.001)
	assert_almost_eq(MindViceManager.dissociazione_somatica, base_dissoc + 11.0, 0.01)

	var enemy: EnemyData = ResourceLoader.load(TEST_ENEMY_PATH) as EnemyData
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.start_combat(enemy)
	assert_eq(cm.player_max_hp, base_max_hp + 22 + 14)
	var acc_torso: float = cm.calculate_player_hit_chance(GameEnums.AnatomicalSlot.TORSO, 0.80, false)
	assert_almost_eq(acc_torso, 0.80 + expected_acc_bonus, 0.001)


func test_extraction_graft_and_kinesis_spell_upgrades_affect_combat_and_extraction() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	var kin: KinesisData = _make_hemokinesis()
	assert_true(GameState.unlock_kinesis(kin))
	assert_true(GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL))
	GameState.add_obols(100)

	var enemy: EnemyData = ResourceLoader.load(TEST_ENEMY_PATH) as EnemyData
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.start_combat(enemy)

	var base_extract_chance: float = cm.get_extraction_success_chance()
	assert_eq(sys.extraction_graft_tier, 1)
	assert_true(sys.upgrade_extraction_mod(12))
	assert_eq(sys.extraction_graft_tier, 2)
	assert_true(sys.upgrade_extraction_mod(12))
	assert_eq(sys.extraction_graft_tier, 3)
	assert_false(sys.upgrade_extraction_mod(12))

	var upgraded_extract_chance: float = cm.get_extraction_success_chance()
	assert_gt(upgraded_extract_chance, base_extract_chance + 0.15)

	var blood_lance: KinesisSpellData = kin.spells[0]
	var orig_dmg: int = blood_lance.base_damage
	var orig_acc: float = blood_lance.base_accuracy
	var orig_ap: int = blood_lance.ap_cost
	assert_eq(sys.get_spell_rank(&"blood_lance"), 1)
	assert_true(sys.upgrade_kinesis_spell(&"blood_lance", 10))
	assert_eq(sys.get_spell_rank(&"blood_lance"), 2)
	assert_eq(blood_lance.ap_cost, orig_ap, "Spell rank upgrade must NEVER reduce AP cost.")
	assert_gt(blood_lance.base_damage, orig_dmg)
	assert_gt(blood_lance.base_accuracy, orig_acc)


func test_druid_asymmetric_lobe_corruption_tradeoff_and_dialogue_degradation() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	assert_true(GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL))

	var frontal: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.FRONTAL)
	var temporal: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.TEMPORAL)
	var parietal: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.PARIETAL)
	var occipital: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.OCCIPITAL)
	var limbic: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.LIMBIC)

	assert_almost_eq(frontal.broca_integrity, 100.0, 0.01)
	assert_almost_eq(temporal.wernicke_integrity, 100.0, 0.01)
	assert_almost_eq(parietal.sense_bonus, 0.0, 0.001)
	assert_almost_eq(limbic.extraction_bonus, 0.0, 0.001)

	# Drive Corruption high -> Broca & Wernicke atrophy (-0.50%/1%) while Parietal/Occipital/Limbic surge (+0.35%/1%)
	MindViceManager.add_corruption(75.0)
	assert_almost_eq(frontal.broca_integrity, 62.5, 0.1, "Druid 75% Corruption must atrophy Broca by -37.5%.")
	assert_almost_eq(temporal.wernicke_integrity, 62.5, 0.1, "Druid 75% Corruption must atrophy Wernicke by -37.5%.")
	assert_gt(parietal.sense_bonus + occipital.sense_bonus, 0.15, "Druid high Corruption must boost sensory aiming bonuses.")
	assert_gt(limbic.extraction_bonus, 0.10, "Druid high Corruption must boost Limbic extraction bonus.")
	assert_true(sys.is_lobe_rank3_blocked(BrainLobeData.BrainLobeType.FRONTAL), "Atrophied Frontal Rank 3 blocked >= 50% Cor.")

	var raw_line: String = "Elena speaks softly about the brass conduit and memories."
	var filtered: String = DialogueFilter.filter_line(raw_line)
	assert_ne(filtered, raw_line, "Druid Broca/Wernicke atrophy must trigger pre-verbal dialogue degradation.")


func test_adr034_exo_memory_assimilation_pays_personal_quota_and_erodes_sense_of_self() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	var kin: KinesisData = _make_hemokinesis()
	GameState.unlock_kinesis(kin)
	GameState.core_memories = [
		_make_core_memory(&"mem_1", GameEnums.ResonanceTag.PASSION),
		_make_core_memory(&"mem_2", GameEnums.ResonanceTag.AFFECTION),
	]

	GameState.add_exo_memory(GameEnums.ResonanceTag.PASSION, 50)
	assert_gt(sys.assimilated_exo_memories, 0.0)

	var breakdown: Dictionary = ExtractionSystem.calculate_cast_cost(
		10.0,
		float(GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION)),
		sys.assimilated_exo_memories
	)
	assert_gt(float(breakdown["assimilated_used"]), 0.0)
	assert_almost_eq(float(breakdown["true_personal_required"]), 0.0, 0.001)

	var enemy: EnemyData = ResourceLoader.load(TEST_ENEMY_PATH) as EnemyData
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.rng.seed = 42
	cm.start_combat(enemy)

	var self_before: float = sys.sense_of_self
	var corruption_before: float = MindViceManager.livello_corruzione
	var assim_before: float = sys.assimilated_exo_memories

	var cast_ok: bool = cm.perform_kinesis_spell(kin, kin.spells[0], GameEnums.AnatomicalSlot.TORSO)
	assert_true(cast_ok)
	assert_lt(sys.assimilated_exo_memories, assim_before)
	assert_lt(sys.sense_of_self, self_before)
	assert_gt(MindViceManager.livello_corruzione, corruption_before)


func test_w08f_hd_viewport_and_exploration_camera_2x_zoom() -> void:
	assert_eq(int(ProjectSettings.get_setting("display/window/size/viewport_width")), 1280)
	assert_eq(int(ProjectSettings.get_setting("display/window/size/viewport_height")), 720)

	for scene_path: String in [REFUGE_SCENE, CORRIDOR_SCENE, GRAYBOX_SCENE]:
		var packed: PackedScene = ResourceLoader.load(scene_path) as PackedScene
		assert_not_null(packed, "Exploration scene must load: %s" % scene_path)
		var inst: Node = packed.instantiate()
		add_child_autofree(inst)
		var cam: Camera2D = inst.get_node_or_null("Player/Camera2D") as Camera2D
		assert_not_null(cam, "Player/Camera2D must exist in %s" % scene_path)
		assert_eq(cam.zoom, Vector2(2.0, 2.0), "Exploration Camera2D zoom must be 2.0x in %s" % scene_path)


func test_w08f_complete_anatomy_model_six_organs_six_lobes_and_face_extremities() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system

	# 1. Exact 6 Organs
	var expected_organs: Array[StringName] = [&"heart", &"lungs", &"liver", &"stomach", &"intestine", &"thyroid"]
	assert_eq(sys.get_organ_slots(), expected_organs, "Must expose exact 6 visceral organs.")
	for org_id: StringName in expected_organs:
		var mod: BodyModificationData = sys.get_mod_in_slot(org_id)
		assert_not_null(mod, "Organ slot must be initialized: %s" % String(org_id))
		assert_true(ResourceLoader.exists(mod.plate_path), "Organ zoom plate must exist: %s" % mod.plate_path)

	# 2. Exact 6 Brain Lobes
	var lobes: Array[BrainLobeData] = sys.get_all_lobes_ordered()
	assert_eq(lobes.size(), 6, "Must expose exact 6 cerebral lobes.")
	var expected_lobe_types: Array[BrainLobeData.BrainLobeType] = [
		BrainLobeData.BrainLobeType.FRONTAL,
		BrainLobeData.BrainLobeType.TEMPORAL,
		BrainLobeData.BrainLobeType.PARIETAL,
		BrainLobeData.BrainLobeType.OCCIPITAL,
		BrainLobeData.BrainLobeType.LIMBIC,
		BrainLobeData.BrainLobeType.CEREBELLUM_BRAINSTEM,
	]
	for idx: int in range(6):
		assert_eq(lobes[idx].lobe_type, expected_lobe_types[idx])
		assert_true(ResourceLoader.exists(lobes[idx].plate_path), "Brain lobe zoom plate must exist: %s" % lobes[idx].plate_path)

	# 3. Independent Face (10), Hands (2), and Feet (2) slots
	var expected_face: Array[StringName] = [
		&"left_eye", &"right_eye", &"left_ear", &"right_ear", &"nose", &"tongue",
		&"tooth_left_canine", &"tooth_right_canine", &"teeth_upper_arch", &"teeth_lower_arch",
	]
	assert_eq(sys.get_face_slots(), expected_face)
	for slot_id: StringName in expected_face:
		assert_not_null(sys.get_mod_in_slot(slot_id), "Face slot must exist: %s" % String(slot_id))
	assert_eq(sys.get_hand_slots(), [&"left_hand", &"right_hand"])
	assert_eq(sys.get_foot_slots(), [&"left_foot", &"right_foot"])
	for ext_slot: StringName in [&"left_hand", &"right_hand", &"left_foot", &"right_foot"]:
		assert_not_null(sys.get_mod_in_slot(ext_slot), "Extremity slot must exist: %s" % String(ext_slot))

	# Verify independent left/right ocular & fang grafting (animal left eye + cyber right eye!)
	GameState.add_obols(80)
	for m: BodyModificationData in sys.available_mods:
		if m.mod_id in [&"mod_feline_left_eye", &"mod_brass_right_eye", &"mod_viper_left_canine"]:
			assert_true(sys.install_or_replace_mod(m, true))
	assert_eq(sys.get_mod_in_slot(&"left_eye").mod_id, &"mod_feline_left_eye")
	assert_eq(sys.get_mod_in_slot(&"right_eye").mod_id, &"mod_brass_right_eye")
	assert_eq(sys.get_mod_in_slot(&"tooth_left_canine").mod_id, &"mod_viper_left_canine")
	assert_eq(sys.get_mod_in_slot(&"tooth_right_canine").mod_id, &"base_tooth_right_canine")


func test_w08f_five_tab_menu_read_only_anatomy_and_zoom_navigation() -> void:
	var packed: PackedScene = ResourceLoader.load(STATUS_MENU_SCENE) as PackedScene
	assert_not_null(packed)
	var menu: StatusMenu = packed.instantiate() as StatusMenu
	add_child_autofree(menu)

	menu.open_menu()
	assert_true(menu.is_menu_open())

	# Verify all 5 tabs navigate cleanly
	assert_eq(menu.get_tab_names(), ["ANATOMY", "INVENTORY", "MEMORIES", "KINESIS", "SYSTEM"])
	for tab_idx: int in range(5):
		menu.select_tab(tab_idx)
		assert_eq(menu.get_active_tab(), tab_idx)

	# Return to ANATOMY and guarantee 100% READ-ONLY (zero install/upgrade/enhance buttons)
	menu.select_tab(StatusMenu.MenuTab.ANATOMY)
	for layer_val: int in [
		BodyModificationData.BodyLayer.SKIN,
		BodyModificationData.BodyLayer.MUSCLES,
		BodyModificationData.BodyLayer.ORGANS,
		BodyModificationData.BodyLayer.BONES,
		BodyModificationData.BodyLayer.NERVOUS_SNP,
		BodyModificationData.BodyLayer.NERVOUS_SNC,
	]:
		menu.select_layer(layer_val as BodyModificationData.BodyLayer)
		assert_eq(menu.get_active_layer(), layer_val)
		assert_false(menu.has_any_upgrade_button_in_anatomy(), "Anatomy tab must be strictly Read-Only on layer %d." % layer_val)

	# Verify forward & backward zoom transitions: FACE, HANDS, FEET, ORGAN (thyroid), BRAIN LOBE (limbic)
	menu.select_layer(BodyModificationData.BodyLayer.SKIN)
	menu.enter_zoom(&"face", &"left_eye")
	assert_eq(menu.get_active_zoom(), &"face")
	assert_eq(menu.get_selected_slot_id(), &"left_eye")
	assert_false(menu.has_any_upgrade_button_in_anatomy())
	menu.exit_zoom()
	assert_eq(menu.get_active_zoom(), &"")

	menu.enter_zoom(&"hands", &"right_hand")
	assert_eq(menu.get_active_zoom(), &"hands")
	assert_eq(menu.get_selected_slot_id(), &"right_hand")
	menu.exit_zoom()

	menu.enter_zoom(&"feet", &"left_foot")
	assert_eq(menu.get_active_zoom(), &"feet")
	assert_eq(menu.get_selected_slot_id(), &"left_foot")
	menu.exit_zoom()

	menu.select_layer(BodyModificationData.BodyLayer.ORGANS)
	menu.enter_zoom(&"organ:thyroid")
	assert_eq(menu.get_active_zoom(), &"organ:thyroid")
	assert_eq(menu.get_selected_slot_id(), &"thyroid")
	assert_false(menu.has_any_upgrade_button_in_anatomy())
	menu.exit_zoom()
	assert_eq(menu.get_active_zoom(), &"")

	menu.select_layer(BodyModificationData.BodyLayer.NERVOUS_SNC)
	menu.select_lobe(BrainLobeData.BrainLobeType.LIMBIC, true)
	assert_eq(menu.get_active_zoom(), &"lobe:limbic")
	assert_eq(menu.get_selected_lobe_type(), BrainLobeData.BrainLobeType.LIMBIC)
	assert_false(menu.has_any_upgrade_button_in_anatomy())
	menu.exit_zoom()
	assert_eq(menu.get_active_zoom(), &"")

	# Verify Body Horror visual corruption overlay intensity scales with Corruption
	var alpha_clean: float = menu.get_visual_corruption_alpha()
	MindViceManager.add_corruption(75.0)
	menu.refresh_all()
	var alpha_corrupted: float = menu.get_visual_corruption_alpha()
	assert_gt(alpha_corrupted, alpha_clean + 0.4)

	menu.close_menu()
	assert_false(menu.is_menu_open())
