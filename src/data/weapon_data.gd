class_name WeaponData
extends ItemData

## Physical weapon definition across Tier 1-4 (CATALOG_ITEMS_WEAPONS.md).

@export var valid_distances: Array[GameEnums.CombatDistance] = [
	GameEnums.CombatDistance.MELEE,
]
@export_range(1, 500, 1) var base_damage: int = 10
@export_range(0.2, 4.0, 0.05) var sever_multiplier: float = 1.0
@export_range(-0.30, 0.30, 0.01) var accuracy_modifier: float = 0.0
@export_range(1, 2, 1) var ap_cost: int = 1
@export var is_two_handed: bool = false
@export var ammo_item_id: StringName = &""
@export_range(0.0, 1.0, 0.05) var armor_penetration: float = 0.0
@export_range(0, 3, 1) var noise_level: int = 1
@export var can_incinerate_corpse: bool = false
@export var special_effect_tags: Array[StringName] = []
