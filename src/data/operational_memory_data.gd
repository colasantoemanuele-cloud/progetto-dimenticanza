class_name OperationalMemoryData
extends Resource

## Concrete Operational Memory (30 initial + runtime discoveries; ZERO telomeres — CATALOG_MEMORIES_ORIGINS.md).
## Burning an Operational Memory permanently turns its linked entities/UI domains into "???" for the run.

@export var memory_id: StringName = &""
@export var title_key: String = ""
@export var description_key: String = ""
@export var category: GameEnums.OperationalMemoryCategory = GameEnums.OperationalMemoryCategory.WEAPONS_EQUIP
## Entity IDs (weapons, items, enemies, NPCs) whose name/stats become "???" when this memory is burned.
@export var masked_entity_ids: Array[StringName] = []
## UI/world domains (e.g. "combat_odds", "enemy_vitals", "self_organs", "currency_oboli", "map_sector1") masked on burn.
@export var masked_ui_domains: Array[StringName] = []
@export var is_initial_baggage: bool = true
@export var is_strong_experience: bool = false
@export var is_burned: bool = false
