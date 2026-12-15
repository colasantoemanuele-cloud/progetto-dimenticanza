extends GutTest

const TEST_ENEMY_PATH: String = "res://data/enemies/test_rat_mutant.tres"
const STATUS_MENU_SCENE: String = "res://scenes/ui/status_menu.tscn"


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
	kin.kinesis_type = GameEnums.KinesisType.HEMATOKINESIS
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

	# Give player Obols and install Cybernetic Organ (+22 HP, +6 Dissoc), Bio Skin (+12 HP, +1 DR), Cyber SNP (+10% Acc, +5 Dissoc)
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
	assert_eq(GameState.player_max_hp, base_max_hp + 22, "Installing Brass Heart must increase GameState max HP by 22.")
	assert_almost_eq(MindViceManager.dissociazione_somatica, base_dissoc + 6.0, 0.01, "Cybernetic organ must add Somatic Dissociation.")

	assert_true(sys.install_or_replace_mod(chitin_skin, true))
	assert_eq(sys.get_total_damage_reduction(), 1, "Biological Chitin Skin must grant +1 Damage Reduction without extra Dissociation.")
	assert_almost_eq(MindViceManager.dissociazione_somatica, base_dissoc + 6.0, 0.01)

	assert_true(sys.install_or_replace_mod(myelin_snp, true))
	assert_almost_eq(sys.get_total_accuracy_bonus(), 0.10, 0.001, "SNP Myelin Conduit must grant +10% Accuracy.")
	assert_almost_eq(MindViceManager.dissociazione_somatica, base_dissoc + 11.0, 0.01)

	# Verify CombatManager inherits the increased Max HP and Accuracy bonus
	var enemy: EnemyData = ResourceLoader.load(TEST_ENEMY_PATH) as EnemyData
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.start_combat(enemy)
	assert_eq(cm.player_max_hp, base_max_hp + 22 + 12, "CombatManager must scale player_max_hp from BodyAnatomySystem grafts.")
	var acc_torso: float = cm.calculate_player_hit_chance(GameEnums.AnatomicalSlot.TORSO, 0.80, false)
	assert_almost_eq(acc_torso, 0.90, 0.001, "CombatManager accuracy must include BodyAnatomySystem SNP bonus.")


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
	assert_true(sys.upgrade_extraction_mod(12), "Upgrade Extraction Graft Tier 1 -> 2 must succeed.")
	assert_eq(sys.extraction_graft_tier, 2)
	assert_true(sys.upgrade_extraction_mod(12), "Upgrade Extraction Graft Tier 2 -> 3 must succeed.")
	assert_eq(sys.extraction_graft_tier, 3)
	assert_false(sys.upgrade_extraction_mod(12), "Extraction Graft cannot exceed Tier 3.")

	var upgraded_extract_chance: float = cm.get_extraction_success_chance()
	assert_gt(upgraded_extract_chance, base_extract_chance + 0.15, "Upgrading Extraction Graft must raise extraction chance in CombatManager.")

	# Upgrade an individual Hemokinesis spell (Blood Lance)
	var blood_lance: KinesisSpellData = kin.spells[0]
	assert_not_null(blood_lance)
	var orig_dmg: int = blood_lance.base_damage
	var orig_acc: float = blood_lance.base_accuracy
	assert_eq(sys.get_spell_rank(&"blood_lance"), 1)
	assert_true(sys.upgrade_kinesis_spell(&"blood_lance", 10))
	assert_eq(sys.get_spell_rank(&"blood_lance"), 2)
	assert_eq(blood_lance.base_damage, orig_dmg + 4, "Enhancing Blood Lance must raise its base damage.")
	assert_gt(blood_lance.base_accuracy, orig_acc, "Enhancing Blood Lance must raise its accuracy.")


func test_druid_asymmetric_lobe_corruption_tradeoff_and_dialogue_degradation() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	assert_true(GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL))

	var lang_lobe: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.LANGUAGE_BROCA_WERNICKE)
	var sense_lobe: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.PARIETAL_OCCIPITAL_SENSES)
	var limbic_lobe: BrainLobeData = sys.get_lobe(BrainLobeData.BrainLobeType.LIMBIC_INSTINCT)

	assert_almost_eq(lang_lobe.integrity, 100.0, 0.01)
	assert_almost_eq(sense_lobe.sense_bonus, 0.0, 0.001)
	assert_almost_eq(limbic_lobe.extraction_bonus, 0.0, 0.001)

	# Drive Corruption high -> Language lobe must atrophy while Senses and Limbic Instinct rise
	MindViceManager.add_corruption(75.0)
	assert_lt(lang_lobe.integrity, 55.0, "Druid high Corruption must sharply atrophy Broca/Wernicke Language lobe.")
	assert_gt(sense_lobe.sense_bonus, 0.10, "Druid high Corruption must boost Parietal-Occipital Senses accuracy bonus.")
	assert_gt(limbic_lobe.extraction_bonus, 0.10, "Druid high Corruption must boost Limbic Instinct extraction bonus.")

	# Verify DialogueFilter reflects Broca/Wernicke atrophy on pre-verbal Druid corruption
	var raw_line: String = "Elena speaks softly about the brass conduit and memories."
	var filtered: String = DialogueFilter.filter_line(raw_line)
	assert_ne(filtered, raw_line, "Druid Language lobe atrophy must trigger pre-verbal dialogue degradation.")


func test_adr034_exo_memory_assimilation_pays_personal_quota_and_erodes_sense_of_self() -> void:
	var sys: BodyAnatomySystem = GameState.anatomy_system
	var kin: KinesisData = _make_hemokinesis()
	GameState.unlock_kinesis(kin)
	GameState.core_memories = [
		_make_core_memory(&"mem_1", GameEnums.ResonanceTag.PASSION),
		_make_core_memory(&"mem_2", GameEnums.ResonanceTag.AFFECTION),
	]

	# Add large Exo-Memory surplus to cross 1.25 ratio threshold -> triggers automatic assimilation
	GameState.add_exo_memory(GameEnums.ResonanceTag.PASSION, 50)
	assert_gt(sys.assimilated_exo_memories, 0.0, "Exceeding exo-to-personal ratio >= 1.25 must generate assimilated_exo_memories.")

	# Verify ADR-034 cost solver allows assimilated exo-memories to cover personal share when personal Buffer is 0
	var breakdown: Dictionary = ExtractionSystem.calculate_cast_cost(
		10.0,
		float(GameState.get_exo_memory(GameEnums.ResonanceTag.PASSION)),
		sys.assimilated_exo_memories
	)
	assert_gt(float(breakdown["assimilated_used"]), 0.0, "Assimilated Exo-Memories should cover the personal share.")
	assert_almost_eq(float(breakdown["true_personal_required"]), 0.0, 0.001)

	# Execute actual Hemokinesis cast in CombatManager with 0 personal PASSION buffer
	var enemy: EnemyData = ResourceLoader.load(TEST_ENEMY_PATH) as EnemyData
	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.rng.seed = 42
	cm.start_combat(enemy)

	var self_before: float = sys.sense_of_self
	var corruption_before: float = MindViceManager.livello_corruzione
	var assim_before: float = sys.assimilated_exo_memories

	var cast_ok: bool = cm.perform_kinesis_spell(kin, kin.spells[0], GameEnums.AnatomicalSlot.TORSO)
	assert_true(cast_ok, "Spell cast must succeed using assimilated Exo-Memories when personal Buffer is empty.")
	assert_lt(sys.assimilated_exo_memories, assim_before, "Assimilated Exo-Memories must be consumed by the cast.")
	assert_lt(sys.sense_of_self, self_before, "Using assimilated Exo-Memories must permanently erode Sense of Self (Frontal Lobe).")
	assert_gt(MindViceManager.livello_corruzione, corruption_before, "Using assimilated Exo-Memories must spike MindVice Corruption.")


func test_status_menu_body_horror_visual_state_and_layer_navigation() -> void:
	var packed: PackedScene = ResourceLoader.load(STATUS_MENU_SCENE) as PackedScene
	assert_not_null(packed, "StatusMenu scene must load cleanly.")
	var menu: StatusMenu = packed.instantiate() as StatusMenu
	add_child_autofree(menu)

	menu.open_menu()
	assert_true(menu.is_menu_open())

	# Cycle through all 5 anatomical layers + SNC Brain Detail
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

	# Verify Body Horror visual corruption overlay intensity rises when Corruption rises
	var alpha_clean: float = menu.get_visual_corruption_alpha()
	MindViceManager.add_corruption(75.0)
	menu.refresh_all()
	var alpha_corrupted: float = menu.get_visual_corruption_alpha()
	assert_gt(alpha_corrupted, alpha_clean + 0.4, "StatusMenu body horror overlay alpha must visibly escalate with Corruption.")

	menu.close_menu()
	assert_false(menu.is_menu_open())
