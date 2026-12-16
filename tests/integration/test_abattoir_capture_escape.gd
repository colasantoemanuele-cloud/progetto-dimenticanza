extends GutTest

## Integration Tests for Secret Abattoir VIP Mode & Aristocratic Vengeance Non-Lethal Capture/Escape (Week 10).


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func test_vip_abattoir_safe_extraction_blocked_for_inextractor_and_atrocity_affection_rejection() -> void:
	# 1. Inextractor reaches VIP Trust >= 50 -> Safe Extraction strictly BLOCKED, Atrocity Chambers allowed
	var inex: OriginData = ResourceLoader.load("res://data/origins/origin_inextractor.tres") as OriginData
	GameState.initialize_from_clinical_intake(inex, GameEnums.MacroKinesisSchool.VOIDKINESIS, false)
	GameState.add_obols(250)
	GameState.add_aristocrat_trust(50)
	assert_true(AbattoirAndCaptureSystem.is_vip_unlocked())
	assert_true(GameState.abattoir_discovered)

	var inex_ex: Dictionary = AbattoirAndCaptureSystem.perform_vip_safe_extraction(GameEnums.ResonanceTag.VOID)
	assert_false(bool(inex_ex["ok"]))
	assert_eq(String(inex_ex["reason"]), "INEXTRACTOR_CANNOT_EXTRACT")

	# 2. Druid reaches VIP Trust >= 50 -> 100% Safe Extraction succeeds!
	var druid: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
	GameState.initialize_from_clinical_intake(druid, GameEnums.MacroKinesisSchool.BIOKINESIS, false)
	GameState.add_obols(250)
	GameState.add_aristocrat_trust(50)

	var vip_ex: Dictionary = AbattoirAndCaptureSystem.perform_vip_safe_extraction(GameEnums.ResonanceTag.AFFECTION)
	assert_true(bool(vip_ex["ok"]))
	assert_eq(GameState.get_exo_memory(GameEnums.ResonanceTag.AFFECTION), 3)

	# 3. Atrocity Chamber: 0 physical damage, 100% memory yield, high Affection rejection stress when [AFFECTION] intact!
	var hp_before: int = GameState.player_hp
	var atr1: Dictionary = AbattoirAndCaptureSystem.perform_atrocity_chamber()
	assert_true(bool(atr1["ok"]))
	assert_eq(int(atr1["physical_damage"]), 0)
	assert_eq(GameState.player_hp, hp_before)
	assert_true(bool(atr1["memory_generated"]))
	assert_almost_eq(float(atr1["affection_rejection_stress"]), 22.0, 0.01)

	# Burn [AFFECTION] Core Memory -> rejection stress drops sharply!
	GameState.burn_core_memory(&"core_affection_elena")
	var atr2: Dictionary = AbattoirAndCaptureSystem.perform_atrocity_chamber()
	assert_true(bool(atr2["ok"]))
	assert_almost_eq(float(atr2["affection_rejection_stress"]), 4.0, 0.01)


func test_non_lethal_captor_defeat_triggers_zero_softlock_escape_for_pure_human_zero_grafts() -> void:
	# Pure Human 0-Graft Unawakened Inextractor (hardest possible escape case — zero grafts, zero kinesis!)
	var inex: OriginData = ResourceLoader.load("res://data/origins/origin_inextractor.tres") as OriginData
	GameState.initialize_from_clinical_intake(inex, GameEnums.MacroKinesisSchool.MATERIOKINESIS, false)
	assert_eq(GameState.anatomy_system.get_installed_graft_count(), 0)
	assert_false(GameState.is_kinesis_awakened)
	var orig_weapon_id: StringName = GameState.inventory_system.equipped_weapon.item_id
	GameState.inventory_system.add_consumable(&"bandage", 2)
	var expected_bandages: int = GameState.inventory_system.get_consumable_count(&"bandage")

	# 1. Enmity >= 50 -> Elite Captors defeat on CombatManager triggers CAPTURED (NO Game Over!)
	GameState.add_aristocrat_enmity(50)
	assert_true(AbattoirAndCaptureSystem.should_trigger_captor_ambush())
	var captor: EnemyData = AbattoirAndCaptureSystem.load_elite_captor()
	assert_not_null(captor)

	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.start_combat(captor)
	cm._damage_player(999, "Overwhelmed by ether syringes.")
	assert_eq(cm.state, CombatManager.CombatState.CAPTURED, "Losing to Elite Captors must trigger CAPTURED, NEVER Game Over DEFEAT.")

	# 2. Trigger non-lethal capture -> confiscates equipment, discovers Abattoir, creates trauma memory
	var cap_res: Dictionary = AbattoirAndCaptureSystem.trigger_non_lethal_capture()
	assert_true(bool(cap_res["ok"]))
	assert_true(GameState.abattoir_discovered)
	assert_null(GameState.inventory_system.equipped_weapon, "Weapon must be confiscated into detention locker.")
	assert_not_null(MemoryChainManager.get_operational_memory(StringName("op_exp_%s" % String(AbattoirAndCaptureSystem.CAPTURE_MEMORY_ID))))

	# 3. Playable Escape Scene (abattoir_escape.tscn) -> Pure Human breaks straps via Strength, recovers 100% gear, exits to slum_scrap_alley!
	var esc_packed: PackedScene = ResourceLoader.load("res://scenes/hub/abattoir_escape.tscn") as PackedScene
	var esc: AbattoirEscapeController = esc_packed.instantiate() as AbattoirEscapeController
	add_child_autofree(esc)
	esc.start_escape_sequence()

	assert_true(&"strength_pure_human" in AbattoirAndCaptureSystem.get_available_escape_methods())
	assert_true(bool(esc.attempt_break_free(&"strength_pure_human")["ok"]))
	assert_true(bool(esc.attempt_recover_locker()["ok"]))
	assert_not_null(GameState.inventory_system.equipped_weapon, "Confiscated weapon must be fully restored.")
	assert_eq(GameState.inventory_system.equipped_weapon.item_id, orig_weapon_id)
	assert_eq(GameState.inventory_system.get_consumable_count(&"bandage"), expected_bandages)

	var exit_res: Dictionary = esc.attempt_drain_escape()
	assert_true(bool(exit_res["ok"]))
	assert_eq(GameState.current_city_zone, GameEnums.CityZone.SLUMS)
	assert_eq(GameState.current_hub_location_id, &"slum_scrap_alley")
