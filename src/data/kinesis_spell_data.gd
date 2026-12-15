class_name KinesisSpellData
extends Resource

## Individual spell entry inside a Kinesis grimoire (ADR-003, ADR-009, ADR-027 v2, W08-C).

@export var spell_id: StringName = &""
@export var name_key: String = ""
@export var description_key: String = ""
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
