class_name EnemyData
extends Resource

## Enemy definition for frontal solo anatomical combat (ADR-010, ADR-011, ADR-023).

@export var enemy_id: StringName = &""
@export var name_key: String = ""
@export var biology_state: GameEnums.TargetBiologyState = GameEnums.TargetBiologyState.AWAKE_HUMAN
@export var parts: Array[AnatomicalPartData] = []
@export var base_distance: GameEnums.CombatDistance = GameEnums.CombatDistance.MID
@export_range(0, 9999, 1) var obol_reward: int = 10
@export var exo_memory_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.PASSION
@export_range(0, 100, 1) var exo_memory_yield: int = 10
@export var is_boss: bool = false
