extends GutTest

## Integration Tests for Sin of Wrath — "La Fossa di Ferro" (FightPitManager + CombatManager).


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()
	var orig: OriginData = ResourceLoader.load("res://data/origins/origin_necromancer.tres") as OriginData
	GameState.initialize_from_clinical_intake(orig, GameEnums.MacroKinesisSchool.BIOKINESIS, false)
	GameState.add_obols(100)


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func test_all_three_pit_fighters_load_and_bout_resolves_payout_and_wrath_memory() -> void:
	var pit: FightPitManager = FightPitManager.new()
	for tier: int in [1, 2, 3]:
		var cfg: Dictionary = pit.get_tier_config(tier)
		var fighter: EnemyData = ResourceLoader.load(String(cfg["path"])) as EnemyData
		assert_not_null(fighter, "Fight Pit Tier %d fighter .tres must load cleanly." % tier)

	var cm: CombatManager = CombatManager.new()
	add_child_autofree(cm)
	cm.rng.seed = 77

	var obols_before: int = GameState.obols
	var op_before: int = MemoryChainManager.get_intact_operational_count()
	var enter: Dictionary = pit.enter_bout(1, FightPitManager.PitRule.BARE_KNUCKLE_PURIST, cm)
	assert_true(bool(enter["ok"]))
	assert_eq(GameState.obols, obols_before - 15)
	assert_eq(cm.state, CombatManager.CombatState.PLAYER_TURN)
	assert_eq(cm.enemy_data.enemy_id, &"pit_brawler")

	# Simulate real victory on CombatManager -> resolve payout (35 * 1.4 = 49 Obols) + Wrath memory
	var res: Dictionary = pit.resolve_bout_result(CombatManager.CombatState.VICTORY)
	assert_true(bool(res["ok"]) and bool(res["won"]))
	assert_eq(int(res["payout_obols"]), 49)
	assert_true(bool(res["memory_generated"]))
	assert_eq(GameState.obols, obols_before - 15 + 49)
	assert_gt(MemoryChainManager.get_intact_operational_count(), op_before)
