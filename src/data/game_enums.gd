class_name GameEnums
extends RefCounted

## Shared domain enums for Progetto Dimenticanza (ADR-007, ADR-008, ADR-009, ADR-010, ADR-027, ADR-032).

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

## 6 independent targetable anatomical slots (W08-C single-limb dismemberment).
enum AnatomicalSlot {
	HEAD,
	LEFT_ARM,
	RIGHT_ARM,
	TORSO,
	LEFT_LEG,
	RIGHT_LEG,
}

enum TargetBiologyState {
	AWAKE_HUMAN,
	SLEEPING_OR_COMA_HUMAN,
	FRESH_CORPSE,
	ANIMAL,
	AUTOMATON_NON_SENTIENT,
}

## 3-tier environmental horror interaction taxonomy (W08-C).
enum InteractionOutcomeType {
	GOOD_MINOR,
	GOOD_MAJOR,
	NEUTRAL,
	BAD_IMMEDIATE,
	BAD_DELAYED,
}
