extends GutTest

## Unit Tests for 4 City Phases, 4 Civil War Objectives, All 5 Political Outcomes,
## and MetaSaveManager JSON v2 Round-Trip Persistence of Week 10 Hub State.

const TEST_SAVE_ROOT: String = "user://test_w10_civil_war/"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()
	MetaSaveManager.set_storage_root(TEST_SAVE_ROOT)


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


func test_all_five_civil_war_outcomes_and_phase_gating() -> void:
	# Stance blocked before Phase 3
	assert_false(bool(CivilWarManager.set_stance(GameEnums.CivilWarStance.REVOLUTIONARIES)["ok"]))

	# Enter Phase 3 Civil War
	CivilWarManager.advance_to_phase(GameEnums.CityPhase.PHASE_3_CIVIL_WAR)

	# 1. REV_WIN: Revolutionaries stance + negative war_balance <= -15
	assert_true(bool(CivilWarManager.set_stance(GameEnums.CivilWarStance.REVOLUTIONARIES)["ok"]))
	assert_true(bool(CivilWarManager.complete_war_objective(&"funicular", false)["ok"]))
	assert_eq(GameState.war_balance, -25)
	assert_eq(CivilWarManager.resolve_civil_war_outcome(), GameEnums.CivilWarOutcome.REV_WIN)

	# 2. REV_LOSE: Revolutionaries stance + Aristocrats dominate war_balance > -15
	assert_true(bool(CivilWarManager.complete_war_objective(&"barracks", true)["ok"])) # +5
	assert_true(bool(CivilWarManager.complete_war_objective(&"abattoir_proof", true)["ok"])) # +30
	assert_eq(CivilWarManager.resolve_civil_war_outcome(), GameEnums.CivilWarOutcome.REV_LOSE)

	# 3. ARIST_WIN: Aristocrats stance + positive war_balance >= +15
	assert_true(bool(CivilWarManager.set_stance(GameEnums.CivilWarStance.ARISTOCRATS)["ok"]))
	assert_eq(CivilWarManager.resolve_civil_war_outcome(), GameEnums.CivilWarOutcome.ARIST_WIN)

	# 4. ARIST_LOSE: Aristocrats stance + negative war_balance < +15
	GameState.war_balance = -40
	assert_eq(CivilWarManager.resolve_civil_war_outcome(), GameEnums.CivilWarOutcome.ARIST_LOSE)

	# 5. NEUTRAL: Neutral stance
	assert_true(bool(CivilWarManager.set_stance(GameEnums.CivilWarStance.NEUTRAL)["ok"]))
	assert_eq(CivilWarManager.resolve_civil_war_outcome(), GameEnums.CivilWarOutcome.NEUTRAL)


func test_meta_save_v2_roundtrip_preserves_full_galleria_hub_and_civil_war_state() -> void:
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_telepath.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.SPACEKINESIS, false)
	CivilWarManager.advance_to_phase(GameEnums.CityPhase.PHASE_3_CIVIL_WAR)
	CivilWarManager.set_stance(GameEnums.CivilWarStance.REVOLUTIONARIES)
	CivilWarManager.complete_war_objective(&"sewers", false)
	CivilWarManager.resolve_civil_war_outcome()
	GameState.set_hub_location(GameEnums.CityZone.SLUMS, &"slum_brass_wheel_den")
	GameState.add_aristocrat_trust(55)
	GameState.add_aristocrat_enmity(35)
	GameState.elite_abattoir_uses = 3
	GameState.beloved_false_flag_clued = true
	GameState.papa_nero_location_id = &"slum_black_market"
	GameState.legal_venue_habituation["up_opera_house"] = 2

	assert_true(MetaSaveManager.save_game(1, Vector2.ZERO, "res://scenes/hub/galleria_city.tscn"))

	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()

	var loaded: Dictionary = MetaSaveManager.load_game(1)
	assert_eq(int(loaded.get("version", 0)), 2)
	assert_eq(GameState.city_phase, GameEnums.CityPhase.PHASE_3_CIVIL_WAR)
	assert_eq(GameState.current_city_zone, GameEnums.CityZone.SLUMS)
	assert_eq(GameState.current_hub_location_id, &"slum_brass_wheel_den")
	assert_eq(GameState.aristocrat_trust, 55)
	assert_eq(GameState.aristocrat_enmity, 35)
	assert_true(GameState.abattoir_vip_access)
	assert_eq(GameState.elite_abattoir_uses, 3)
	assert_true(GameState.beloved_false_flag_clued)
	assert_eq(GameState.civil_war_stance, GameEnums.CivilWarStance.REVOLUTIONARIES)
	assert_eq(GameState.war_balance, -20)
	assert_eq(GameState.civil_war_outcome, GameEnums.CivilWarOutcome.REV_WIN)
	assert_eq(GameState.papa_nero_location_id, &"slum_black_market")
	assert_eq(int(GameState.legal_venue_habituation.get("up_opera_house", 0)), 2)
