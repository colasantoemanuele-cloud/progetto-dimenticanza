class_name SurgicalLootSystem
extends RefCounted

## Post-combat Surgical Excision evaluator (CATALOG_BESTIARY_INTERACTABLES.md Section 1).
## Residual limb integrity at death determines anatomical harvest:
## - >= 50% (or relic override, e.g. 25%) -> CLEAN_EXCISION (ready-to-install Graft)
## - 1%..49% -> DAMAGED_MATERIAL (Raw Surgical Material)
## - 0% / severed / incinerated -> DESTROYED (zero anatomical drop)

const DEFAULT_CLEAN_THRESHOLD: float = 0.50

enum ExcisionOutcome {
	CLEAN_EXCISION = 0,
	DAMAGED_MATERIAL = 1,
	DESTROYED = 2,
}


static func evaluate_part_excision(
	part: AnatomicalPartData,
	remaining_hp: int,
	enemy_incinerated: bool = false,
	clean_threshold: float = DEFAULT_CLEAN_THRESHOLD
) -> Dictionary:
	if part == null:
		return {
			"slot": GameEnums.AnatomicalSlot.TORSO,
			"outcome": ExcisionOutcome.DESTROYED,
			"integrity_ratio": 0.0,
			"drop_id": &"",
		}

	var threshold: float = clampf(clean_threshold, 0.05, 0.95)
	if enemy_incinerated or part.is_destroyed or remaining_hp <= 0:
		return {
			"slot": part.slot,
			"outcome": ExcisionOutcome.DESTROYED,
			"integrity_ratio": 0.0,
			"drop_id": &"",
		}

	var ratio: float = clampf(float(remaining_hp) / float(maxi(1, part.max_hp)), 0.0, 1.0)
	if ratio >= threshold and not part.clean_excision_graft_id.is_empty():
		return {
			"slot": part.slot,
			"outcome": ExcisionOutcome.CLEAN_EXCISION,
			"integrity_ratio": ratio,
			"drop_id": part.clean_excision_graft_id,
		}

	if ratio >= threshold and part.clean_excision_graft_id.is_empty():
		# Part is intact but carries no installable graft; falls back to raw surgical material if defined.
		return {
			"slot": part.slot,
			"outcome": ExcisionOutcome.DAMAGED_MATERIAL if not part.damaged_material_id.is_empty() else ExcisionOutcome.DESTROYED,
			"integrity_ratio": ratio,
			"drop_id": part.damaged_material_id,
		}

	if not part.damaged_material_id.is_empty():
		return {
			"slot": part.slot,
			"outcome": ExcisionOutcome.DAMAGED_MATERIAL,
			"integrity_ratio": ratio,
			"drop_id": part.damaged_material_id,
		}

	return {
		"slot": part.slot,
		"outcome": ExcisionOutcome.DESTROYED,
		"integrity_ratio": ratio,
		"drop_id": &"",
	}


static func evaluate_enemy_excision(
	enemy: EnemyData,
	part_hp_map: Dictionary,
	enemy_incinerated: bool = false,
	clean_threshold: float = DEFAULT_CLEAN_THRESHOLD
) -> Dictionary:
	var clean_grafts: Array[StringName] = []
	var damaged_materials: Array[StringName] = []
	var destroyed_slots: Array[GameEnums.AnatomicalSlot] = []
	var per_part: Array[Dictionary] = []

	if enemy != null:
		for part: AnatomicalPartData in enemy.parts:
			if part == null:
				continue
			var hp: int = int(part_hp_map.get(part.slot, 0))
			var res: Dictionary = evaluate_part_excision(part, hp, enemy_incinerated, clean_threshold)
			per_part.append(res)
			match int(res["outcome"]):
				ExcisionOutcome.CLEAN_EXCISION:
					clean_grafts.append(res["drop_id"] as StringName)
				ExcisionOutcome.DAMAGED_MATERIAL:
					damaged_materials.append(res["drop_id"] as StringName)
				_:
					destroyed_slots.append(part.slot)

	return {
		"clean_grafts": clean_grafts,
		"damaged_materials": damaged_materials,
		"destroyed_slots": destroyed_slots,
		"per_part": per_part,
	}


static func grant_excision_loot_to_inventory(excision_result: Dictionary, inventory: InventorySystem) -> void:
	if inventory == null:
		return
	for graft_id: Variant in (excision_result.get("clean_grafts", []) as Array):
		inventory.add_harvested_graft(graft_id as StringName)
	for mat_id: Variant in (excision_result.get("damaged_materials", []) as Array):
		inventory.add_surgical_material(mat_id as StringName, 1)
