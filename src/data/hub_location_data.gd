class_name HubLocationData
extends Resource

## Location inside The Gallery hub with anti-farming constraints (ADR-014).

@export var location_id: StringName = &""
@export var name_key: String = ""
@export var granted_tags: Array[GameEnums.ResonanceTag] = []
@export_range(0, 9999, 1) var obol_cost: int = 10
@export_range(0, 10, 1) var saturation_cost: int = 1
@export_range(-100.0, 100.0, 0.5) var corruption_delta: float = 0.0
@export_range(0.0, 100.0, 0.5) var stress_recovery: float = 0.0
