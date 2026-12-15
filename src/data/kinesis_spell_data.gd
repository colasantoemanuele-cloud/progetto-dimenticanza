class_name KinesisSpellData
extends Resource

## Individual spell entry inside a Macro-Kinesis School grimoire (CATALOG_KINESIS.md).
## Invariant: ap_cost (1 or 2) NEVER decreases across Rank 1 -> Rank 3.

@export var spell_id: StringName = &""
@export var name_key: String = ""
@export var description_key: String = ""
@export var macro_school: GameEnums.MacroKinesisSchool = GameEnums.MacroKinesisSchool.BIOKINESIS
@export var spell_tier: GameEnums.SpellTier = GameEnums.SpellTier.BASE
@export var required_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE
@export var specialization_id: StringName = &""
@export var required_lobe: BrainLobeData.BrainLobeType = BrainLobeData.BrainLobeType.FRONTAL

@export_range(1, 2, 1) var ap_cost: int = 1
@export_range(0, 100, 1) var buffer_cost: int = 6
@export_range(0.0, 100.0, 0.5) var corruption_cost: float = 0.0
@export_range(0, 500, 1) var base_damage: int = 12
@export_range(0.5, 4.0, 0.05) var sever_multiplier: float = 1.0
@export_range(0.10, 1.0, 0.02) var base_accuracy: float = 0.90
@export var is_sure_hit: bool = false
@export var is_multi_part_cleave: bool = false
@export var applies_bleed: bool = false
@export_range(0, 200, 1) var heals_self: int = 0
@export_range(0, 50, 1) var self_armor_bonus: int = 0
@export var can_incinerate_corpse: bool = false
@export var valid_distances: Array[GameEnums.CombatDistance] = [
	GameEnums.CombatDistance.MELEE,
	GameEnums.CombatDistance.MID,
	GameEnums.CombatDistance.FAR,
]
@export var requires_target: bool = true

## Out-of-combat immersive-sim tags (e.g. suture_flesh, cut_metal, clear_spores, power_circuit, reveal_void).
@export var world_tags: Array[StringName] = []
@export var world_use_description_key: String = ""

## Rank 1 -> Rank 3 progression metadata (ap_cost is strictly invariant).
@export_range(0.0, 0.50, 0.05) var rank_2_buffer_discount: float = 0.25
@export_range(0.0, 0.50, 0.05) var rank_2_corruption_discount: float = 0.20
@export_range(0.0, 0.30, 0.02) var rank_2_accuracy_bonus: float = 0.10
@export_range(1.0, 1.50, 0.05) var rank_2_power_multiplier: float = 1.20
@export var rank_3_tactical_modifier_key: String = ""
@export var rank_3_sure_hit_on_wounded: bool = false
@export var rank_3_silent_world_use: bool = true


func get_effective_stats_for_rank(rank: int) -> Dictionary:
	var clamped_rank: int = clampi(rank, 1, 3)
	var eff_buffer: int = buffer_cost
	var eff_corruption: float = corruption_cost
	var eff_damage: int = base_damage
	var eff_sever: float = sever_multiplier
	var eff_accuracy: float = base_accuracy
	var world_cost_mult: float = 1.0
	var silent_world: bool = false
	var tactical_mod: String = ""

	if clamped_rank >= 2:
		if buffer_cost > 0:
			eff_buffer = maxi(1, int(round(float(buffer_cost) * (1.0 - rank_2_buffer_discount))))
		if corruption_cost > 0.0:
			eff_corruption = maxf(0.0, corruption_cost * (1.0 - rank_2_corruption_discount))
		eff_accuracy = minf(1.0, base_accuracy + rank_2_accuracy_bonus)
		if base_damage > 0:
			eff_damage = int(round(float(base_damage) * rank_2_power_multiplier))
		elif sever_multiplier > 1.0:
			eff_sever = sever_multiplier * rank_2_power_multiplier
		world_cost_mult = 0.5

	if clamped_rank >= 3:
		tactical_mod = rank_3_tactical_modifier_key
		silent_world = rank_3_silent_world_use

	return {
		"rank": clamped_rank,
		"ap_cost": ap_cost, # Invariant: NEVER reduced by Rank!
		"buffer_cost": eff_buffer,
		"corruption_cost": eff_corruption,
		"base_damage": eff_damage,
		"sever_multiplier": eff_sever,
		"base_accuracy": eff_accuracy,
		"world_cost_multiplier": world_cost_mult,
		"silent_world_use": silent_world,
		"tactical_modifier_key": tactical_mod,
		"sure_hit_on_wounded": clamped_rank >= 3 and rank_3_sure_hit_on_wounded,
	}
