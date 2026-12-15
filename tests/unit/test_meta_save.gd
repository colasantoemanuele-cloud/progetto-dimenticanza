extends GutTest

const TEST_SAVE_ROOT: String = "user://test_tmp/meta_save_w05/"
const GRAYBOX_ROOM_SCENE: PackedScene = preload("res://scenes/sectors/graybox_room.tscn")


func before_each() -> void:
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	MetaSaveManager.reset_runtime_exploration_tracking()
	MetaSaveManager.reset_telemetry_for_tests()
	_cleanup_dir_recursive(TEST_SAVE_ROOT)
	assert_true(MetaSaveManager.set_storage_root(TEST_SAVE_ROOT))


func after_each() -> void:
	_cleanup_dir_recursive(TEST_SAVE_ROOT)
	MetaSaveManager.set_storage_root(MetaSaveManager.DEFAULT_STORAGE_ROOT)
	MetaSaveManager.reset_runtime_exploration_tracking()
	GameState.reset_state()
	MindViceManager.reset_for_new_run()


func _cleanup_dir_recursive(res_or_user_path: String) -> void:
	var global_dir: String = ProjectSettings.globalize_path(res_or_user_path)
	var dir: DirAccess = DirAccess.open(res_or_user_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var item: String = dir.get_next()
	while not item.is_empty():
		var sub_path: String = res_or_user_path.path_join(item)
		if dir.current_is_dir():
			_cleanup_dir_recursive(sub_path)
		else:
			DirAccess.remove_absolute(global_dir.path_join(item))
		item = dir.get_next()
	dir.list_dir_end()
	DirAccess.remove_absolute(global_dir)


func test_adr028_dual_layer_save_load_and_sandbox_boundary() -> void:
	# Reject any path outside user://
	assert_false(MetaSaveManager.set_storage_root("/tmp/illegal_escape/"))
	assert_false(MetaSaveManager.set_storage_root("res://illegal/"))

	GameState.add_obols(77)
	GameState.set_extraction_band(GameEnums.ExtractionBand.POST_MORTEM)
	var mem: CoreMemoryData = CoreMemoryData.new()
	mem.memory_id = &"mem_beloved"
	mem.resonance_tag = GameEnums.ResonanceTag.AFFECTION
	mem.is_beloved_anchor = true
	mem.is_burned = true
	GameState.core_memories.append(mem)
	MindViceManager.add_forgetfulness(20.0)
	MindViceManager.add_corruption(15.0)
	MindViceManager.add_synaptic_stress(10.0)

	watch_signals(MetaSaveManager)
	assert_true(MetaSaveManager.save_game(1, Vector2(128, 256), "res://scenes/sectors/graybox_room.tscn"))
	assert_signal_emitted(MetaSaveManager, "game_saved")
	assert_true(FileAccess.file_exists(MetaSaveManager.get_save_file_path(1)))
	assert_true(FileAccess.file_exists(MetaSaveManager.get_telemetry_file_path()))

	# Wipe runtime state and reload from slot 1
	GameState.reset_state()
	MindViceManager.reset_for_new_run()
	var loaded: Dictionary = MetaSaveManager.load_game(1)
	assert_false(loaded.is_empty(), "Reload from slot 1 must return payload.")
	assert_eq(GameState.obols, 77)
	assert_eq(GameState.extraction_band, GameEnums.ExtractionBand.POST_MORTEM)
	assert_almost_eq(MindViceManager.cap_dimenticanza, 20.0, 0.001)
	assert_almost_eq(MindViceManager.livello_corruzione, 15.0, 0.001)
	assert_eq(MetaSaveManager.last_saved_player_position, Vector2(128, 256))

	# Layer 2 telemetry tracks saves and reloads independently even if save slot is deleted
	DirAccess.remove_absolute(ProjectSettings.globalize_path(MetaSaveManager.get_save_file_path(1)))
	var tel: Dictionary = MetaSaveManager.get_telemetry()
	assert_eq(int(tel["total_saves"]), 1)
	assert_eq(int(tel["total_reloads"]), 1)
	assert_gt(float(tel["false_vacuum_instability"]), 0.0)


func test_adr028_unclean_shutdown_alt_f4_detection() -> void:
	# Simulate active session left open (Alt+F4 / crash without clean shutdown)
	MetaSaveManager.check_and_mark_session_start()
	assert_eq(int(MetaSaveManager.get_telemetry()["unclean_shutdowns"]), 0)

	# Next boot sees session_active == true -> increments unclean_shutdowns!
	MetaSaveManager.check_and_mark_session_start()
	var tel: Dictionary = MetaSaveManager.get_telemetry()
	assert_eq(int(tel["unclean_shutdowns"]), 1, "Simulated Alt+F4 must increment unclean_shutdowns.")
	assert_gte(float(tel["false_vacuum_instability"]), 0.15)

	# Clean shutdown clears session_active so next boot does NOT count as unclean
	MetaSaveManager.mark_clean_shutdown()
	MetaSaveManager.check_and_mark_session_start()
	assert_eq(int(MetaSaveManager.get_telemetry()["unclean_shutdowns"]), 1)


func test_mnemonic_etcher_recovers_only_stress_never_oblivion_or_corruption() -> void:
	MindViceManager.add_forgetfulness(25.0)
	MindViceManager.add_corruption(30.0)
	MindViceManager.add_synaptic_stress(40.0)

	var chair: MnemonicEtcher = MnemonicEtcher.new()
	chair.etcher_id = &"test_chair_01"
	chair.slot_id = 1
	chair.stress_recovery_amount = 35.0
	add_child_autofree(chair)

	assert_true(chair.interact(Vector2(50, 60), "res://scenes/sectors/graybox_room.tscn"))
	assert_true(chair.is_unlocked)
	assert_almost_eq(MindViceManager.stress_sinaptico, 5.0, 0.001, "Etcher must relieve synaptic stress.")
	assert_almost_eq(MindViceManager.cap_dimenticanza, 25.0, 0.001, "Etcher must NEVER reduce Oblivion.")
	assert_almost_eq(MindViceManager.livello_corruzione, 30.0, 0.001, "Etcher must NEVER purge Corruption.")


func test_input_map_has_keyboard_and_gamepad_bindings() -> void:
	var required_actions: Array[StringName] = [
		&"move_up",
		&"move_down",
		&"move_left",
		&"move_right",
		&"interact",
		&"cancel",
	]
	for action: StringName in required_actions:
		assert_true(InputMap.has_action(action), "InputMap must define '%s'." % String(action))
		var events: Array[InputEvent] = InputMap.action_get_events(action)
		var has_keyboard: bool = false
		var has_gamepad: bool = false
		for ev: InputEvent in events:
			if ev is InputEventKey:
				has_keyboard = true
			if ev is InputEventJoypadButton or ev is InputEventJoypadMotion:
				has_gamepad = true
		assert_true(has_keyboard, "Action '%s' must have keyboard binding." % String(action))
		assert_true(has_gamepad, "Action '%s' must have gamepad/Steam Deck binding." % String(action))


func test_graybox_room_map_to_combat_and_back_without_leaks() -> void:
	var room: GrayboxRoom = GRAYBOX_ROOM_SCENE.instantiate() as GrayboxRoom
	assert_not_null(room)
	add_child_autofree(room)

	assert_false(room.is_in_combat())
	assert_true(room.player.is_movement_enabled())

	# Trigger visible MapEnemy encounter
	assert_true(room.map_enemy.trigger_encounter())
	assert_true(room.is_in_combat())
	assert_false(room.player.is_movement_enabled())

	# Close combat cleanly on victory
	var combat_node: CombatScene = room.combat_layer.get_child(0) as CombatScene
	assert_not_null(combat_node)
	combat_node.get_combat_manager().combat_ended.emit(CombatManager.CombatState.VICTORY)
	await get_tree().process_frame

	assert_false(room.is_in_combat())
	assert_true(room.player.is_movement_enabled())
	assert_true(room.map_enemy.is_defeated)
	assert_true(MetaSaveManager.is_enemy_defeated(room.map_enemy.enemy_id))
	assert_eq(room.combat_layer.get_child_count(), 0, "Combat overlay must be cleanly removed without leaks.")
