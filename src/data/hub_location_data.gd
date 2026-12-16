class_name HubLocationData
extends Resource

## Data-driven location inside The Gallery hub (ADR-014 — 3 Zones x 20 Locations = 60 .tres).

@export var location_id: StringName = &""
@export var name_key: String = ""
@export var zone: GameEnums.CityZone = GameEnums.CityZone.MIDCITY
@export var role: GameEnums.HubLocationRole = GameEnums.HubLocationRole.NEUTRAL_WORLD
@export var connected_location_ids: Array[StringName] = []
@export var map_coords: Vector2 = Vector2.ZERO
@export var has_street_ambush_risk: bool = false
@export var is_papa_nero_candidate: bool = false
@export var is_hidden_until_discovered: bool = false
@export var is_one_way_exit: bool = false
@export var phase_descriptions: Dictionary = {}

@export var granted_tags: Array[GameEnums.ResonanceTag] = []
@export_range(0, 9999, 1) var obol_cost: int = 10
@export_range(0, 10, 1) var saturation_cost: int = 1
@export_range(-100.0, 100.0, 0.5) var corruption_delta: float = 0.0
@export_range(0.0, 100.0, 0.5) var stress_recovery: float = 0.0


func get_description_for_phase(phase: GameEnums.CityPhase) -> String:
	var key_int: int = int(phase)
	if phase_descriptions.has(key_int):
		return String(phase_descriptions[key_int])
	var key_str: String = str(key_int)
	if phase_descriptions.has(key_str):
		return String(phase_descriptions[key_str])
	if phase_descriptions.has(0):
		return String(phase_descriptions[0])
	return name_key
