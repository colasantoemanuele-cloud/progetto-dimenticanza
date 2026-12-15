class_name VerticalSliceBootstrap
extends RefCounted

## Initializes a complete, consistent Vertical Slice run state when GameState is empty.
## Loads data/memories/vs_beloved_memory.tres + 5 complementary Core Memories,
## Hematokinesis [AFFECTION] (4-spell Grimoire), Telekinesis [SPACE] (3-spell Grimoire),
## LIMBIC_PREVERBAL band, and 3 clinical consumables.

const BELOVED_MEMORY_PATH: String = "res://data/memories/vs_beloved_memory.tres"


static func ensure_initialized() -> void:
	if not GameState.core_memories.is_empty():
		return

	GameState.add_obols(25)
	GameState.player_max_hp = 100
	GameState.player_hp = 100
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)

	var beloved_res: CoreMemoryData = ResourceLoader.load(BELOVED_MEMORY_PATH) as CoreMemoryData
	var beloved_mem: CoreMemoryData = null
	if beloved_res != null:
		beloved_mem = beloved_res.duplicate(true) as CoreMemoryData
	else:
		beloved_mem = CoreMemoryData.new()
		beloved_mem.memory_id = &"mem_beloved_anchor"
		beloved_mem.title_key = "Elena's Tarnished Brass Locket"
		beloved_mem.resonance_tag = GameEnums.ResonanceTag.AFFECTION
		beloved_mem.is_beloved_anchor = true
		beloved_mem.forgetfulness_weight = 25.0

	var extras: Array[Dictionary] = [
		{ "id": &"mem_space", "title": "Steps Down to the Old Clinic", "tag": GameEnums.ResonanceTag.SPACE, "weight": 12.0 },
		{ "id": &"mem_passion", "title": "The Night the Furnace Roared", "tag": GameEnums.ResonanceTag.PASSION, "weight": 12.0 },
		{ "id": &"mem_stillness", "title": "Rain on Cathedral Brass", "tag": GameEnums.ResonanceTag.STILLNESS, "weight": 12.0 },
		{ "id": &"mem_knowledge", "title": "First Anatomical Atlas", "tag": GameEnums.ResonanceTag.KNOWLEDGE, "weight": 14.0 },
		{ "id": &"mem_identity", "title": "My Reflection in Surgical Steel", "tag": GameEnums.ResonanceTag.IDENTITY, "weight": 15.0 },
	]

	GameState.core_memories.append(beloved_mem)
	for entry: Dictionary in extras:
		var mem: CoreMemoryData = CoreMemoryData.new()
		mem.memory_id = entry["id"] as StringName
		mem.title_key = String(entry["title"])
		mem.description_key = String(entry["title"])
		mem.resonance_tag = int(entry["tag"]) as GameEnums.ResonanceTag
		mem.is_beloved_anchor = false
		mem.is_burned = false
		mem.forgetfulness_weight = float(entry["weight"])
		GameState.core_memories.append(mem)

	GameState.unlock_kinesis(build_hematokinesis())
	GameState.unlock_kinesis(build_telekinesis())

	for tag_val: int in GameEnums.ResonanceTag.values():
		GameState.add_experience(tag_val as GameEnums.ResonanceTag, 30)

	GameState.add_consumable(&"bandage", 2)
	GameState.add_consumable(&"sedative", 2)
	GameState.add_consumable(&"neuro_suppressor", 1)


static func build_hematokinesis() -> KinesisData:
	var hemato: KinesisData = KinesisData.new()
	hemato.kinesis_id = &"vs_hematokinesis"
	hemato.name_key = "Hematokinesis"
	hemato.kinesis_type = GameEnums.KinesisType.HEMATOKINESIS
	hemato.resonance_tag = GameEnums.ResonanceTag.AFFECTION
	hemato.ap_cost_minor = 1
	hemato.ap_cost_heavy = 2
	hemato.buffer_cost = 8
	hemato.base_damage = 16
	hemato.can_incinerate_corpse = false

	var blood_lance: KinesisSpellData = KinesisSpellData.new()
	blood_lance.spell_id = &"blood_lance"
	blood_lance.name_key = "SPELL_BLOOD_LANCE"
	blood_lance.description_key = "SPELL_BLOOD_LANCE_DESC"
	blood_lance.ap_cost = 1
	blood_lance.buffer_cost = 6
	blood_lance.corruption_cost = 0.0
	blood_lance.base_damage = 13
	blood_lance.sever_multiplier = 1.0
	blood_lance.base_accuracy = 0.90
	blood_lance.is_sure_hit = false
	blood_lance.applies_bleed = true
	blood_lance.requires_target = true

	var coagulate: KinesisSpellData = KinesisSpellData.new()
	coagulate.spell_id = &"coagulate"
	coagulate.name_key = "SPELL_COAGULATE"
	coagulate.description_key = "SPELL_COAGULATE_DESC"
	coagulate.ap_cost = 1
	coagulate.buffer_cost = 6
	coagulate.corruption_cost = 0.0
	coagulate.base_damage = 0
	coagulate.base_accuracy = 1.0
	coagulate.is_sure_hit = true
	coagulate.heals_self = 22
	coagulate.self_armor_bonus = 4
	coagulate.requires_target = false

	var arterial_rupture: KinesisSpellData = KinesisSpellData.new()
	arterial_rupture.spell_id = &"arterial_rupture"
	arterial_rupture.name_key = "SPELL_ARTERIAL_RUPTURE"
	arterial_rupture.description_key = "SPELL_ARTERIAL_RUPTURE_DESC"
	arterial_rupture.ap_cost = 2
	arterial_rupture.buffer_cost = 10
	arterial_rupture.corruption_cost = 0.0
	arterial_rupture.base_damage = 18
	arterial_rupture.sever_multiplier = 1.65
	arterial_rupture.base_accuracy = 0.85
	arterial_rupture.is_sure_hit = false
	arterial_rupture.applies_bleed = true
	arterial_rupture.requires_target = true

	var crimson_siphon: KinesisSpellData = KinesisSpellData.new()
	crimson_siphon.spell_id = &"crimson_siphon"
	crimson_siphon.name_key = "SPELL_CRIMSON_SIPHON"
	crimson_siphon.description_key = "SPELL_CRIMSON_SIPHON_DESC"
	crimson_siphon.ap_cost = 1
	crimson_siphon.buffer_cost = 4
	crimson_siphon.corruption_cost = 8.0
	crimson_siphon.base_damage = 11
	crimson_siphon.sever_multiplier = 1.0
	crimson_siphon.base_accuracy = 0.88
	crimson_siphon.is_sure_hit = false
	crimson_siphon.heals_self = 14
	crimson_siphon.requires_target = true

	hemato.spells = [blood_lance, coagulate, arterial_rupture, crimson_siphon]
	return hemato


static func build_telekinesis() -> KinesisData:
	var tele: KinesisData = KinesisData.new()
	tele.kinesis_id = &"vs_telekinesis"
	tele.name_key = "Telekinesis"
	tele.kinesis_type = GameEnums.KinesisType.TELEKINESIS
	tele.resonance_tag = GameEnums.ResonanceTag.SPACE
	tele.ap_cost_minor = 1
	tele.ap_cost_heavy = 2
	tele.buffer_cost = 6
	tele.base_damage = 12
	tele.can_incinerate_corpse = false

	var kinetic_snap: KinesisSpellData = KinesisSpellData.new()
	kinetic_snap.spell_id = &"kinetic_snap"
	kinetic_snap.name_key = "SPELL_TELE_SHOVE"
	kinetic_snap.description_key = "SPELL_TELE_SHOVE_DESC"
	kinetic_snap.ap_cost = 1
	kinetic_snap.buffer_cost = 6
	kinetic_snap.base_damage = 12
	kinetic_snap.sever_multiplier = 1.0
	kinetic_snap.base_accuracy = 0.90
	kinetic_snap.is_sure_hit = false
	kinetic_snap.requires_target = true

	var vector_shear: KinesisSpellData = KinesisSpellData.new()
	vector_shear.spell_id = &"vector_shear"
	vector_shear.name_key = "SPELL_TELE_COLLAPSE"
	vector_shear.description_key = "SPELL_TELE_COLLAPSE_DESC"
	vector_shear.ap_cost = 2
	vector_shear.buffer_cost = 10
	vector_shear.base_damage = 17
	vector_shear.sever_multiplier = 1.5
	vector_shear.base_accuracy = 0.84
	vector_shear.is_sure_hit = false
	vector_shear.requires_target = true

	var spatial_ward: KinesisSpellData = KinesisSpellData.new()
	spatial_ward.spell_id = &"spatial_ward"
	spatial_ward.name_key = "SPELL_TELE_WARD"
	spatial_ward.description_key = "SPELL_TELE_WARD_DESC"
	spatial_ward.ap_cost = 1
	spatial_ward.buffer_cost = 5
	spatial_ward.base_damage = 0
	spatial_ward.base_accuracy = 1.0
	spatial_ward.is_sure_hit = true
	spatial_ward.self_armor_bonus = 6
	spatial_ward.requires_target = false

	tele.spells = [kinetic_snap, vector_shear, spatial_ward]
	return tele


static func make_canvas_texture(diffuse_path: String, normal_path: String) -> CanvasTexture:
	var ct: CanvasTexture = CanvasTexture.new()
	ct.diffuse_texture = ResourceLoader.load(diffuse_path) as Texture2D
	if ResourceLoader.exists(normal_path):
		ct.normal_texture = ResourceLoader.load(normal_path) as Texture2D
	ct.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return ct


static func make_erasure_material(erasure_amount: float) -> ShaderMaterial:
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = ResourceLoader.load("res://assets/shaders/face_erasure.gdshader") as Shader
	mat.set_shader_parameter("erasure_amount", clampf(erasure_amount, 0.0, 1.0))
	return mat


static func compute_glitch_intensity() -> float:
	var luc: float = MindViceManager.get_current_lucidity()
	if luc > 60.0:
		return 0.0
	return clampf((60.0 - luc) / 60.0, 0.0, 1.0)
