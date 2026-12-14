class_name ImplantData
extends Resource

## Diegetic SNP cybernetic implant definition (ADR-011, ADR-029).

@export var implant_id: StringName = &""
@export var name_key: String = ""
@export var slot_name: StringName = &"torso"
@export_range(0.0, 100.0, 0.5) var somatic_dissociation_cost: float = 5.0
@export_range(0, 9999, 1) var obol_cost: int = 25
@export_range(0, 100, 1) var attack_bonus: int = 0
@export_range(0, 100, 1) var defense_bonus: int = 0
@export var blocks_snc_tuning: bool = false
