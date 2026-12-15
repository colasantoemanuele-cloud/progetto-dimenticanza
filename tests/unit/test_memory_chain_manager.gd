extends GutTest

## Unit tests for MemoryChainManager (CATALOG_MEMORIES_ORIGINS.md — Zero Telomeres,
## 30 Initial Operational Memories, Permanent "???" Amnesia, Parasite Conversion, 6 Core Memories & Vicarious Overcast).


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize(&"weapon_autopsy_scalpel", &"tool_clinical_autopsy_case", "Elena")
	GameState.core_memories = MemoryChainManager.build_default_core_memories("Elena")


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func test_initializes_exact_30_operational_memories_and_6_core_memories() -> void:
	assert_eq(MemoryChainManager.operational_memories.size(), 30, "Must start with exactly 30 Operational Memories (zero telomeres).")
	assert_eq(MemoryChainManager.get_intact_operational_count(), 30)
	assert_eq(MemoryChainManager.get_burned_operational_count(), 0)
	assert_eq(GameState.core_memories.size(), 6, "Must forge exactly 6 Core Memories.")

	# Verify representative IDs from all 4 categories A/B/C/D
	assert_not_null(MemoryChainManager.get_operational_memory(&"op_starter_weapon"))
	assert_not_null(MemoryChainManager.get_operational_memory(&"op_item_morphine"))
	assert_not_null(MemoryChainManager.get_operational_memory(&"op_enemy_rat"))
	assert_not_null(MemoryChainManager.get_operational_memory(&"op_combat_odds"))
	assert_not_null(MemoryChainManager.get_operational_memory(&"op_npc_elena_notes"))


func test_burning_operational_memory_permanently_masks_to_question_marks() -> void:
	assert_eq(
		MemoryChainManager.mask_entity_label(&"morphine", "Morphine Vial", "Amber glass"),
		"Morphine Vial"
	)
	assert_eq(MemoryChainManager.mask_domain_value(&"combat_odds", "85", "%"), "85%")

	assert_true(MemoryChainManager.burn_operational_memory(&"op_item_morphine"))
	assert_false(MemoryChainManager.burn_operational_memory(&"op_item_morphine"), "Cannot burn the same Operational Memory twice.")
	assert_true(MemoryChainManager.is_entity_forgotten(&"morphine"))
	assert_eq(
		MemoryChainManager.mask_entity_label(&"morphine", "Morphine Vial", "Amber glass"),
		"??? (Amber glass)",
		"Chemical roulette must preserve visual glass appearance while masking identity."
	)

	assert_true(MemoryChainManager.burn_operational_memory(&"op_combat_odds"))
	assert_true(MemoryChainManager.is_domain_forgotten(&"combat_odds"))
	assert_eq(MemoryChainManager.mask_domain_value(&"combat_odds", "85", "%"), "???%")
	assert_eq(MemoryChainManager.get_intact_operational_count(), 28)


func test_parasite_memory_conversion_and_inextractor_cast_rules() -> void:
	# 1. Standard Extraction Path: 2 wrong-tag Exo -> 1 Parasite Memory
	assert_true(GameState.set_extraction_band(GameEnums.ExtractionBand.POST_MORTEM))
	GameState.add_exo_memory(GameEnums.ResonanceTag.AFFECTION, 2)
	GameState.add_exo_memory(GameEnums.ResonanceTag.VOID, 4)

	# Same tag cannot convert
	assert_false(MemoryChainManager.convert_wrong_exo_to_parasite(GameEnums.ResonanceTag.AFFECTION, GameEnums.ResonanceTag.AFFECTION))
	# Wrong tag converts 2 -> 1
	assert_true(MemoryChainManager.convert_wrong_exo_to_parasite(GameEnums.ResonanceTag.VOID, GameEnums.ResonanceTag.AFFECTION))
	assert_eq(MemoryChainManager.parasite_memories, 1)
	assert_eq(GameState.get_exo_memory(GameEnums.ResonanceTag.VOID), 2)

	# Spend 1 matching Exo + 1 Parasite Memory -> erodes Sense of Self & raises Corruption without burning Operational Memory
	var self_before: float = GameState.anatomy_system.sense_of_self
	var cor_before: float = MindViceManager.livello_corruzione
	var res: Dictionary = MemoryChainManager.pay_cast_cost(GameEnums.ResonanceTag.AFFECTION, 1, [], true)
	assert_true(bool(res["ok"]))
	assert_eq(MemoryChainManager.parasite_memories, 0)
	assert_eq(MemoryChainManager.get_intact_operational_count(), 30)
	assert_lt(GameState.anatomy_system.sense_of_self, self_before)
	assert_gt(MindViceManager.livello_corruzione, cor_before)

	# 2. Inextractor: blocked from Parasites, pays 2 Operational Memories for a 2 AP spell
	GameState.reset_state()
	MemoryChainManager.reset_and_initialize()
	GameState.add_exo_memory(GameEnums.ResonanceTag.VOID, 4)
	assert_false(MemoryChainManager.convert_wrong_exo_to_parasite(GameEnums.ResonanceTag.VOID, GameEnums.ResonanceTag.AFFECTION))
	var res_fail: Dictionary = MemoryChainManager.pay_cast_cost(GameEnums.ResonanceTag.AFFECTION, 2, [&"op_enemy_rat"], false)
	assert_false(bool(res_fail["ok"]), "2 AP Inextractor spell requires 2 Operational Memories.")
	var res_ok: Dictionary = MemoryChainManager.pay_cast_cost(GameEnums.ResonanceTag.AFFECTION, 2, [&"op_enemy_rat", &"op_enemy_hound"], false)
	assert_true(bool(res_ok["ok"]))
	assert_eq(MemoryChainManager.get_intact_operational_count(), 28)


func test_core_overcast_and_vicarious_overcast_40_units() -> void:
	# Core Overcast burns Elena anchor -> +20% Oblivion
	var core_res: Dictionary = MemoryChainManager.execute_core_overcast(&"core_affection_elena")
	assert_true(bool(core_res["ok"]))
	assert_almost_eq(MindViceManager.cap_dimenticanza, 20.0, 0.01)
	assert_eq(core_res["amputation_id"], &"face_erasure")

	# Vicarious Overcast requires 40 Assimilated Exo-Memories
	GameState.anatomy_system.assimilated_exo_memories = 30.0
	assert_false(bool(MemoryChainManager.execute_vicarious_overcast()["ok"]))

	GameState.anatomy_system.assimilated_exo_memories = 45.0
	var self_before: float = GameState.anatomy_system.sense_of_self
	var cor_before: float = MindViceManager.livello_corruzione
	var vic_res: Dictionary = MemoryChainManager.execute_vicarious_overcast()
	assert_true(bool(vic_res["ok"]))
	assert_almost_eq(GameState.anatomy_system.assimilated_exo_memories, 5.0, 0.01)
	assert_almost_eq(GameState.anatomy_system.sense_of_self, self_before - 12.0, 0.01)
	assert_almost_eq(MindViceManager.livello_corruzione, cor_before + 10.0, 0.01)
