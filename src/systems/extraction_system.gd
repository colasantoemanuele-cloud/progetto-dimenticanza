class_name ExtractionSystem
extends RefCounted

## Pure domain rules for Exo-Memory 99% Rule (ADR-003), Intact Brain Rule (ADR-011),
## and Single-Band Surgical-Organic Tuning (ADR-032, W08-C Extractor Banner metadata).

const MAX_EXO_RATIO: float = 0.99
const MIN_PERSONAL_RATIO: float = 0.01
const MIN_PERSONAL_FLOOR: float = 1.0


## Computes how much of a spell's cost may be paid with exo-memories vs mandatory personal memory.
## Guarantees exo_used <= total_cost * 0.99 and personal_required >= max(1.0, total_cost * 0.01) when total_cost > 0.
## ADR-034: Optional available_assimilated Exo-Memories can cover personal_required at the cost of Sense of Self.
static func calculate_cast_cost(
	total_cost: float,
	available_exo: float,
	available_assimilated: float = 0.0
) -> Dictionary:
	if total_cost <= 0.0:
		return {
			"exo_used": 0.0,
			"personal_required": 0.0,
			"max_exo_allowed": 0.0,
			"assimilated_used": 0.0,
			"true_personal_required": 0.0,
		}

	var min_personal: float = maxf(MIN_PERSONAL_FLOOR, total_cost * MIN_PERSONAL_RATIO)
	var max_exo_allowed: float = maxf(0.0, minf(total_cost * MAX_EXO_RATIO, total_cost - min_personal))
	var safe_exo: float = maxf(0.0, available_exo)
	var exo_used: float = clampf(safe_exo, 0.0, max_exo_allowed)
	var personal_required: float = maxf(min_personal, total_cost - exo_used)
	var safe_assim: float = maxf(0.0, available_assimilated)
	var assimilated_used: float = clampf(safe_assim, 0.0, personal_required)
	var true_personal_required: float = maxf(0.0, personal_required - assimilated_used)

	return {
		"exo_used": exo_used,
		"personal_required": personal_required,
		"max_exo_allowed": max_exo_allowed,
		"assimilated_used": assimilated_used,
		"true_personal_required": true_personal_required,
	}


## Validates whether a tuned extraction band can extract from a target in a given biological state.
static func can_extract_from(
	band: GameEnums.ExtractionBand,
	target_state: GameEnums.TargetBiologyState,
	brain_intact: bool
) -> Dictionary:
	if not brain_intact:
		return {
			"allowed": false,
			"reason": "BRAIN_DESTROYED_OR_INCINERATED",
		}

	if band == GameEnums.ExtractionBand.NONE:
		return {
			"allowed": false,
			"reason": "NO_SNC_TUNING_BAND",
		}

	if target_state == GameEnums.TargetBiologyState.AUTOMATON_NON_SENTIENT:
		return {
			"allowed": false,
			"reason": "NON_SENTIENT_TARGET",
		}

	match band:
		GameEnums.ExtractionBand.BETA_GAMMA:
			if target_state == GameEnums.TargetBiologyState.AWAKE_HUMAN:
				return { "allowed": true, "reason": "OK" }
			return { "allowed": false, "reason": "BAND_MISMATCH_REQUIRES_AWAKE_HUMAN" }

		GameEnums.ExtractionBand.THETA_DELTA:
			if target_state == GameEnums.TargetBiologyState.SLEEPING_OR_COMA_HUMAN:
				return { "allowed": true, "reason": "OK" }
			return { "allowed": false, "reason": "BAND_MISMATCH_REQUIRES_SLEEPING_HUMAN" }

		GameEnums.ExtractionBand.POST_MORTEM:
			if target_state == GameEnums.TargetBiologyState.FRESH_CORPSE:
				return { "allowed": true, "reason": "OK" }
			return { "allowed": false, "reason": "BAND_MISMATCH_REQUIRES_FRESH_CORPSE" }

		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			if target_state == GameEnums.TargetBiologyState.ANIMAL:
				return { "allowed": true, "reason": "OK" }
			return { "allowed": false, "reason": "BAND_MISMATCH_REQUIRES_ANIMAL" }

	return {
		"allowed": false,
		"reason": "UNKNOWN_BAND",
	}


## W08-C: Returns structured extractor metadata and real-time checklist tags for the Combat Extract Banner.
static func get_band_banner_info(
	band: GameEnums.ExtractionBand,
	target_state: GameEnums.TargetBiologyState,
	brain_intact: bool
) -> Dictionary:
	var header: String = ""
	var req_desc: String = ""
	var bio_ok: bool = false
	var bio_tag: String = ""

	match band:
		GameEnums.ExtractionBand.LIMBIC_PREVERBAL:
			header = "EXTRACTOR: DRUID [LIMBIC PREVERBAL]"
			req_desc = "Requires: Living Animal + Intact Brain"
			bio_ok = (target_state == GameEnums.TargetBiologyState.ANIMAL)
			bio_tag = "[OK] Animal" if bio_ok else "[BLOCKED] Requires Living Animal"
		GameEnums.ExtractionBand.POST_MORTEM:
			header = "EXTRACTOR: NECROMANCER [POST-MORTEM]"
			req_desc = "Requires: Fresh Corpse + Intact Brain"
			bio_ok = (target_state == GameEnums.TargetBiologyState.FRESH_CORPSE)
			bio_tag = "[OK] Fresh Corpse" if bio_ok else "[BLOCKED] Target Must Be Dead"
		GameEnums.ExtractionBand.BETA_GAMMA:
			header = "EXTRACTOR: TELEPATH [BETA-GAMMA]"
			req_desc = "Requires: Awake Human + Intact Brain"
			bio_ok = (target_state == GameEnums.TargetBiologyState.AWAKE_HUMAN)
			bio_tag = "[OK] Awake Human" if bio_ok else "[BLOCKED] Requires Awake Human"
		GameEnums.ExtractionBand.THETA_DELTA:
			header = "EXTRACTOR: ONEIROPHAGE [THETA-DELTA]"
			req_desc = "Requires: Sleeping/Coma Human + Intact Brain"
			bio_ok = (target_state == GameEnums.TargetBiologyState.SLEEPING_OR_COMA_HUMAN)
			bio_tag = "[OK] Sedated Human" if bio_ok else "[BLOCKED] Requires Sleeping Human"
		_:
			header = "EXTRACTOR: THE SHELL [NONE]"
			req_desc = "SNC Extraction Tuning Physically Blocked"
			bio_ok = false
			bio_tag = "[BLOCKED] No Extraction Band"

	var brain_tag: String = "[OK] Brain Intact" if brain_intact else "[BLOCKED] Brain Shattered"
	var check: Dictionary = can_extract_from(band, target_state, brain_intact)
	return {
		"header": header,
		"requirements": req_desc,
		"bio_tag": bio_tag,
		"brain_tag": brain_tag,
		"bio_ok": bio_ok,
		"brain_ok": brain_intact,
		"allowed": bool(check["allowed"]),
		"reason": String(check["reason"]),
	}


## W08-D Fix 3: Dynamic Extraction probability (1.0 ONLY when incapacitated / mortally wounded / fresh corpse;
## active combat starts at 0.25 and scales with damaged/severed limbs + STAGGERED/PRONE up to 0.85 max).
static func calculate_extraction_chance(
	parts: Array[AnatomicalPartData],
	part_hp_map: Dictionary,
	is_incapacitated_or_dying: bool,
	biology_state: GameEnums.TargetBiologyState,
	is_staggered: bool,
	is_prone: bool,
	anatomy_bonus: float = 0.0
) -> float:
	if is_incapacitated_or_dying or biology_state == GameEnums.TargetBiologyState.FRESH_CORPSE:
		return 1.0

	var chance: float = 0.25 + maxf(0.0, anatomy_bonus)
	var limb_slots: Array[GameEnums.AnatomicalSlot] = [
		GameEnums.AnatomicalSlot.LEFT_ARM,
		GameEnums.AnatomicalSlot.RIGHT_ARM,
		GameEnums.AnatomicalSlot.LEFT_LEG,
		GameEnums.AnatomicalSlot.RIGHT_LEG,
	]
	for part: AnatomicalPartData in parts:
		if part == null or not (part.slot in limb_slots):
			continue
		var hp: int = int(part_hp_map.get(part.slot, 0))
		if part.is_destroyed or hp <= 0:
			chance += 0.15
		elif float(hp) < float(maxi(1, part.max_hp)) * 0.5:
			chance += 0.08

	if is_prone:
		chance += 0.25
	elif is_staggered:
		chance += 0.10

	return clampf(chance, 0.25, 0.85)


## W08-D Fix 3: Qualitative Extraction likelihood key for UI Banner (zero spreadsheet percentages).
static func get_extraction_odds_label_key(chance: float) -> String:
	if chance >= 0.999:
		return "COMBAT_EXT_CHANCE_GUARANTEED"
	if chance >= 0.70:
		return "COMBAT_EXT_CHANCE_HIGH"
	if chance >= 0.45:
		return "COMBAT_EXT_CHANCE_EXPOSED"
	return "COMBAT_EXT_CHANCE_LOW"
