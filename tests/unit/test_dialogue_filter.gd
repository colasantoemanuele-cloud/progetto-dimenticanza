extends GutTest

const BALLOON_SCENE: PackedScene = preload("res://scenes/ui/dialogue_balloon.tscn")
const TEST_DIALOGUE_PATH: String = "res://dialogue/test_degradation.dialogue"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")


func after_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")


func test_adr001_affection_oblivion_replaces_beloved_name_with_question_marks() -> void:
	var beloved_mem: CoreMemoryData = CoreMemoryData.new()
	beloved_mem.memory_id = &"mem_beloved_anchor"
	beloved_mem.resonance_tag = GameEnums.ResonanceTag.AFFECTION
	beloved_mem.is_beloved_anchor = true
	beloved_mem.is_burned = false
	GameState.core_memories.append(beloved_mem)

	assert_false(DialogueFilter.is_speaker_forgotten("beloved"))
	assert_eq(DialogueFilter.filter_speaker_name("beloved", "SPEAKER_BELOVED"), "Elena")

	# Burn Beloved Core Memory -> immediate ??? transformation
	assert_true(GameState.burn_core_memory(&"mem_beloved_anchor"))
	assert_true(DialogueFilter.is_speaker_forgotten("beloved"))
	var degraded_name: String = DialogueFilter.filter_speaker_name("beloved", "SPEAKER_BELOVED")
	assert_true(degraded_name.contains("???"), "Forgotten speaker name must become ???.")

	var degraded_line: String = DialogueFilter.filter_line("Elena holds the brass lamp.", { "speaker_id": "beloved", "speaker_name": "Elena" })
	assert_true(degraded_line.contains("???"), "Nominal references in text must become ???.")
	assert_false(degraded_line.contains("Elena"))


func test_adr009_knowledge_oblivion_injects_unreadable_glyphs() -> void:
	var know_mem: CoreMemoryData = CoreMemoryData.new()
	know_mem.memory_id = &"mem_knowledge"
	know_mem.resonance_tag = GameEnums.ResonanceTag.KNOWLEDGE
	know_mem.is_burned = true
	GameState.core_memories.append(know_mem)

	assert_true(DialogueFilter.is_knowledge_degraded())
	var line: String = DialogueFilter.filter_line("Calibrate the synaptic amplifier inside the archive.")
	assert_true(line.contains("░▒▓█"), "Burned KNOWLEDGE memory must corrupt words into glyphs.")


func test_adr013_all_four_extraction_band_corruption_filters_are_distinct() -> void:
	var sample: String = "Stay in the corridor where the light keeps you safe."
	MindViceManager.add_corruption(70.0)

	# 1. Telepath (BETA_GAMMA)
	GameState.reset_state()
	GameState.set_extraction_band(GameEnums.ExtractionBand.BETA_GAMMA)
	var tele_out: String = DialogueFilter.filter_line(sample)
	assert_true(tele_out.contains("hiding something"), "Telepath filter must inject paranoid whispers.")

	# 2. Oneirophage (THETA_DELTA)
	GameState.reset_state()
	GameState.set_extraction_band(GameEnums.ExtractionBand.THETA_DELTA)
	var oneiro_out: String = DialogueFilter.filter_line(sample)
	assert_true(oneiro_out.contains("waking ward") or oneiro_out.contains("dream"), "Oneirophage filter must rewrite into dream text.")

	# 3. Necromancer (POST_MORTEM)
	GameState.reset_state()
	GameState.set_extraction_band(GameEnums.ExtractionBand.POST_MORTEM)
	var necro_out: String = DialogueFilter.filter_line(sample)
	assert_true(necro_out.contains("marble") or necro_out.contains("phantom incision"), "Necromancer filter must inject funerary echoes.")

	# 4. Druid (LIMBIC_PREVERBAL)
	GameState.reset_state()
	GameState.set_extraction_band(GameEnums.ExtractionBand.LIMBIC_PREVERBAL)
	var druid_out: String = DialogueFilter.filter_line(sample)
	assert_true(
		druid_out.contains("[THREAT]") or druid_out.contains("[PREY]") or druid_out.contains("[FLEE]") or druid_out.contains("[BLEED]"),
		"Druid filter must replace speech with primal pre-verbal markers."
	)

	# All 4 outputs must be mutually distinct
	assert_ne(tele_out, oneiro_out)
	assert_ne(tele_out, necro_out)
	assert_ne(tele_out, druid_out)
	assert_ne(oneiro_out, necro_out)
	assert_ne(necro_out, druid_out)


func test_adr022_runtime_en_it_localization_switch() -> void:
	LocalizationManager.set_locale("en")
	var en_text: String = LocalizationManager.translate_key("UI_DOOR_TO_REFUGE")
	assert_true(en_text.contains("Refuge"), "English locale must resolve strings.csv EN entry.")

	LocalizationManager.set_locale("it")
	var it_text: String = LocalizationManager.translate_key("UI_DOOR_TO_REFUGE")
	assert_true(it_text.contains("Rifugio"), "Italian locale must resolve strings.csv IT entry.")
	assert_ne(en_text, it_text)


func test_dialogue_balloon_instantiation_and_resource_load() -> void:
	var dlg: DialogueResource = ResourceLoader.load(TEST_DIALOGUE_PATH) as DialogueResource
	assert_not_null(dlg, "test_degradation.dialogue must load cleanly via Dialogue Manager 4.2.0.")

	var balloon: DimenticanzaDialogueBalloon = BALLOON_SCENE.instantiate() as DimenticanzaDialogueBalloon
	assert_not_null(balloon, "dialogue_balloon.tscn must instantiate cleanly.")
	add_child_autofree(balloon)

	await balloon.start(dlg, "start")
	assert_true(balloon.is_balloon_active())
	assert_eq(balloon.get_displayed_speaker(), "Elena")
	assert_true(balloon.get_displayed_line().contains("Loom"))
