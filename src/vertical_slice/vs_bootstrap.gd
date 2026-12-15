class_name VerticalSliceBootstrap
extends RefCounted

## Initializes a complete, consistent Vertical Slice run state when GameState is empty.
## Loads data/memories/vs_beloved_memory.tres + 5 complementary Core Memories, Hematokinesis [AFFECTION],
## Telekinesis [SPACE], and LIMBIC_PREVERBAL band so Extraction & Resonant Overcast both shine.

const BELOVED_MEMORY_PATH: String = "res://data/memories/vs_beloved_memory.tres"


static func ensure_initialized() -> void:
	if not GameState.core_memories.is_empty():
		return

	GameState.add_obols(25)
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
	GameState.unlock_kinesis(hemato)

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
	GameState.unlock_kinesis(tele)

	for tag_val: int in GameEnums.ResonanceTag.values():
		GameState.add_experience(tag_val as GameEnums.ResonanceTag, 24)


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
