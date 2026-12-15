extends GutTest

const REFUGE_SCENE: PackedScene = preload("res://scenes/vertical_slice/vs_hub_refuge.tscn")
const CORRIDOR_SCENE: PackedScene = preload("res://scenes/vertical_slice/vs_sector1_corridor.tscn")
const TEST_SAVE_ROOT: String = "user://test_tmp/vs_e2e_w08/"


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	LocalizationManager.set_locale("en")
	MetaSaveManager.reset_runtime_exploration_tracking()
	MetaSaveManager.reset_telemetry_for_tests()
	_cleanup_dir(TEST_SAVE_ROOT)
	assert_true(MetaSaveManager.set_storage_root(TEST_SAVE_ROOT))


func after_each() -> void:
	_cleanup_dir(TEST_SAVE_ROOT)
	MetaSaveManager.set_storage_root(MetaSaveManager.DEFAULT_STORAGE_ROOT)
	MetaSaveManager.reset_runtime_exploration_tracking()
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	AudioManager.play_music_state(&"exploration")
	AudioManager.set_mind_vice_distortion(0.0)


func _cleanup_dir(path: String) -> void:
	var global_dir: String = ProjectSettings.globalize_path(path)
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var item: String = dir.get_next()
	while not item.is_empty():
		var sub: String = path.path_join(item)
		if dir.current_is_dir():
			_cleanup_dir(sub)
		else:
			DirAccess.remove_absolute(global_dir.path_join(item))
		item = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(global_dir)


func test_full_vertical_slice_emotional_and_systemic_loop() -> void:
	# 1. Start in The Refuge — Beloved (Elena) is intact & remembered
	var refuge_before: VsHubRefuge = REFUGE_SCENE.instantiate() as VsHubRefuge
	assert_not_null(refuge_before)
	add_child(refuge_before)

	assert_false(DialogueFilter.is_speaker_forgotten("beloved"), "Beloved must be remembered before Overcast.")
	var balloon_before: DimenticanzaDialogueBalloon = await refuge_before.interact_with_beloved()
	assert_not_null(balloon_before)
	assert_eq(balloon_before.get_displayed_speaker(), "Elena")
	var mat_before: ShaderMaterial = refuge_before.get_last_portrait_material()
	assert_not_null(mat_before)
	assert_almost_eq(float(mat_before.get_shader_parameter("erasure_amount")), 0.0, 0.001)

	# Cleanly finish pre-Overcast Refuge visit
	balloon_before.dialogue_finished.emit()
	refuge_before.queue_free()
	await get_tree().process_frame

	# 2. Enter Sector 1 Conduit Corridor & etch at Mnemonic Etcher
	var corridor: VsSector1Corridor = CORRIDOR_SCENE.instantiate() as VsSector1Corridor
	assert_not_null(corridor)
	add_child(corridor)
	assert_eq(AudioManager.get_current_music_state(), &"exploration")

	MindViceManager.add_synaptic_stress(20.0)
	assert_true(corridor.use_mnemonic_etcher(), "Mnemonic Etcher must save cleanly into user://test_tmp/.")
	assert_true(FileAccess.file_exists(MetaSaveManager.get_save_file_path(1)))
	assert_true(FileAccess.file_exists(MetaSaveManager.get_telemetry_file_path()))
	assert_almost_eq(MindViceManager.stress_sinaptico, 0.0, 0.001, "Etcher must relieve synaptic stress.")

	# 3. Trigger visible MapEnemy encounter -> combat music state -> Resonant Overcast burning Beloved memory!
	assert_true(corridor.map_enemy.trigger_encounter())
	assert_true(corridor.is_in_combat())
	assert_eq(AudioManager.get_current_music_state(), &"combat", "Combat must switch AudioManager to 'combat'.")

	var combat_scene: CombatScene = corridor.combat_layer.get_child(0) as CombatScene
	assert_not_null(combat_scene)
	var mgr: CombatManager = combat_scene.get_combat_manager()

	var beloved_mem: CoreMemoryData = GameState.core_memories[0]
	assert_eq(beloved_mem.memory_id, &"mem_beloved_anchor")
	assert_true(beloved_mem.is_beloved_anchor)
	var hemato: KinesisData = GameState.unlocked_kinesis[0]
	assert_eq(hemato.resonance_tag, GameEnums.ResonanceTag.AFFECTION)

	# Resonant Overcast at 0 AP cost permanently burns Elena's memory!
	assert_true(mgr.perform_overcast(beloved_mem, hemato, GameEnums.AnatomicalSlot.TORSO))
	assert_true(beloved_mem.is_burned)
	assert_gte(MindViceManager.cap_dimenticanza, 25.0, "Oblivion cap must rise irreversibly.")

	# Finish combat cleanly to VICTORY
	var safety: int = 0
	while mgr.state == CombatManager.CombatState.PLAYER_TURN and safety < 10:
		safety += 1
		if mgr.current_ap >= 2:
			mgr.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO)
		elif mgr.current_ap >= 1:
			mgr.perform_light_attack(GameEnums.AnatomicalSlot.TORSO)
		if mgr.state == CombatManager.CombatState.PLAYER_TURN:
			mgr.end_player_turn()

	var final_state: CombatManager.CombatState = mgr.state
	await get_tree().process_frame
	assert_eq(final_state, CombatManager.CombatState.VICTORY)
	assert_false(corridor.is_in_combat(), "Combat overlay must close after Victory.")
	assert_eq(AudioManager.get_current_music_state(), &"exploration", "Audio must return to 'exploration' after Victory.")
	assert_true(corridor.map_enemy.is_defeated)

	corridor.queue_free()
	await get_tree().process_frame

	# 4. Return to The Refuge — Emotional Payoff: ??? speaker + eroded face shader + irreversible Oblivion!
	var refuge_after: VsHubRefuge = REFUGE_SCENE.instantiate() as VsHubRefuge
	assert_not_null(refuge_after)
	add_child(refuge_after)

	assert_true(DialogueFilter.is_speaker_forgotten("beloved"), "Beloved must now be irreversibly forgotten.")
	var balloon_after: DimenticanzaDialogueBalloon = await refuge_after.interact_with_beloved()
	assert_not_null(balloon_after)
	assert_true(
		balloon_after.get_displayed_speaker().contains("???"),
		"Forgotten Beloved speaker name in Refuge must degrade to ???."
	)
	var mat_after: ShaderMaterial = refuge_after.get_last_portrait_material()
	assert_not_null(mat_after)
	assert_gt(
		float(mat_after.get_shader_parameter("erasure_amount")),
		0.8,
		"Forgotten Beloved portrait must activate face_erasure.gdshader (> 0.8)."
	)
	assert_gte(MindViceManager.cap_dimenticanza, 25.0, "Oblivion cap must remain permanently elevated.")

	balloon_after.dialogue_finished.emit()
	refuge_after.queue_free()
	await get_tree().process_frame
