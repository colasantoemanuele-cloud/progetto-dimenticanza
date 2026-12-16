class_name SpecializationData
extends Resource

## One of the 90 Tier-2 Kinesis Specializations (15 per Macro-School, CATALOG_KINESIS.md).
## Grants 1 Transformative Passive + 1 Signature Spell.

@export var spec_id: StringName = &""
@export var name_key: String = ""
@export var macro_school: GameEnums.MacroKinesisSchool = GameEnums.MacroKinesisSchool.BIOKINESIS
@export var extraction_band: GameEnums.ExtractionBand = GameEnums.ExtractionBand.NONE
@export var is_pure_path: bool = false
@export var passive_id: StringName = &""
@export var passive_description_key: String = ""
@export var signature_spell: KinesisSpellData = null
