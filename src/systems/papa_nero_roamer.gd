class_name PapaNeroRoamer
extends RefCounted

## Roaming Black Pope mentor system (Week 10 — NO static mentor_sanctuary.tscn!).
## Rotates across candidate locations accessible to the player each expedition cycle (zero softlock).
## Handles Kinesis Spell upgrades (Rank 1 -> 3, invariant AP cost) and Tier-1 / Tier-2 unlocks.

const SPELL_UPGRADE_OBOL_COST: int = 20
const SPEC_UNLOCK_OBOL_COST: int = 35


static func get_accessible_candidates() -> Array[HubLocationData]:
	var out: Array[HubLocationData] = []
	for loc: HubLocationData in HubEconomyManager.get_all_locations():
		if loc == null or not loc.is_papa_nero_candidate:
			continue
		if HubEconomyManager.is_location_accessible(loc.location_id):
			out.append(loc)
	# Absolute anti-softlock fallback: Midcity Plaza is always accessible
	if out.is_empty():
		var plaza: HubLocationData = HubEconomyManager.get_location(&"mid_galleria_plaza")
		if plaza != null:
			out.append(plaza)
	return out


## Rotates the Black Pope to a new accessible candidate location for the new cycle.
static func rotate_location(rng_override: RandomNumberGenerator = null) -> StringName:
	var candidates: Array[HubLocationData] = get_accessible_candidates()
	if candidates.is_empty():
		GameState.papa_nero_location_id = &"mid_galleria_plaza"
		return GameState.papa_nero_location_id

	var filtered: Array[HubLocationData] = []
	for c: HubLocationData in candidates:
		if c.location_id != GameState.papa_nero_location_id:
			filtered.append(c)
	var pool: Array[HubLocationData] = filtered if not filtered.is_empty() else candidates
	var idx: int = 0
	if rng_override != null:
		idx = rng_override.randi_range(0, pool.size() - 1)
	else:
		idx = HubEconomyManager.rng.randi_range(0, pool.size() - 1)
	GameState.papa_nero_location_id = pool[idx].location_id
	return GameState.papa_nero_location_id


static func is_present_at(location_id: StringName) -> bool:
	# Ensure current location is still accessible; if not, relocate immediately (anti-softlock)
	if not HubEconomyManager.is_location_accessible(GameState.papa_nero_location_id):
		rotate_location()
	return GameState.papa_nero_location_id == location_id


## Upgrades a Kinesis spell Rank 1 -> 3 via BodyAnatomySystem (ap_cost strictly invariant).
static func upgrade_spell_rank(spell_id: StringName, obol_cost: int = SPELL_UPGRADE_OBOL_COST) -> Dictionary:
	if GameState.anatomy_system == null or not GameState.is_kinesis_awakened:
		return { "ok": false, "reason": "KINESIS_NOT_AWAKENED" }
	var before_rank: int = GameState.anatomy_system.get_spell_rank(spell_id)
	var ok: bool = GameState.anatomy_system.upgrade_kinesis_spell(spell_id, obol_cost)
	return {
		"ok": ok,
		"spell_id": spell_id,
		"previous_rank": before_rank,
		"new_rank": GameState.anatomy_system.get_spell_rank(spell_id),
	}


## Unlocks the protagonist's Tier-2 Specialization inside their chosen Macro-School.
static func unlock_specialization_tier2(spec_id: StringName, obol_cost: int = SPEC_UNLOCK_OBOL_COST) -> Dictionary:
	if not GameState.is_kinesis_awakened or GameState.unlocked_kinesis.is_empty():
		return { "ok": false, "reason": "KINESIS_NOT_AWAKENED" }
	if GameState.obols < obol_cost:
		return { "ok": false, "reason": "INSUFFICIENT_OBOLS" }
	var kin: KinesisData = GameState.unlocked_kinesis[0]
	var chosen_spec: SpecializationData = null
	for spec: SpecializationData in kin.specializations:
		if spec != null and spec.spec_id == spec_id:
			if spec.required_band == GameState.extraction_band:
				chosen_spec = spec
				break
	if chosen_spec == null:
		return { "ok": false, "reason": "SPEC_NOT_COMPATIBLE_WITH_BAND" }
	GameState.spend_obols(obol_cost)
	GameState.set_narrative_flag(&"unlocked_specialization_id", String(chosen_spec.spec_id))
	if chosen_spec.signature_spell != null and not (chosen_spec.signature_spell in kin.spells):
		kin.spells.append(chosen_spec.signature_spell)
	return {
		"ok": true,
		"spec_id": chosen_spec.spec_id,
		"spec_name": chosen_spec.name_key,
	}
