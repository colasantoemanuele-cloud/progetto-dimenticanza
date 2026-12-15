class_name BodyModificationData
extends Resource

## Modular anatomical layer modification / graft / implant definition (ADR-033, W08-F).

enum BodyLayer {
	SKIN,
	MUSCLES,
	ORGANS,
	BONES,
	NERVOUS_SNP,
	NERVOUS_SNC,
}

@export var mod_id: StringName = &""
@export var name_key: String = ""
@export var description_key: String = ""
@export var layer: BodyLayer = BodyLayer.ORGANS
@export var sub_region: StringName = &""
@export var slot_id: StringName = &"heart"
@export var plate_path: String = ""
@export var is_cybernetic: bool = false
@export var is_biological: bool = true
@export_range(1, 3, 1) var tier: int = 1
@export_range(0, 200, 1) var max_hp_bonus: int = 0
@export_range(-0.50, 0.50, 0.01) var accuracy_bonus: float = 0.0
@export_range(0.0, 1.0, 0.05) var sever_bonus: float = 0.0
@export_range(0, 30, 1) var damage_reduction: int = 0
@export_range(0.0, 1.0, 0.01) var bleed_resist: float = 0.0
@export_range(0.0, 1.0, 0.01) var toxin_resist: float = 0.0
@export_range(0.0, 1.0, 0.01) var stress_recovery_bonus: float = 0.0
@export_range(0.0, 1.0, 0.01) var consumable_efficacy_bonus: float = 0.0
@export_range(0.0, 40.0, 0.5) var dissociation_cost: float = 0.0
@export_range(0, 999, 1) var obol_upgrade_cost: int = 12
@export var visual_tint: Color = Color(0.84, 0.72, 0.48, 1.0)
