extends GutTest

## Unit tests for InventorySystem (Organ Toxicity Load, 2 Relic Slots, Pure Human 0-Graft Relic,
## Chemical Roulette "???" display, NO Crafting) and SurgicalLootSystem (>=50% / 1-49% / 0%).


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func test_organ_toxicity_overdose_dialysis_and_chemical_roulette_amnesia() -> void:
	var inv: InventorySystem = GameState.inventory_system
	var morphine: ConsumableData = ConsumableData.new()
	morphine.item_id = &"morphine"
	morphine.name_key = "Fiala di Morfina"
	morphine.glass_appearance_key = "Ambra"
	morphine.consumable_category = GameEnums.ConsumableCategory.DRUG_SERUM
	morphine.organ_load_target = GameEnums.OrganLoadTarget.LIVER
	morphine.hepatic_toxicity_delta = 35.0
	morphine.hp_restore = 20

	var dialysis: ConsumableData = ConsumableData.new()
	dialysis.item_id = &"dialysis_serum"
	dialysis.name_key = "Siero di Dialisi Rapida"
	dialysis.glass_appearance_key = "Bianco latte"
	dialysis.consumable_category = GameEnums.ConsumableCategory.DRUG_SERUM
	dialysis.clears_hepatic_toxicity = true

	inv.add_consumable(&"morphine", 4, morphine)
	inv.add_consumable(&"dialysis_serum", 1, dialysis)

	# Chemical Roulette: burn op_item_morphine -> shows glass appearance only
	assert_eq(inv.get_display_name(morphine), "Fiala di Morfina")
	assert_true(MemoryChainManager.burn_operational_memory(&"op_item_morphine"))
	assert_eq(inv.get_display_name(morphine), "??? (Ambra)")

	# 3 doses of morphine (35*3 = 105 -> clamped 100) triggers Overdose
	var r1: Dictionary = inv.consume_registered_item(&"morphine")
	assert_true(bool(r1["ok"]))
	assert_false(bool(r1["overdose_triggered"]))
	inv.consume_registered_item(&"morphine")
	var r3: Dictionary = inv.consume_registered_item(&"morphine")
	assert_true(bool(r3["overdose_triggered"]), "Reaching 100% hepatic toxicity must trigger overdose.")
	assert_almost_eq(inv.hepatic_toxicity, 100.0, 0.01)

	# Dialysis clears hepatic toxicity to 0
	var rd: Dictionary = inv.consume_registered_item(&"dialysis_serum")
	assert_true(bool(rd["ok"]))
	assert_almost_eq(inv.hepatic_toxicity, 0.0, 0.01)


func test_two_relic_slots_and_zero_graft_exclusive_relic() -> void:
	var inv: InventorySystem = GameState.inventory_system
	var seal: RelicData = RelicData.new()
	seal.item_id = &"relic_intact_man_seal"
	seal.name_key = "Sigillo dell'Uomo Integro"
	seal.requires_zero_grafts = true
	seal.max_hp_bonus = 20
	seal.damage_reduction_bonus = 2
	seal.accuracy_bonus = 0.10

	var scalpel_charm: RelicData = RelicData.new()
	scalpel_charm.item_id = &"relic_primary_scalpel"
	scalpel_charm.name_key = "Bisturi Portafortuna del Primario"
	scalpel_charm.excision_clean_threshold_override = 0.25

	var third_relic: RelicData = RelicData.new()
	third_relic.item_id = &"relic_metronome"

	assert_true(inv.equip_relic(seal))
	assert_true(inv.equip_relic(scalpel_charm))
	assert_false(inv.equip_relic(third_relic), "InventorySystem must enforce max 2 Relic slots.")

	# At 0 grafts, Sigillo dell'Uomo Integro is active!
	assert_true(inv.is_zero_graft_bonus_active())
	assert_eq(inv.get_total_relic_max_hp_bonus(), 20)
	assert_eq(inv.get_total_equipment_dr(), 2)
	assert_almost_eq(inv.get_excision_clean_threshold(), 0.25, 0.001)

	# Installing 1 graft disables requires_zero_grafts relic immediately
	var graft: BodyModificationData = GameState.anatomy_system.find_catalog_mod(&"graft_hound_mucosa")
	assert_true(GameState.anatomy_system.install_or_replace_mod(graft, false, false))
	assert_false(inv.is_zero_graft_bonus_active())
	assert_eq(inv.get_total_relic_max_hp_bonus(), 0)


func test_surgical_excision_thresholds_50_percent_damaged_destroyed_and_relic_override() -> void:
	var enemy: EnemyData = EnemyData.new()
	enemy.enemy_id = &"enemy_hound"

	var head: AnatomicalPartData = AnatomicalPartData.new()
	head.slot = GameEnums.AnatomicalSlot.HEAD
	head.max_hp = 20
	head.clean_excision_graft_id = &"graft_hound_mucosa"
	head.damaged_material_id = &"mat_bio_tissue"

	var left_leg: AnatomicalPartData = AnatomicalPartData.new()
	left_leg.slot = GameEnums.AnatomicalSlot.LEFT_LEG
	left_leg.max_hp = 20
	left_leg.clean_excision_graft_id = &"graft_digitigrade_tendons"
	left_leg.damaged_material_id = &"mat_bio_tissue"

	var right_leg: AnatomicalPartData = AnatomicalPartData.new()
	right_leg.slot = GameEnums.AnatomicalSlot.RIGHT_LEG
	right_leg.max_hp = 20
	right_leg.clean_excision_graft_id = &"graft_digitigrade_tendons"
	right_leg.damaged_material_id = &"mat_bio_tissue"
	right_leg.is_destroyed = true

	enemy.parts = [head, left_leg, right_leg]

	# Head = 12/20 (60% -> Clean Excision); Left Leg = 6/20 (30% -> Damaged Material); Right Leg = 0/20 (Destroyed)
	var hp_map: Dictionary = {
		GameEnums.AnatomicalSlot.HEAD: 12,
		GameEnums.AnatomicalSlot.LEFT_LEG: 6,
		GameEnums.AnatomicalSlot.RIGHT_LEG: 0,
	}
	var standard_res: Dictionary = SurgicalLootSystem.evaluate_enemy_excision(enemy, hp_map, false, 0.50)
	assert_eq(standard_res["clean_grafts"], [&"graft_hound_mucosa"])
	assert_eq(standard_res["damaged_materials"], [&"mat_bio_tissue"])
	assert_eq(standard_res["destroyed_slots"], [GameEnums.AnatomicalSlot.RIGHT_LEG])

	# With Primary's Lucky Scalpel (25% threshold), 30% Left Leg becomes Clean Excision!
	var relic_res: Dictionary = SurgicalLootSystem.evaluate_enemy_excision(enemy, hp_map, false, 0.25)
	assert_eq(relic_res["clean_grafts"].size(), 2)
	assert_eq(relic_res["damaged_materials"].size(), 0)

	# Incinerated corpse destroys ALL anatomical drops
	var burned_res: Dictionary = SurgicalLootSystem.evaluate_enemy_excision(enemy, hp_map, true, 0.50)
	assert_eq(burned_res["clean_grafts"].size(), 0)
	assert_eq(burned_res["damaged_materials"].size(), 0)
	assert_eq(burned_res["destroyed_slots"].size(), 3)
