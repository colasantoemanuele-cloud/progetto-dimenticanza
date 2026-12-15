class_name InventorySystem
extends RefCounted

## Manages Weapon, Armor, Relics (max 2), Consumables, Tools, Ammo, Surgical Materials,
## Harvested Grafts, and Organ Toxicity Load (Stomach / Liver / Lungs).
## Strictly NO Crafting system (CATALOG_ITEMS_WEAPONS.md).

const MAX_RELIC_SLOTS: int = 2
const MAX_TOXICITY: float = 100.0
const OVERDOSE_HP_PENALTY: int = 18

var equipped_weapon: WeaponData = null
var equipped_armor: ArmorData = null
var equipped_relics: Array[RelicData] = []

## Quantity maps keyed by item_id (StringName -> int)
var consumables: Dictionary = {}
var tools: Dictionary = {}
var ammo: Dictionary = {}
var surgical_materials: Dictionary = {}

## Registered ItemData definitions for lookup & amnesia masking (StringName -> ItemData)
var item_registry: Dictionary = {}

## Cleanly excised grafts waiting for installation at a Surgical Table
var harvested_grafts: Array[StringName] = []

## Organ load & toxicity telemetry (masked to "???" if op_self_organs is burned)
var hepatic_toxicity: float = 0.0
var stomach_load: float = 0.0
var lung_contamination: float = 0.0


func reset_defaults() -> void:
	equipped_weapon = null
	equipped_armor = null
	equipped_relics.clear()
	consumables.clear()
	tools.clear()
	ammo.clear()
	surgical_materials.clear()
	item_registry.clear()
	harvested_grafts.clear()
	hepatic_toxicity = 0.0
	stomach_load = 0.0
	lung_contamination = 0.0


func register_item_definition(item: ItemData) -> void:
	if item != null and not item.item_id.is_empty():
		item_registry[item.item_id] = item


func get_item_definition(item_id: StringName) -> ItemData:
	return item_registry.get(item_id, null) as ItemData


func equip_weapon(weapon: WeaponData) -> void:
	if weapon == null:
		return
	register_item_definition(weapon)
	equipped_weapon = weapon


func equip_armor(armor: ArmorData) -> void:
	if armor == null:
		return
	register_item_definition(armor)
	equipped_armor = armor


func equip_relic(relic: RelicData) -> bool:
	if relic == null:
		return false
	for existing: RelicData in equipped_relics:
		if existing != null and existing.item_id == relic.item_id:
			return false
	if equipped_relics.size() >= MAX_RELIC_SLOTS:
		return false
	register_item_definition(relic)
	equipped_relics.append(relic)
	return true


func unequip_relic(relic_id: StringName) -> bool:
	for i: int in range(equipped_relics.size()):
		if equipped_relics[i] != null and equipped_relics[i].item_id == relic_id:
			equipped_relics.remove_at(i)
			return true
	return false


func is_zero_graft_bonus_active() -> bool:
	if GameState == null or GameState.anatomy_system == null:
		return true
	return GameState.anatomy_system.get_installed_graft_count() == 0


func get_active_relics() -> Array[RelicData]:
	var active: Array[RelicData] = []
	var zero_grafts: bool = is_zero_graft_bonus_active()
	for relic: RelicData in equipped_relics:
		if relic == null:
			continue
		if relic.requires_zero_grafts and not zero_grafts:
			continue
		active.append(relic)
	return active


func get_total_equipment_dr() -> int:
	var total: int = 0
	if equipped_armor != null:
		total += equipped_armor.damage_reduction
	for relic: RelicData in get_active_relics():
		total += relic.damage_reduction_bonus
	return total


func get_total_equipment_evasion() -> float:
	return equipped_armor.evasion_modifier if equipped_armor != null else 0.0


func get_total_relic_max_hp_bonus() -> int:
	var total: int = 0
	for relic: RelicData in get_active_relics():
		total += relic.max_hp_bonus
	return total


func get_total_relic_accuracy_bonus() -> float:
	var total: float = 0.0
	for relic: RelicData in get_active_relics():
		total += relic.accuracy_bonus
	return total


func get_excision_clean_threshold() -> float:
	var threshold: float = SurgicalLootSystem.DEFAULT_CLEAN_THRESHOLD
	for relic: RelicData in get_active_relics():
		if relic.excision_clean_threshold_override > 0.0:
			threshold = minf(threshold, relic.excision_clean_threshold_override)
	return threshold


func add_consumable(item_id: StringName, amount: int = 1, definition: ConsumableData = null) -> void:
	if amount <= 0 or item_id.is_empty():
		return
	if definition != null:
		register_item_definition(definition)
	consumables[item_id] = int(consumables.get(item_id, 0)) + amount


func get_consumable_count(item_id: StringName) -> int:
	return int(consumables.get(item_id, 0))


func add_tool(tool_id: StringName, amount: int = 1, definition: ItemData = null) -> void:
	if amount <= 0 or tool_id.is_empty():
		return
	if definition != null:
		register_item_definition(definition)
	tools[tool_id] = int(tools.get(tool_id, 0)) + amount


func has_tool(tool_id: StringName) -> bool:
	return int(tools.get(tool_id, 0)) > 0


func add_ammo(ammo_id: StringName, amount: int = 1) -> void:
	if amount <= 0 or ammo_id.is_empty():
		return
	ammo[ammo_id] = int(ammo.get(ammo_id, 0)) + amount


func get_ammo_count(ammo_id: StringName) -> int:
	return int(ammo.get(ammo_id, 0))


func spend_ammo(ammo_id: StringName, amount: int = 1) -> bool:
	if amount <= 0 or get_ammo_count(ammo_id) < amount:
		return false
	ammo[ammo_id] = get_ammo_count(ammo_id) - amount
	return true


func add_surgical_material(material_id: StringName, amount: int = 1) -> void:
	if amount <= 0 or material_id.is_empty():
		return
	surgical_materials[material_id] = int(surgical_materials.get(material_id, 0)) + amount


func get_surgical_material_count(material_id: StringName) -> int:
	return int(surgical_materials.get(material_id, 0))


func add_harvested_graft(graft_id: StringName) -> void:
	if not graft_id.is_empty():
		harvested_grafts.append(graft_id)


func get_display_name(item: ItemData) -> String:
	if item == null:
		return ""
	if MemoryChainManager != null:
		var visual: String = item.visual_appearance_key
		if item is ConsumableData and not (item as ConsumableData).glass_appearance_key.is_empty():
			visual = (item as ConsumableData).glass_appearance_key
		return MemoryChainManager.mask_entity_label(item.item_id, item.name_key, visual)
	return item.name_key


## Applies a ConsumableData item, updating HP/Lucidity/Corruption and tracking Stomach/Liver/Lungs toxicity.
func consume_registered_item(item_id: StringName) -> Dictionary:
	if get_consumable_count(item_id) <= 0:
		return { "ok": false, "reason": "OUT_OF_STOCK" }

	var data: ConsumableData = get_item_definition(item_id) as ConsumableData
	if data == null:
		return { "ok": false, "reason": "UNREGISTERED_CONSUMABLE" }

	consumables[item_id] = get_consumable_count(item_id) - 1

	var efficacy: float = 1.0
	if GameState != null and GameState.anatomy_system != null:
		efficacy += GameState.anatomy_system.get_total_consumable_efficacy_bonus()

	var hp_delta: int = int(round(float(data.hp_restore) * efficacy)) if data.hp_restore > 0 else data.hp_restore
	if hp_delta != 0 and GameState != null:
		GameState.player_hp = clampi(GameState.player_hp + hp_delta, 1, GameState.player_max_hp)

	if data.lucidity_restore > 0.0 and MindViceManager != null:
		MindViceManager.recover_synaptic_stress(data.lucidity_restore * efficacy)
	if data.stress_delta > 0.0 and MindViceManager != null:
		MindViceManager.add_synaptic_stress(data.stress_delta)
	elif data.stress_delta < 0.0 and MindViceManager != null:
		MindViceManager.recover_synaptic_stress(absf(data.stress_delta))

	if data.corruption_delta > 0.0 and MindViceManager != null:
		MindViceManager.add_corruption(data.corruption_delta)
	elif data.corruption_delta < 0.0 and MindViceManager != null:
		MindViceManager.purge_corruption(absf(data.corruption_delta))

	if data.dissociation_delta < 0.0 and MindViceManager != null:
		MindViceManager.purge_somatic_dissociation(absf(data.dissociation_delta))
	elif data.dissociation_delta > 0.0 and MindViceManager != null:
		MindViceManager.add_somatic_dissociation(data.dissociation_delta)

	if data.self_erosion_delta > 0.0 and GameState != null and GameState.anatomy_system != null:
		GameState.anatomy_system.erode_sense_of_self(data.self_erosion_delta)

	# Organ load & hepatic toxicity (CATALOG_ITEMS_WEAPONS.md Section 3.1-3.2)
	if data.clears_hepatic_toxicity:
		hepatic_toxicity = 0.0
	elif data.hepatic_toxicity_delta != 0.0:
		hepatic_toxicity = clampf(hepatic_toxicity + data.hepatic_toxicity_delta, 0.0, MAX_TOXICITY)

	match data.organ_load_target:
		GameEnums.OrganLoadTarget.STOMACH:
			stomach_load = clampf(stomach_load + data.organ_load_delta, 0.0, MAX_TOXICITY)
		GameEnums.OrganLoadTarget.LIVER:
			hepatic_toxicity = clampf(hepatic_toxicity + data.organ_load_delta, 0.0, MAX_TOXICITY)
		GameEnums.OrganLoadTarget.LUNGS:
			lung_contamination = clampf(lung_contamination + data.organ_load_delta, 0.0, MAX_TOXICITY)
		_:
			pass

	var overdose: bool = false
	if hepatic_toxicity >= MAX_TOXICITY and data.hepatic_toxicity_delta > 0.0:
		overdose = true
		if GameState != null:
			GameState.player_hp = maxi(1, GameState.player_hp - OVERDOSE_HP_PENALTY)
		if MindViceManager != null:
			MindViceManager.add_synaptic_stress(12.0)

	return {
		"ok": true,
		"item_id": item_id,
		"hp_delta": hp_delta,
		"hepatic_toxicity": hepatic_toxicity,
		"stomach_load": stomach_load,
		"lung_contamination": lung_contamination,
		"overdose_triggered": overdose,
		"ap_bonus_next_turn": data.ap_bonus_next_turn,
	}
