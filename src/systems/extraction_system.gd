class_name ExtractionSystem
extends RefCounted

## Pure domain rules for Exo-Memory 99% Rule (ADR-003), Intact Brain Rule (ADR-011),
## and Single-Band Surgical-Organic Tuning (ADR-032).

const MAX_EXO_RATIO: float = 0.99
const MIN_PERSONAL_RATIO: float = 0.01
const MIN_PERSONAL_FLOOR: float = 1.0


## Computes how much of a spell's cost may be paid with exo-memories vs mandatory personal memory.
## Guarantees exo_used <= total_cost * 0.99 and personal_required >= max(1.0, total_cost * 0.01) when total_cost > 0.
static func calculate_cast_cost(total_cost: float, available_exo: float) -> Dictionary:
	if total_cost <= 0.0:
		return {
			"exo_used": 0.0,
			"personal_required": 0.0,
			"max_exo_allowed": 0.0,
		}

	var min_personal: float = maxf(MIN_PERSONAL_FLOOR, total_cost * MIN_PERSONAL_RATIO)
	var max_exo_allowed: float = maxf(0.0, minf(total_cost * MAX_EXO_RATIO, total_cost - min_personal))
	var safe_exo: float = maxf(0.0, available_exo)
	var exo_used: float = clampf(safe_exo, 0.0, max_exo_allowed)
	var personal_required: float = maxf(min_personal, total_cost - exo_used)

	return {
		"exo_used": exo_used,
		"personal_required": personal_required,
		"max_exo_allowed": max_exo_allowed,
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
