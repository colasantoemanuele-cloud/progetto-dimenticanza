class_name GameEnums
extends RefCounted

## Shared domain enums for Progetto Dimenticanza (ADR-007, ADR-008, ADR-009, ADR-010, ADR-032).

enum ResonanceTag {
	SPACE,
	AFFECTION,
	PASSION,
	STILLNESS,
	KNOWLEDGE,
	IDENTITY,
}

enum ExtractionBand {
	NONE,
	BETA_GAMMA,
	THETA_DELTA,
	POST_MORTEM,
	LIMBIC_PREVERBAL,
}

## Chronokinesis is intentionally excluded (unplayable — reserved for The Eye, ADR-008).
enum KinesisType {
	TELEKINESIS,
	HEMATOKINESIS,
	PYROKINESIS,
	CRYOKINESIS,
	ELECTROKINESIS,
	GENOKINESIS,
}

enum CombatDistance {
	MELEE,
	MID,
	FAR,
}

enum AnatomicalSlot {
	HEAD,
	UPPER_LIMBS,
	TORSO,
	LOWER_LIMBS,
}

enum TargetBiologyState {
	AWAKE_HUMAN,
	SLEEPING_OR_COMA_HUMAN,
	FRESH_CORPSE,
	ANIMAL,
	AUTOMATON_NON_SENTIENT,
}
