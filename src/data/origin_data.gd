class_name OriginData
extends Resource

## One of the 5 Direct Clinical Intake Origins (CATALOG_MEMORIES_ORIGINS.md — zero questionnaire).
## Each Origin offers explicit Option A (Surgical Graft) vs Option B (Equivalent Tool — 0 Grafts Pure Human Run).

@export var origin_id: StringName = &""
@export var name_key: String = ""
@export var subtitle_key: String = ""
@export var description_key: String = ""
@export var beloved_name_key: String = "Elena"
@export var extraction_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE
@export var can_snc_tune: bool = true
@export_range(0, 9999, 1) var starting_obols: int = 20

## Starting weapon & explicit Option A (Graft) vs Option B (0-Graft Tool) kit.
@export var starter_weapon_id: StringName = &""
@export var starter_weapon_name: String = ""
@export var option_a_graft_ids: Array[StringName] = []
@export var option_a_label: String = ""
@export var option_a_description: String = ""
@export var option_b_tool_id: StringName = &""
@export var option_b_label: String = ""
@export var option_b_description: String = ""

## Legacy transitional field (retained empty for 0-graft pure human support).
@export var starting_implants: Array[ImplantData] = []
@export_range(0.0, 100.0, 0.5) var starting_dissociation: float = 0.0
