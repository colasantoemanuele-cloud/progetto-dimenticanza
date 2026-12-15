class_name KinesisData
extends Resource

## Playable SNC Kinesis definition (ADR-006, ADR-007, ADR-008, ADR-009).

@export var kinesis_id: StringName = &""
@export var name_key: String = ""
@export var kinesis_type: GameEnums.KinesisType = GameEnums.KinesisType.TELEKINESIS
@export var resonance_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.SPACE
@export_range(1, 2, 1) var ap_cost_minor: int = 1
@export_range(1, 2, 1) var ap_cost_heavy: int = 2
@export_range(0, 100, 1) var buffer_cost: int = 10
@export_range(0, 500, 1) var base_damage: int = 15
@export var can_incinerate_corpse: bool = false
@export var valid_distances: Array[GameEnums.CombatDistance] = [
	GameEnums.CombatDistance.MELEE,
	GameEnums.CombatDistance.MID,
]
@export var spells: Array[KinesisSpellData] = []
