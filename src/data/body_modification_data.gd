class_name BodyModificationData
extends Resource

## Modular anatomical layer modification / graft / cortical implant definition (CATALOG_ANATOMY_GRAFTS.md).
## Unifies biological, necrotic, cybernetic, synaptic, oneiric, and cosmic grafts into a single schema.

enum BodyLayer {
	SKIN = 0,
	MUSCLES = 1,
	ORGANS = 2,
	BONES = 3,
	NERVOUS_SNP = 4,
	NERVOUS_SNC = 5,
}

@export var mod_id: StringName = &""
@export var name_key: String = ""
@export var description_key: String = ""
@export var graft_type: GameEnums.GraftType = GameEnums.GraftType.BIO
@export var is_baseline_human: bool = false
@export var layer: BodyLayer = BodyLayer.ORGANS
@export var sub_region: StringName = &""
@export var slot_id: StringName = &"heart"
@export var is_regional_capable: bool = false
@export var is_full_layer: bool = false
@export var segment: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
## Set to BrainLobeData.BrainLobeType int value (0..5) for SNC cortical lobe grafts; -1 otherwise.
@export_range(-1, 5, 1) var target_lobe: int = -1
@export var plate_path: String = ""
@export_range(1, 4, 1) var tier: int = 1

## Stat bonuses
@export_range(0, 200, 1) var max_hp_bonus: int = 0
@export_range(-0.50, 0.50, 0.01) var accuracy_bonus: float = 0.0
@export_range(-0.50, 0.50, 0.01) var evasion_bonus: float = 0.0
@export_range(0.0, 1.0, 0.05) var sever_bonus: float = 0.0
@export_range(0, 30, 1) var damage_reduction: int = 0
@export_range(0.0, 1.0, 0.01) var bleed_resist: float = 0.0
@export_range(0.0, 1.0, 0.01) var toxin_resist: float = 0.0
@export_range(0.0, 1.0, 0.01) var stress_recovery_bonus: float = 0.0
@export_range(0.0, 1.0, 0.01) var consumable_efficacy_bonus: float = 0.0
@export var passive_tags: Array[StringName] = []

## Installation costs (CATALOG_ANATOMY_GRAFTS.md)
@export_range(0.0, 40.0, 0.5) var corruption_cost: float = 0.0
@export_range(0.0, 40.0, 0.5) var dissociation_cost: float = 0.0
@export_range(0.0, 1.0, 0.01) var instability_cost: float = 0.0
@export_range(0.0, 30.0, 0.5) var self_erosion_cost: float = 0.0
@export_range(0, 999, 1) var obol_upgrade_cost: int = 12
@export var visual_tint: Color = Color(0.84, 0.72, 0.48, 1.0)

## Derived compatibility properties for transitional callers (deprecated in favor of graft_type).
var is_cybernetic: bool:
	get:
		return graft_type == GameEnums.GraftType.CYBER
	set(value):
		if value:
			graft_type = GameEnums.GraftType.CYBER

var is_biological: bool:
	get:
		return graft_type != GameEnums.GraftType.CYBER
	set(value):
		if value and graft_type == GameEnums.GraftType.CYBER:
			graft_type = GameEnums.GraftType.BIO


func get_u_curve_weight() -> float:
	if is_baseline_human:
		return 0.0
	if is_full_layer:
		return 1.5
	if is_regional_capable:
		return 0.25
	return 1.0
