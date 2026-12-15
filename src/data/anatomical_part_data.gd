class_name AnatomicalPartData
extends Resource

## Targetable enemy body part with brain-housing, evasion penalty, and resonance weakness metadata (ADR-010, ADR-011, W08-C).

const NO_WEAKNESS: int = -1

@export var part_id: StringName = &""
@export var name_key: String = ""
@export var slot: GameEnums.AnatomicalSlot = GameEnums.AnatomicalSlot.TORSO
@export_range(1, 9999, 1) var max_hp: int = 20
@export_range(0, 100, 1) var armor: int = 0
@export_range(-0.90, 0.50, 0.05) var evasion_penalty: float = 0.0
@export var is_brain_housing: bool = false
@export_enum("None:-1", "Space:0", "Affection:1", "Passion:2", "Stillness:3", "Knowledge:4", "Identity:5") var weak_resonance_tag: int = NO_WEAKNESS
@export var available_intents: Array[StringName] = []
@export var is_destroyed: bool = false
