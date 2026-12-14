class_name CoreMemoryData
extends Resource

## One of the 6 irreversible Core Memories forged during character creation (ADR-001, ADR-009, ADR-018).

@export var memory_id: StringName = &""
@export var title_key: String = ""
@export var description_key: String = ""
@export var resonance_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.SPACE
@export var is_beloved_anchor: bool = false
@export var is_burned: bool = false
@export_range(1.0, 50.0, 0.5) var forgetfulness_weight: float = 10.0
