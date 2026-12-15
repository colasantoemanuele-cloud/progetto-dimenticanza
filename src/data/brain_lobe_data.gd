class_name BrainLobeData
extends Resource

## Functional cerebral lobe region with upgrade rank and asymmetric corruption trade-offs (ADR-033).

enum BrainLobeType {
	FRONTAL_IDENTITY,
	LANGUAGE_BROCA_WERNICKE,
	TEMPORAL_HIPPOCAMPUS,
	PARIETAL_OCCIPITAL_SENSES,
	LIMBIC_INSTINCT,
}

@export var lobe_type: BrainLobeType = BrainLobeType.FRONTAL_IDENTITY
@export var name_key: String = ""
@export var description_key: String = ""
@export_range(0, 3, 1) var upgrade_level: int = 0
@export_range(0.0, 100.0, 0.5) var integrity: float = 100.0
@export_range(0.0, 100.0, 0.5) var corruption_affinity: float = 0.0
@export_range(-0.50, 0.60, 0.01) var sense_bonus: float = 0.0
@export_range(-0.50, 0.60, 0.01) var extraction_bonus: float = 0.0
@export_range(0.0, 1.0, 0.01) var language_penalty: float = 0.0
