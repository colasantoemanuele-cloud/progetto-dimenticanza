class_name InteractableData
extends Resource

## Data-driven 3-tier environmental horror interactable definition (W08-C).
## Supports GOOD_MINOR, multi-step GOOD_MAJOR, NEUTRAL, BAD_IMMEDIATE, and BAD_DELAYED outcomes.

const NO_MEMORY_TAG: int = -1

@export var interactable_id: StringName = &""
@export var title_key: String = ""
@export var inspect_text_key: String = ""
@export var locked_text_key: String = ""
@export var consumed_text_key: String = ""
@export var outcome_type: GameEnums.InteractionOutcomeType = GameEnums.InteractionOutcomeType.NEUTRAL
@export var required_flag: StringName = &""
@export var sets_flag: StringName = &""
@export_range(0, 9999, 1) var grants_obols: int = 0
@export var grants_item_id: StringName = &""
@export_enum("None:-1", "Space:0", "Affection:1", "Passion:2", "Stillness:3", "Knowledge:4", "Identity:5") var grants_memory_tag: int = NO_MEMORY_TAG
@export_range(0, 100, 1) var grants_experience_amount: int = 15
@export_range(0, 200, 1) var damage_hp: int = 0
@export_range(-100.0, 100.0, 0.5) var corruption_delta: float = 0.0
@export var status_effect: StringName = &""
@export var delayed_npc_hostility_flag: StringName = &""
@export var one_shot: bool = false
