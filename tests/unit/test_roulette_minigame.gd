extends GutTest

## Unit Tests for Playable European Roulette (0-36) — Sin of Greed (scenes/hub/vice_casino.tscn).


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()
	GameState.add_obols(200)


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MemoryChainManager.reset_and_initialize()


func test_european_roulette_pocket_distribution_and_payout_math() -> void:
	var reds: int = 0
	var blacks: int = 0
	for n: int in range(0, 37):
		if RouletteMinigame.is_red(n):
			reds += 1
		if RouletteMinigame.is_black(n):
			blacks += 1
	assert_eq(reds, 18, "European Roulette must have exactly 18 Red numbers.")
	assert_eq(blacks, 18, "European Roulette must have exactly 18 Black numbers.")
	assert_false(RouletteMinigame.is_red(0))
	assert_false(RouletteMinigame.is_black(0))

	# Zero loses outside bets, wins Straight 0 (36x)
	assert_false(RouletteMinigame.evaluate_bet_win(RouletteMinigame.BetType.RED, 0, 0))
	assert_false(RouletteMinigame.evaluate_bet_win(RouletteMinigame.BetType.EVEN, 0, 0))
	assert_false(RouletteMinigame.evaluate_bet_win(RouletteMinigame.BetType.DOZEN_1, 0, 0))
	assert_true(RouletteMinigame.evaluate_bet_win(RouletteMinigame.BetType.STRAIGHT, 0, 0))

	assert_eq(RouletteMinigame.get_payout_multiplier(RouletteMinigame.BetType.RED), 2)
	assert_eq(RouletteMinigame.get_payout_multiplier(RouletteMinigame.BetType.DOZEN_2), 3)
	assert_eq(RouletteMinigame.get_payout_multiplier(RouletteMinigame.BetType.STRAIGHT), 36)


func test_roulette_scene_wagers_high_stake_memory_pickpocket_and_oboli_amnesia() -> void:
	var packed: PackedScene = ResourceLoader.load("res://scenes/hub/vice_casino.tscn") as PackedScene
	var roul: RouletteMinigame = packed.instantiate() as RouletteMinigame
	add_child_autofree(roul)

	# 1. Straight bet on 17 wins 36x + high stake (>= 20) forges Greed Operational Memory (no pickpocket)
	var op_before: int = MemoryChainManager.get_intact_operational_count()
	var win_res: Dictionary = roul.place_bet_and_spin(RouletteMinigame.BetType.STRAIGHT, 20, 17, 17, 0.90)
	assert_true(bool(win_res["ok"]) and bool(win_res["won"]))
	assert_eq(int(win_res["payout"]), 720)
	assert_true(bool(win_res["memory_generated"]))
	assert_eq(MemoryChainManager.get_intact_operational_count(), op_before + 1)
	assert_eq(GameState.obols, 200 - 20 + 720)

	# 2. Pickpocket risk triggers when forced_risk_roll < 0.25
	var obols_before: int = GameState.obols
	var pp_res: Dictionary = roul.place_bet_and_spin(RouletteMinigame.BetType.RED, 10, 0, 2, 0.05)
	assert_true(bool(pp_res["ok"]) and not bool(pp_res["won"]))
	assert_true(bool(pp_res["pickpocket_triggered"]))
	assert_gt(int(pp_res["stolen_obols"]), 0)
	assert_lt(GameState.obols, obols_before - 10)

	# 3. Burning op_currency_oboli masks Obol display to "???"
	assert_true(MemoryChainManager.burn_operational_memory(&"op_currency_oboli"))
	roul.refresh_ui()
	assert_eq(roul._format_obols(GameState.obols), "???")
