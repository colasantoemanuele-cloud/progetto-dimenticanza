class_name ConsumableData
extends ItemData

## Medical trauma item, serum/drug (with chemical roulette visual appearance & organ toxicity load),
## or offensive throwable (CATALOG_ITEMS_WEAPONS.md).

@export var consumable_category: GameEnums.ConsumableCategory = GameEnums.ConsumableCategory.TRAUMA
@export var organ_load_target: GameEnums.OrganLoadTarget = GameEnums.OrganLoadTarget.NONE
@export_range(-100.0, 100.0, 1.0) var hepatic_toxicity_delta: float = 0.0
@export_range(-100.0, 100.0, 1.0) var organ_load_delta: float = 0.0
## Glass vial color / container shape preserved when Operational Memory is burned ("???").
@export var glass_appearance_key: String = ""
@export_range(0, 2, 1) var ap_cost: int = 1

@export_range(-100, 200, 1) var hp_restore: int = 0
@export_range(-100.0, 100.0, 1.0) var lucidity_restore: float = 0.0
@export_range(-100.0, 100.0, 1.0) var stress_delta: float = 0.0
@export_range(-100.0, 100.0, 1.0) var corruption_delta: float = 0.0
@export_range(-100.0, 100.0, 1.0) var dissociation_delta: float = 0.0
@export_range(-50.0, 50.0, 1.0) var self_erosion_delta: float = 0.0
@export_range(0, 2, 1) var ap_bonus_next_turn: int = 0
@export var clears_hepatic_toxicity: bool = false
@export var status_clears: Array[StringName] = []
@export var status_applies: Array[StringName] = []
