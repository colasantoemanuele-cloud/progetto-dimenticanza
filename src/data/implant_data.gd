class_name ImplantData
extends Resource

## DEPRECATED (Phase 2.5 Content Lock — Week 09A): Unified into BodyModificationData.
## Retained strictly for backward compatibility with legacy W01–W08 tests until retired in Week 09B.

@export var implant_id: StringName = &""
@export var name_key: String = ""
@export var slot_name: StringName = &"torso"
@export_range(0.0, 100.0, 0.5) var somatic_dissociation_cost: float = 5.0
@export_range(0, 9999, 1) var obol_cost: int = 25
@export_range(0, 100, 1) var attack_bonus: int = 0
@export_range(0, 100, 1) var defense_bonus: int = 0
@export var blocks_snc_tuning: bool = false


func to_body_modification() -> BodyModificationData:
	var mod: BodyModificationData = BodyModificationData.new()
	mod.mod_id = implant_id
	mod.name_key = name_key
	mod.graft_type = GameEnums.GraftType.CYBER
	mod.is_baseline_human = false
	mod.layer = BodyModificationData.BodyLayer.ORGANS
	mod.slot_id = slot_name
	mod.dissociation_cost = somatic_dissociation_cost
	mod.obol_upgrade_cost = obol_cost
	mod.damage_reduction = defense_bonus
	return mod
