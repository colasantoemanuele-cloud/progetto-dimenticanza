class_name ArmorData
extends ItemData

## Clinical garment / armor definition (12 pieces, SLOT ARMOR — CATALOG_ITEMS_WEAPONS.md).
## Crucial for 0-Graft Pure Human Runs (0 Corruption, 0 Somatic Dissociation).

@export_range(0, 10, 1) var damage_reduction: int = 1
@export_range(-0.30, 0.30, 0.01) var evasion_modifier: float = 0.0
@export_range(0, 3, 1) var quick_pocket_bonus: int = 0
@export_range(0.0, 1.0, 0.05) var resist_bleed: float = 0.0
@export_range(0.0, 1.0, 0.05) var resist_acid: float = 0.0
@export_range(0.0, 1.0, 0.05) var resist_spores: float = 0.0
@export_range(0.0, 1.0, 0.05) var resist_psychic: float = 0.0
@export var causes_instability: bool = false
@export var passive_tags: Array[StringName] = []
