class_name KinesisData
extends Resource

## Playable Macro-Kinesis School definition (CATALOG_KINESIS.md, Phase 2.5 Content Lock).
## Player build holds 5 final spells: 3 Base + 1 Extraction Path (Tier 1) + 1 Specialization Signature (Tier 2).

@export var kinesis_id: StringName = &""
@export var name_key: String = ""
@export var description_key: String = ""
@export var macro_school: GameEnums.MacroKinesisSchool = GameEnums.MacroKinesisSchool.BIOKINESIS
@export var resonance_tag: GameEnums.ResonanceTag = GameEnums.ResonanceTag.AFFECTION
@export_range(1, 2, 1) var ap_cost_minor: int = 1
@export_range(1, 2, 1) var ap_cost_heavy: int = 2
@export_range(0, 100, 1) var buffer_cost: int = 10
@export_range(0, 500, 1) var base_damage: int = 15
@export var can_incinerate_corpse: bool = false
@export var valid_distances: Array[GameEnums.CombatDistance] = [
	GameEnums.CombatDistance.MELEE,
	GameEnums.CombatDistance.MID,
]
@export var spells: Array[KinesisSpellData] = []
@export var extraction_path_spells: Array[KinesisSpellData] = []
@export var specializations: Array[SpecializationData] = []
@export var active_specialization: SpecializationData = null


func get_spells_by_tier(tier: GameEnums.SpellTier) -> Array[KinesisSpellData]:
	var out: Array[KinesisSpellData] = []
	for sp: KinesisSpellData in spells:
		if sp != null and sp.spell_tier == tier:
			out.append(sp)
	return out
