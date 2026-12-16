class_name FightPitManager
extends RefCounted

## Sin of Wrath — "La Fossa di Ferro" (slum_iron_pit) Underground Martial Arts Manager (Week 10).
## Launches real encounters on CombatManager with entry fees, rulesets, real damage,
## Obol prize payouts, and Wrath Operational Memory generation.

enum PitRule {
	STANDARD_CAGE = 0,     # Standard weapons & kinesis allowed, normal payout
	BARE_KNUCKLE_PURIST = 1, # High-honor brawl, +40% Obol payout & guaranteed Wrath memory on win
	NO_QUARTER_BLOOD = 2,  # Brutal bout, +75% Obol payout, +4 Corruption
}

const FIGHTER_TIERS: Array[Dictionary] = [
	{
		"tier": 1,
		"id": &"pit_brawler",
		"name": "Lottatore della Fossa",
		"entry_fee": 15,
		"prize_obols": 35,
		"path": "res://data/enemies/hub/pit_brawler.tres",
	},
	{
		"tier": 2,
		"id": &"pit_iron_grappler",
		"name": "Lottatore d'Ottone della Fossa",
		"entry_fee": 25,
		"prize_obols": 65,
		"path": "res://data/enemies/hub/pit_iron_grappler.tres",
	},
	{
		"tier": 3,
		"id": &"pit_champion",
		"name": "Campione della Fossa di Ferro",
		"entry_fee": 40,
		"prize_obols": 120,
		"path": "res://data/enemies/hub/pit_champion.tres",
	},
]

var active_tier: int = 0
var active_rule: PitRule = PitRule.STANDARD_CAGE
var bout_in_progress: bool = false


func get_fighter_roster() -> Array[Dictionary]:
	return FIGHTER_TIERS.duplicate(true)


func get_tier_config(tier: int) -> Dictionary:
	for cfg: Dictionary in FIGHTER_TIERS:
		if int(cfg["tier"]) == tier:
			return cfg
	return {}


## Enters a Fight Pit bout: deducts entry fee + Synaptic Saturation, loads EnemyData, and starts CombatManager.
func enter_bout(tier: int, rule: PitRule, combat_manager: CombatManager = null) -> Dictionary:
	var cfg: Dictionary = get_tier_config(tier)
	if cfg.is_empty():
		return { "ok": false, "reason": "INVALID_TIER" }
	if HubEconomyManager.get_remaining_saturation() < 1:
		return { "ok": false, "reason": "SYNAPTIC_SATURATION_FULL" }
	var fee: int = int(cfg["entry_fee"])
	if GameState.obols < fee:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }

	var enemy: EnemyData = ResourceLoader.load(String(cfg["path"])) as EnemyData
	if enemy == null:
		return { "ok": false, "reason": "MISSING_FIGHTER_RESOURCE" }

	GameState.spend_obols(fee)
	GameState.hub_saturation_used += 1
	active_tier = tier
	active_rule = rule
	bout_in_progress = true
	if rule == PitRule.NO_QUARTER_BLOOD:
		MindViceManager.add_corruption(4.0)

	if combat_manager != null:
		combat_manager.start_combat(enemy)

	return {
		"ok": true,
		"tier": tier,
		"rule": rule,
		"fee_paid": fee,
		"enemy": enemy,
	}


## Resolves payout & Wrath Operational Memory once CombatManager finishes the bout.
func resolve_bout_result(final_state: CombatManager.CombatState) -> Dictionary:
	if not bout_in_progress:
		return { "ok": false, "reason": "NO_ACTIVE_BOUT" }
	bout_in_progress = false
	var cfg: Dictionary = get_tier_config(active_tier)
	var base_prize: int = int(cfg.get("prize_obols", 30))
	var mult: float = 1.0
	if active_rule == PitRule.BARE_KNUCKLE_PURIST:
		mult = 1.4
	elif active_rule == PitRule.NO_QUARTER_BLOOD:
		mult = 1.75

	var won: bool = (
		final_state == CombatManager.CombatState.VICTORY
		or final_state == CombatManager.CombatState.SPARED_INCAPACITATED
	)
	var payout: int = int(round(float(base_prize) * mult)) if won else 0
	if payout > 0:
		GameState.add_obols(payout)

	var mem_id: StringName = StringName("wrath_pit_t%d_%d" % [active_tier, GameState.hub_saturation_used])
	var unlocked_mem: bool = false
	if won and MemoryChainManager != null:
		unlocked_mem = MemoryChainManager.register_strong_experience(
			mem_id,
			"Sangue nella Fossa di Ferro (Tier %d)" % active_tier,
			"Vittoria brutale nella gabbia ottagonale dei Bassifondi."
		)

	return {
		"ok": true,
		"won": won,
		"payout_obols": payout,
		"memory_generated": unlocked_mem,
		"memory_id": mem_id if unlocked_mem else &"",
	}
