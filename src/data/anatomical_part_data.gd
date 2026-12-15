class_name AnatomicalPartData
extends Resource

## Targetable enemy body part with brain-housing, evasion penalty, resonance weakness,
## and Surgical Excision loot metadata (CATALOG_BESTIARY_INTERACTABLES.md, ADR-010, ADR-011).

const NO_WEAKNESS: int = -1

@export var part_id: StringName = &""
@export var name_key: String = ""
@export var slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
@export_range(1, 9999, 1) var max_hp: int = 20
@export_range(0, 100, 1) var armor: int = 0
@export_range(-0.90, 0.50, 0.05) var evasion_penalty: float = 0.0
@export var is_brain_housing: bool = false
@export_enum("None:-1", "Space:0", "Affection:1", "Passion:2", "Time:3", "Knowledge:4", "Void:5") var weak_resonance_tag: int = NO_WEAKNESS
@export var available_intents: Array[StringName] = []
@export var is_destroyed: bool = false

## Surgical Excision post-combat drops (CATALOG_BESTIARY_INTERACTABLES.md):
## >= 50% residual integrity -> clean_excision_graft_id; 1-49% -> damaged_material_id; 0% -> destroyed.
@export var clean_excision_graft_id: StringName = &""
@export var damaged_material_id: StringName = &"surgical_bio_tissue"
