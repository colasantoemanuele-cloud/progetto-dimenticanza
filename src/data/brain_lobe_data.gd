class_name BrainLobeData
extends Resource

## Functional cerebral lobe region with upgrade rank and asymmetric corruption trade-offs (ADR-033, W08-F).

enum BrainLobeType {
	FRONTAL,
	TEMPORAL,
	PARIETAL,
	OCCIPITAL,
	LIMBIC,
	CEREBELLUM_BRAINSTEM,
}

@export var lobe_type: BrainLobeType = BrainLobeType.FRONTAL
@export var lobe_id: StringName = &"frontal"
@export var name_key: String = ""
@export var description_key: String = ""
@export var plate_path: String = ""
@export_range(0, 3, 1) var upgrade_level: int = 0
@export_range(0.0, 100.0, 0.5) var integrity: float = 100.0
@export_range(0.0, 100.0, 0.5) var corruption_affinity: float = 0.0
@export_range(0.0, 100.0, 0.5) var broca_integrity: float = 100.0
@export_range(0.0, 100.0, 0.5) var wernicke_integrity: float = 100.0
@export_range(-0.50, 0.60, 0.01) var sense_bonus: float = 0.0
@export_range(0.0, 0.60, 0.01) var sever_bonus: float = 0.0
@export_range(0.0, 1.0, 0.01) var dissociation_tolerance: float = 0.0
@export_range(0.0, 1.0, 0.01) var hallucination_index: float = 0.0
@export_range(-0.50, 0.60, 0.01) var extraction_bonus: float = 0.0
@export_range(0.0, 1.0, 0.01) var language_penalty: float = 0.0
@export_range(0.0, 0.60, 0.01) var evasion_bonus: float = 0.0
@export_range(0.0, 1.0, 0.01) var collapse_resistance: float = 0.0
