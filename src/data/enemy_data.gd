class_name EnemyData
extends Resource

## Enemy definition for frontal solo anatomical combat & Surgical Excision (CATALOG_BESTIARY_INTERACTABLES.md).

@export var enemy_id: StringName = &""
@export var name_key: String = ""
@export_range(1, 4, 1) var enemy_tier: int = 1
@export var archetype_role: StringName = &"standard"
@export var preferred_extraction_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.LIMBIC_PREVERBAL
@export var biology_state: GameEnums.TargetBiologyState = GameEnums.TargetBiologyState.AWAKE_HUMAN
@export var parts: Array[AnatomicalPartData] = []
@export var base_distance: GameEnums.CombatDistance = GameEnums.CombatDistance.MID
@export_range(0, 9999, 1) var obol_reward: int = 10
@export var exo_memory_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.PASSION
@export_range(0, 100, 1) var exo_memory_yield: int = 10
@export var is_boss: bool = false
@export var boss_condition_drop_id: StringName = &""
@export var operational_memory_id: StringName = &""
