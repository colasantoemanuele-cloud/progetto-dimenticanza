class_name ItemData
extends Resource

## Base Resource for all physical equipment, consumables, relics, and tools (CATALOG_ITEMS_WEAPONS.md).
## NO Crafting system exists in Progetto Dimenticanza.

@export var item_id: StringName = &""
@export var name_key: String = ""
@export var description_key: String = ""
@export_range(1, 4, 1) var tier: int = 1
@export_range(0, 9999, 1) var obol_value: int = 10
## Linked OperationalMemoryData ID; when burned, name/stats mask to "???".
@export var operational_memory_id: StringName = &""
## Diegetic visual description shown even under amnesia (e.g., "Amber glass vial", "White gauze roll").
@export var visual_appearance_key: String = ""
@export var stackable: bool = false
