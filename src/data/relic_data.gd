class_name RelicData
extends ItemData

## Equippable Relic / Accessory (max 2 active slots, Tier 1-3 — CATALOG_ITEMS_WEAPONS.md).

## Exclusive Pure Human Run flag (e.g. Sigillo dell'Uomo Integro requires 0 installed grafts).
@export var requires_zero_grafts: bool = false
@export_range(0, 100, 1) var max_hp_bonus: int = 0
@export_range(0, 10, 1) var damage_reduction_bonus: int = 0
@export_range(-0.20, 0.30, 0.01) var accuracy_bonus: float = 0.0
@export_range(0.0, 0.50, 0.01) var extraction_yield_bonus: float = 0.0
@export_range(0.0, 0.50, 0.01) var self_erosion_reduction: float = 0.0
## Optional override for SurgicalLootSystem clean excision threshold (e.g. 0.25 for Primary's Lucky Scalpel).
@export_range(0.0, 0.50, 0.05) var excision_clean_threshold_override: float = 0.0
@export var passive_tags: Array[StringName] = []
