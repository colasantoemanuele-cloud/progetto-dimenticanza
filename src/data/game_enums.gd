class_name GameEnums
extends RefCounted

## Shared domain enums for Progetto Dimenticanza (Phase 2.5 Content Lock SSOT).

## 6 Resonance Tags (SPACE=0, AFFECTION=1, PASSION=2, TIME=3, KNOWLEDGE=4, VOID=5).
## Preserves integer indices for existing .tres assets while replacing STILLNESS->TIME and IDENTITY->VOID.
enum ResonanceTag {
	SPACE = 0,
	AFFECTION = 1,
	PASSION = 2,
	TIME = 3,
	KNOWLEDGE = 4,
	VOID = 5,
}

enum ExtractionBand {
	NONE = 0,
	BETA_GAMMA = 1,
	THETA_DELTA = 2,
	POST_MORTEM = 3,
	LIMBIC_PREVERBAL = 4,
}

## 6 Playable Macro-Kinesis Schools (CATALOG_KINESIS.md).
enum MacroKinesisSchool {
	BIOKINESIS = 0,
	ATMOKINESIS = 1,
	SPACEKINESIS = 2,
	CHRONOKINESIS = 3,
	MATERIOKINESIS = 4,
	VOIDKINESIS = 5,
}

enum SpellTier {
	BASE = 0,
	EXTRACTION_PATH = 1,
	SPECIALIZATION = 2,
}

## 6 Graft Typologies driving the U-Curve Saturation/Compensation/Apotheosis solver (CATALOG_ANATOMY_GRAFTS.md).
enum GraftType {
	BIO = 0,
	NECRO = 1,
	CYBER = 2,
	SYNAPTIC = 3,
	ONEIRIC = 4,
	COSMIC = 5,
}

## Categories for Operational Memories (CATALOG_MEMORIES_ORIGINS.md — zero telomeres).
enum OperationalMemoryCategory {
	WEAPONS_EQUIP = 0,
	MEDICINE_ALCHEMY = 1,
	BESTIARY = 2,
	WORLD_UI_CLINICAL = 3,
	DISCOVERY_EXPERIENCE = 4,
}

## 4 Clinical Corruption Thresholds (CATALOG_CORRUPTION_LOBES.md).
enum CorruptionStage {
	STABLE = 0,
	INFILTRATED = 1,
	MUTATED = 2,
	OVERWRITTEN = 3,
}

## 4 Sense of Self Stages for Exo-Memory Assimilation (ADR-034, CATALOG_CORRUPTION_LOBES.md).
enum SenseOfSelfStage {
	INTACT = 0,
	INFILTRATION = 1,
	FALSE_SELF = 2,
	EGO_DISSOLVED = 3,
}

## Organ load target for consumables & chemical roulette (CATALOG_ITEMS_WEAPONS.md).
enum OrganLoadTarget {
	NONE = 0,
	STOMACH = 1,
	LIVER = 2,
	LUNGS = 3,
}

enum ConsumableCategory {
	TRAUMA = 0,
	DRUG_SERUM = 1,
	THROWABLE = 2,
}

enum CombatDistance {
	MELEE = 0,
	MID = 1,
	FAR = 2,
}

## 6 independent anatomical segments for both enemy combat targeting and modular protagonist grafts.
enum AnatomicalSlot {
	HEAD = 0,
	LEFT_ARM = 1,
	RIGHT_ARM = 2,
	TORSO = 3,
	LEFT_LEG = 4,
	RIGHT_LEG = 5,
}

enum TargetBiologyState {
	AWAKE_HUMAN = 0,
	SLEEPING_OR_COMA_HUMAN = 1,
	FRESH_CORPSE = 2,
	ANIMAL = 3,
	AUTOMATON_NON_SENTIENT = 4,
}

## 3-tier environmental horror interaction taxonomy.
enum InteractionOutcomeType {
	GOOD_MINOR = 0,
	GOOD_MAJOR = 1,
	NEUTRAL = 2,
	BAD_IMMEDIATE = 3,
	BAD_DELAYED = 4,
}

## Week 10 — Hub "La Galleria" (3 Zones, 4 Phases, Civil War & 60 Locations).
enum CityZone {
	MIDCITY = 0,
	UPPER_QUARTER = 1,
	SLUMS = 2,
}

enum CityPhase {
	PHASE_1_ROTTEN_PEACE = 0,
	PHASE_2_ATROCITY = 1,
	PHASE_3_CIVIL_WAR = 2,
	PHASE_4_SEAMS_COLLAPSE = 3,
}

enum CivilWarStance {
	NONE = 0,
	REVOLUTIONARIES = 1,
	NEUTRAL = 2,
	ARISTOCRATS = 3,
}

enum CivilWarOutcome {
	UNDECIDED = 0,
	REV_WIN = 1,
	REV_LOSE = 2,
	NEUTRAL = 3,
	ARIST_LOSE = 4,
	ARIST_WIN = 5,
}

enum HubLocationRole {
	TRANSIT_GATE = 0,
	REFUGE = 1,
	NEUTRAL_WORLD = 2,
	MARKET_LEGAL = 3,
	MARKET_BLACK = 4,
	CLINIC_LEGAL = 5,
	CLINIC_ILLEGAL = 6,
	LEGAL_EXPERIENCE = 7,
	SIN_WRATH = 8,
	SIN_GREED = 9,
	SIN_LUST = 10,
	SIN_ENVY = 11,
	SIN_GLUTTONY = 12,
	SIN_SLOTH = 13,
	SIN_PRIDE = 14,
	PATRON_SALON = 15,
	SECRET_ABATTOIR = 16,
	ABATTOIR_DRAIN = 17,
	ELEVATOR_TERMINAL = 18,
}


static func get_tag_for_school(school: MacroKinesisSchool) -> ResonanceTag:
	match school:
		MacroKinesisSchool.BIOKINESIS:
			return ResonanceTag.AFFECTION
		MacroKinesisSchool.ATMOKINESIS:
			return ResonanceTag.PASSION
		MacroKinesisSchool.SPACEKINESIS:
			return ResonanceTag.SPACE
		MacroKinesisSchool.CHRONOKINESIS:
			return ResonanceTag.TIME
		MacroKinesisSchool.MATERIOKINESIS:
			return ResonanceTag.KNOWLEDGE
		MacroKinesisSchool.VOIDKINESIS:
			return ResonanceTag.VOID
	return ResonanceTag.SPACE


static func get_school_display_name(school: MacroKinesisSchool) -> String:
	match school:
		MacroKinesisSchool.BIOKINESIS:
			return "Biokinesis"
		MacroKinesisSchool.ATMOKINESIS:
			return "Atmokinesis"
		MacroKinesisSchool.SPACEKINESIS:
			return "Spacekinesis"
		MacroKinesisSchool.CHRONOKINESIS:
			return "Chronokinesis"
		MacroKinesisSchool.MATERIOKINESIS:
			return "Materiokinesis"
		MacroKinesisSchool.VOIDKINESIS:
			return "Voidkinesis"
	return "Biokinesis"


static func get_synergy_band_for_graft(graft_type: GraftType) -> int:
	## Returns the ExtractionBand integer synergizing with a GraftType, or -1 for COSMIC (no class synergy).
	match graft_type:
		GraftType.BIO:
			return int(ExtractionBand.LIMBIC_PREVERBAL)
		GraftType.NECRO:
			return int(ExtractionBand.POST_MORTEM)
		GraftType.CYBER:
			return int(ExtractionBand.NONE)
		GraftType.SYNAPTIC:
			return int(ExtractionBand.BETA_GAMMA)
		GraftType.ONEIRIC:
			return int(ExtractionBand.THETA_DELTA)
		GraftType.COSMIC:
			return -1
	return -1


static func get_slot_key(slot: AnatomicalSlot) -> StringName:
	match slot:
		AnatomicalSlot.HEAD:
			return &"head"
		AnatomicalSlot.LEFT_ARM:
			return &"left_arm"
		AnatomicalSlot.RIGHT_ARM:
			return &"right_arm"
		AnatomicalSlot.TORSO:
			return &"torso"
		AnatomicalSlot.LEFT_LEG:
			return &"left_leg"
		AnatomicalSlot.RIGHT_LEG:
			return &"right_leg"
	return &"torso"
