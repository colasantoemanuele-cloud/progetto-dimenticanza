extends GutTest

## Integration Tests for Hub "La Galleria" Systemic Rules (Week 10):
## - Zero Free Refuge Heals (ADR-030)
## - Balance of Terror (Customs, Brass Doctor's Mask <75%, White Guard Insistence, Slum Ambush scaling, Phase 3 Breach)
## - Legal Experiences rapid habituation vs 7 Deadly Sins risks, Synaptic Saturation & Anhedonia
## - 2 Distinct Markets & 2 Distinct Clinics
## - Roaming Black Pope anti-softlock rotation
## - GalleriaCityController scene instantiation (0 errors, 0 orphans)

const TEST_SAVE_ROOT: String = "user://test_w10_hub_rules/"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()
	MetaSaveManager.set_storage_root(TEST_SAVE_ROOT)
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.BIOKINESIS, false)
	GameState.add_obols(300)


func after_each() -> void:
	_cleanup_save_dir()
	MetaSaveManager.set_storage_root(MetaSaveManager.DEFAULT_STORAGE_ROOT)
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func _cleanup_save_dir() -> void:
	var root_abs: String = ProjectSettings.globalize_path(TEST_SAVE_ROOT)
	var saves_abs: String = root_abs.path_join("saves")
	for dir_path: String in [saves_abs, root_abs]:
		var d: DirAccess = DirAccess.open(dir_path)
		if d == null:
			continue
		d.list_dir_begin()
		var fname: String = d.get_next()
		while not fname.is_empty():
			if not d.current_is_dir():
				DirAccess.remove_absolute(dir_path.path_join(fname))
			fname = d.get_next()
		d.list_dir_end()
		DirAccess.remove_absolute(dir_path)


func test_adr030_zero_free_refuge_heals() -> void:
	GameState.player_hp = 42
	MindViceManager.add_synaptic_stress(35.0)
	var stress_before: float = MindViceManager.stress_sinaptico

	var res: Dictionary = HubEconomyManager.use_refuge_rest_or_etcher(1)
	assert_true(bool(res["ok"]), "Refuge Mnemonic Etcher must save cleanly.")
	assert_eq(GameState.player_hp, 42, "Refuge MUST NEVER restore HP for free (ADR-030).")
	assert_almost_eq(MindViceManager.stress_sinaptico, stress_before, 0.01, "Refuge MUST NEVER restore Lucidity/Stress for free (ADR-030).")


func test_balance_of_terror_customs_mask_insistence_slum_ambushes_and_civil_war_breach() -> void:
	# 1. Pure Human 0-grafts, 0% Corruption -> Upper Quarter open, Slum ambush chance high (~45%)
	assert_true(bool(HubEconomyManager.is_upper_quarter_accessible()["allowed"]))
	var pure_ambush: float = HubEconomyManager.get_slum_ambush_chance(&"slum_blood_alley")
	assert_almost_eq(pure_ambush, 0.45, 0.02, "Pure Human with 0 grafts must face ~45% ambush risk in [!] Slum alleys.")

	# 2. Raise Corruption to 55% -> Blocked at Brass Customs in Phase 1-2!
	MindViceManager.add_corruption(55.0)
	assert_false(bool(HubEconomyManager.is_upper_quarter_accessible()["allowed"]), "Corruption >= 50% must block Upper Quarter in Phase 1-2.")
	GameState.set_hub_location(GameEnums.CityZone.MIDCITY, &"mid_brass_customs")
	var enter_res: Dictionary = HubEconomyManager.try_enter_location(&"up_high_customs_plaza")
	assert_false(bool(enter_res["ok"]))
	assert_true(bool(enter_res["can_insist"]))

	# 3. Insist -> spawns White Guard EnemyData & increases aristocrat_enmity by +20!
	var ins: Dictionary = HubEconomyManager.insist_against_denial(&"up_high_customs_plaza")
	assert_not_null(ins["enemy"], "Insisting at Customs must trigger real White Guard combat.")
	assert_eq((ins["enemy"] as EnemyData).enemy_id, &"white_guard")
	assert_eq(GameState.aristocrat_enmity, 20)

	# 4. Equip Brass Doctor's Mask relic -> tolerates up to <75% Corruption!
	var mask: RelicData = ResourceLoader.load("res://data/items/relics/relic_maschera_da_medico_d_ottone.tres") as RelicData
	assert_not_null(mask)
	assert_true(GameState.inventory_system.equip_relic(mask))
	assert_true(bool(HubEconomyManager.is_upper_quarter_accessible()["allowed"]), "Brass Doctor's Mask must extend Customs tolerance to <75%.")

	# 5. At 80% Corruption -> blocked even with Mask, while Slum ambush chance drops to <= 5%!
	MindViceManager.add_corruption(25.0)
	assert_false(bool(HubEconomyManager.is_upper_quarter_accessible()["allowed"]))
	assert_lte(HubEconomyManager.get_slum_ambush_chance(&"slum_blood_alley"), 0.06, "Heavily modified protagonist must deter Slum ambushes (<=5%).")

	# 6. Phase 3 Civil War shatters Brass Customs blockade!
	CivilWarManager.advance_to_phase(GameEnums.CityPhase.PHASE_3_CIVIL_WAR)
	assert_true(bool(HubEconomyManager.is_upper_quarter_accessible()["allowed"]), "Phase 3 Civil War must break Customs blockade.")


func test_legal_rapid_habituation_vs_seven_sins_risks_saturation_and_anhedonia() -> void:
	# 1. Legal Experience habituation: 50% -> 25% -> 10% -> 0%
	assert_almost_eq(HubEconomyManager.get_legal_experience_chance(&"up_opera_house"), 0.50, 0.001)
	var r1: Dictionary = HubEconomyManager.perform_legal_experience(&"up_opera_house", 0.10)
	assert_true(bool(r1["ok"]) and bool(r1["memory_generated"]))
	assert_almost_eq(HubEconomyManager.get_legal_experience_chance(&"up_opera_house"), 0.25, 0.001)

	var r2: Dictionary = HubEconomyManager.perform_legal_experience(&"up_opera_house", 0.40)
	assert_true(bool(r2["ok"]) and not bool(r2["memory_generated"]))
	assert_almost_eq(HubEconomyManager.get_legal_experience_chance(&"up_opera_house"), 0.10, 0.001)

	var r3: Dictionary = HubEconomyManager.perform_legal_experience(&"up_opera_house", 0.50)
	assert_true(bool(r3["ok"]) and not bool(r3["memory_generated"]))
	assert_almost_eq(HubEconomyManager.get_legal_experience_chance(&"up_opera_house"), 0.0, 0.001)

	# Saturation full (3/3 used) -> 4th experience blocked until cycle reset!
	var sat_block: Dictionary = HubEconomyManager.perform_legal_experience(&"up_marble_baths", 0.01)
	assert_false(bool(sat_block["ok"]))
	assert_eq(String(sat_block["reason"]), "SYNAPTIC_SATURATION_FULL")

	# 2. Reset cycle & verify Anhedonia when [PASSION] + [AFFECTION] Core Memories are burned
	HubEconomyManager.reset_cycle_saturation()
	GameState.burn_core_memory(&"core_passion_promise")
	assert_eq(HubEconomyManager.get_max_cycle_saturation(), 2, "Burning [PASSION] reduces max saturation via Anhedonia.")
	GameState.burn_core_memory(&"core_affection_elena")
	assert_eq(HubEconomyManager.get_max_cycle_saturation(), 1, "Burning both [PASSION] and [AFFECTION] clamps saturation to 1.")

	# 3. Reset clean & test concrete risks of Gluttony (Stomach/Liver), Sloth (Self/Lungs/Sleep Extract), Envy (+Enmity)
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_druid.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.BIOKINESIS, false)
	GameState.add_obols(200)

	var glut: Dictionary = HubEconomyManager.perform_sin_experience(&"slum_scrap_mess", 0.05, 0.05)
	assert_true(bool(glut["ok"]) and bool(glut["memory_generated"]) and bool(glut["negative_triggered"]))
	assert_gt(GameState.inventory_system.stomach_load, 0.0)
	assert_gt(GameState.inventory_system.hepatic_toxicity, 0.0)

	var self_before: float = GameState.anatomy_system.sense_of_self
	var sloth: Dictionary = HubEconomyManager.perform_sin_experience(&"slum_ether_den", 0.05, 0.05)
	assert_true(bool(sloth["ok"]) and bool(sloth["negative_triggered"]))
	assert_lt(GameState.anatomy_system.sense_of_self, self_before)
	assert_gt(GameState.inventory_system.lung_contamination, 0.0)

	var envy: Dictionary = HubEconomyManager.perform_sin_experience(&"slum_spy_lodge", 0.05, 0.05)
	assert_true(bool(envy["ok"]) and bool(envy["negative_triggered"]))
	assert_gte(GameState.aristocrat_enmity, 25)


func test_two_distinct_markets_and_two_distinct_clinics() -> void:
	# Legal Market sells legal items (and gives 15% discount to 0-graft Pure Human)
	var legal_cat: Array[Dictionary] = HubEconomyManager.get_legal_market_catalog()
	var black_cat: Array[Dictionary] = HubEconomyManager.get_black_market_catalog()
	assert_gt(legal_cat.size(), 0)
	assert_gt(black_cat.size(), 0)
	assert_true(bool(legal_cat[0]["pure_human_discount"]))

	# Legal Market must reject Black Market contraband; Black Market must sell contraband
	assert_false(bool(HubEconomyManager.buy_market_item(false, &"graft_chitin_skin")["ok"]))
	assert_true(bool(HubEconomyManager.buy_market_item(true, &"graft_chitin_skin")["ok"]))
	assert_true(&"graft_chitin_skin" in GameState.inventory_system.harvested_grafts)

	# Legal Clinic accepts base CYBER, rejects BIO/NECRO/ONEIRIC/COSMIC
	var cyber_mod: BodyModificationData = BodyModificationData.new()
	cyber_mod.graft_type = GameEnums.GraftType.CYBER
	cyber_mod.tier = 1
	var bio_mod: BodyModificationData = ResourceLoader.load("res://data/grafts/graft_chitin_skin.tres") as BodyModificationData
	assert_true(HubEconomyManager.can_legal_clinic_install_graft(cyber_mod))
	assert_false(HubEconomyManager.can_legal_clinic_install_graft(bio_mod))
	assert_true(HubEconomyManager.can_illegal_clinic_install_graft(bio_mod))

	# Illegal Clinic radical Scar Excision lowers corruption_floor with real HP side effect
	MindViceManager.add_corruption(55.0)
	assert_almost_eq(MindViceManager.corruption_floor, 50.0, 0.01)
	var hp_before: int = GameState.player_hp
	var exc: Dictionary = HubEconomyManager.use_illegal_clinic_scar_excision()
	assert_true(bool(exc["ok"]))
	assert_almost_eq(MindViceManager.corruption_floor, 25.0, 0.01)
	assert_lt(GameState.player_hp, hp_before)


func test_roaming_papa_nero_never_softlocks_on_inaccessible_upper_quarter() -> void:
	# Block Upper Quarter via 60% Corruption
	MindViceManager.add_corruption(60.0)
	assert_false(bool(HubEconomyManager.is_upper_quarter_accessible()["allowed"]))

	var test_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	test_rng.seed = 12345
	var visited: Dictionary = {}
	for _i: int in range(12):
		var loc_id: StringName = PapaNeroRoamer.rotate_location(test_rng)
		var loc: HubLocationData = HubEconomyManager.get_location(loc_id)
		assert_not_null(loc)
		assert_true(loc.is_papa_nero_candidate)
		assert_ne(loc.zone, GameEnums.CityZone.UPPER_QUARTER, "Roaming Black Pope must NEVER rotate into inaccessible Upper Quarter.")
		visited[loc_id] = true
	assert_gt(visited.size(), 1, "Black Pope must actually rotate across multiple accessible locations.")


func test_galleria_city_scene_instantiates_cleanly() -> void:
	var packed: PackedScene = ResourceLoader.load("res://scenes/hub/galleria_city.tscn") as PackedScene
	assert_not_null(packed)
	var gal: GalleriaCityController = packed.instantiate() as GalleriaCityController
	add_child_autofree(gal)
	assert_not_null(gal.roulette_overlay)
	assert_not_null(gal.escape_overlay)
	assert_not_null(gal.surgical_table)
	assert_not_null(gal.combat_overlay)
