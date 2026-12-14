class_name OriginData
extends Resource

## One of the 5 funnel Origins (4 Surgical Extraction Paths + The Shell SNP, ADR-018, ADR-032).

@export var origin_id: StringName = &""
@export var name_key: String = ""
@export var beloved_name_key: String = ""
@export var extraction_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE
@export var can_snc_tune: bool = true
@export_range(0, 9999, 1) var starting_obols: int = 20
@export var starting_implants: Array[ImplantData] = []
@export_range(0.0, 100.0, 0.5) var starting_dissociation: float = 0.0
