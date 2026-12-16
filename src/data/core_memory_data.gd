class_name CoreMemoryData
extends Resource

## One of the 6 irreversible Core Memories (CATALOG_MEMORIES_ORIGINS.md, ADR-001).
## Burnable only for Overcast or Supreme/Forbidden spells (non-renewable).

@export var memory_id: StringName = &""
@export var title_key: String = ""
@export var description_key: String = ""
@export var resonance_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.SPACE
@export var is_beloved_anchor: bool = false
@export var is_burned: bool = false
@export_range(1.0, 50.0, 0.5) var forgetfulness_weight: float = 15.0
@export var narrative_amputation_id: StringName = &""
