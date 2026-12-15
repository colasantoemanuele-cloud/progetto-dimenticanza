extends GutTest

const REFUGE_SCENE: PackedScene = preload("res://scenes/vertical_slice/vs_hub_refuge.tscn")
const CORRIDOR_SCENE: PackedScene = preload("res://scenes/vertical_slice/vs_sector1_corridor.tscn")
const STATUS_MENU_SCENE: PackedScene = preload("res://scenes/ui/status_menu.tscn")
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


func _has_visible_mind_vice_bar(root: Node) -> bool:
	if root is CanvasItem and not (root as CanvasItem).visible:
		return false
	if root is MindViceBar:
		return true
	for child: Node in root.get_children():
		if _has_visible_mind_vice_bar(child):
			return true
	return false


func _collect_point_lights(root: Node, out: Array[PointLight2D]) -> void:
	if root is PointLight2D:
		out.append(root as PointLight2D)
	for child: Node in root.get_children():
		_collect_point_lights(child, out)


func test_w08b_lighting_zero_hud_and_status_menu_toggle() -> void:
	# 1. Verify InputMap toggle_status_menu action + Refuge lighting, Zero-HUD default state, and StatusMenu toggle
	assert_true(InputMap.has_action("toggle_status_menu"), "InputMap must define 'toggle_status_menu'.")
	assert_gte(InputMap.action_get_events("toggle_status_menu").size(), 3, "toggle_status_menu must bind Tab, Esc, and Gamepad Start.")

	var refuge: VsHubRefuge = REFUGE_SCENE.instantiate() as VsHubRefuge
	add_child_autofree(refuge)

	var refuge_mod: CanvasModulate = refuge.get_node_or_null("CanvasModulate") as CanvasModulate
	assert_not_null(refuge_mod)
	assert_gte(refuge_mod.color.v, 0.25, "Refuge CanvasModulate must NOT be pitch black (v >= 0.25).")

	var refuge_lantern: PointLight2D = refuge.player.get_lantern_light()
	assert_not_null(refuge_lantern, "Player must carry a personal LanternLight PointLight2D.")
	assert_gt(refuge_lantern.height, 0.0, "Player LanternLight must set height > 0 for Godot 4 normal maps.")

	var refuge_lights: Array[PointLight2D] = []
	_collect_point_lights(refuge, refuge_lights)
	assert_gte(refuge_lights.size(), 3)
	for lt: PointLight2D in refuge_lights:
		assert_gt(lt.height, 0.0, "Every PointLight2D in Refuge must set height > 0 for normal maps: %s" % lt.name)

	# Zero-HUD: MindViceBar must NOT be visible by default during exploration
	assert_false(_has_visible_mind_vice_bar(refuge), "Refuge must hide MindViceBar by default (Zero-HUD exploration).")

	# StatusMenu opens and closes cleanly, revealing MindViceBar only when opened
	var menu: StatusMenu = refuge.get_status_menu()
	assert_not_null(menu)
	assert_false(menu.is_menu_open())
	assert_true(menu.toggle_menu())
	assert_true(menu.is_menu_open())
	assert_true(_has_visible_mind_vice_bar(refuge), "MindViceBar must be accessible inside open StatusMenu.")
	assert_false(refuge.player.is_movement_enabled(), "Opening StatusMenu must pause player exploration movement.")
	menu.select_tab(1)
	assert_eq(menu.get_active_tab(), 1)
	menu.select_tab(2)
	assert_eq(menu.get_active_tab(), 2)
	menu.select_tab(3)
	assert_eq(menu.get_active_tab(), 3)
	assert_false(menu.toggle_menu())
	assert_false(menu.is_menu_open())
	assert_true(refuge.player.is_movement_enabled(), "Closing StatusMenu must restore player movement.")

	# 2. Verify Sector 1 Corridor lighting & Zero-HUD default state
	var corridor: VsSector1Corridor = CORRIDOR_SCENE.instantiate() as VsSector1Corridor
	add_child_autofree(corridor)

	var corr_mod: CanvasModulate = corridor.get_node_or_null("CanvasModulate") as CanvasModulate
	assert_not_null(corr_mod)
	assert_gte(corr_mod.color.v, 0.25, "Corridor CanvasModulate must NOT be pitch black (v >= 0.25).")

	var corr_lantern: PointLight2D = corridor.player.get_lantern_light()
	assert_not_null(corr_lantern)
	assert_gt(corr_lantern.height, 0.0, "Corridor Player LanternLight must set height > 0.")

	var corr_lights: Array[PointLight2D] = []
	_collect_point_lights(corridor, corr_lights)
	for lt: PointLight2D in corr_lights:
		assert_gt(lt.height, 0.0, "Every PointLight2D in Corridor must set height > 0: %s" % lt.name)

	assert_false(_has_visible_mind_vice_bar(corridor), "Corridor must hide MindViceBar by default (Zero-HUD exploration).")


func test_w08b_dynamic_heartbeat_emerges_in_cracked_and_fractured_states() -> void:
	MindViceManager.reset_for_new_run()
	AudioManager.set_mind_vice_distortion(0.0)
	assert_false(AudioManager.is_heartbeat_audible(), "Heartbeat must be silent when LUCID.")

	# Enter CRACKED (Lucidity = 50%)
	MindViceManager.add_synaptic_stress(50.0)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.CRACKED)
	assert_true(AudioManager.is_heartbeat_audible(), "Heartbeat must emerge in CRACKED threshold.")
	var cracked_db: float = AudioManager.get_heartbeat_volume_db()

	# Enter FRACTURED (Lucidity = 20%)
	MindViceManager.add_corruption(30.0)
	assert_eq(MindViceManager.get_threshold(), MindViceManager.ThresholdState.FRACTURED)
	assert_gt(AudioManager.get_heartbeat_volume_db(), cracked_db, "Heartbeat must grow louder in FRACTURED threshold.")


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

	# Finish combat cleanly to VICTORY (handling W08-D MORTALLY_WOUNDED extraction window)
	var safety: int = 0
	while mgr.state == CombatManager.CombatState.PLAYER_TURN and safety < 16:
		safety += 1
		if mgr.current_ap >= 2:
			mgr.perform_charged_snp_strike(GameEnums.AnatomicalSlot.TORSO)
		elif mgr.current_ap >= 1:
			mgr.perform_light_attack(GameEnums.AnatomicalSlot.TORSO)
		if mgr.state == CombatManager.CombatState.PLAYER_TURN:
			mgr.end_player_turn()

	if mgr.state == CombatManager.CombatState.MORTALLY_WOUNDED:
		mgr.perform_end_mortally_wounded_encounter()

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


func test_w08c_three_tier_world_interactables_good_neutral_bad_and_multistep() -> void:
	var refuge: VsHubRefuge = REFUGE_SCENE.instantiate() as VsHubRefuge
	add_child_autofree(refuge)
	var corridor: VsSector1Corridor = CORRIDOR_SCENE.instantiate() as VsSector1Corridor
	add_child_autofree(corridor)

	assert_gte(refuge.get_world_interactables().size(), 4, "Refuge must contain 4 WorldInteractable nodes.")
	assert_gte(corridor.get_world_interactables().size(), 3, "Corridor must contain 3 WorldInteractable nodes.")

	# 1. GOOD_MINOR (Refuge Surgical Kit): +1 Bandage, +6 Obols, one-shot
	var kit: WorldInteractable = refuge.get_node("InteractableSurgicalKit") as WorldInteractable
	var obols_start: int = GameState.obols
	var bandages_start: int = GameState.get_consumable_count(&"bandage")
	var kit_res: Dictionary = refuge.interact_with_world_interactable(kit)
	assert_true(bool(kit_res["executed"]))
	assert_eq(int(kit_res["outcome"]), GameEnums.InteractionOutcomeType.GOOD_MINOR)
	assert_eq(GameState.obols, obols_start + 6)
	assert_eq(GameState.get_consumable_count(&"bandage"), bandages_start + 1)
	var kit_repeat: Dictionary = refuge.interact_with_world_interactable(kit)
	assert_true(bool(kit_repeat["already_consumed"]), "One-shot surgical kit must not grant loot twice.")

	# 2. GOOD_MAJOR Multi-Step Chain (Corridor Corpse Key -> Refuge Sealed Reliquary)
	var reliquary: WorldInteractable = refuge.get_node("InteractableReliquary") as WorldInteractable
	var locked_res: Dictionary = refuge.interact_with_world_interactable(reliquary)
	assert_true(bool(locked_res["locked"]), "Reliquary must be locked before finding Brass Valve Key.")
	assert_false(bool(locked_res["executed"]))

	var corpse: WorldInteractable = corridor.get_node("InteractableCorpseKey") as WorldInteractable
	var corpse_res: Dictionary = corridor.interact_with_world_interactable(corpse)
	assert_true(bool(corpse_res["executed"]))
	assert_true(bool(GameState.get_narrative_flag(&"has_brass_reliquary_key", false)), "Step 1 must set brass key flag.")

	var know_before: int = GameState.get_experience(GameEnums.ResonanceTag.KNOWLEDGE)
	var obols_pre_reliq: int = GameState.obols
	var unlock_res: Dictionary = refuge.interact_with_world_interactable(reliquary)
	assert_true(bool(unlock_res["executed"]), "Step 2 Reliquary must unlock once key flag is set.")
	assert_eq(int(unlock_res["outcome"]), GameEnums.InteractionOutcomeType.GOOD_MAJOR)
	assert_eq(GameState.obols, obols_pre_reliq + 25)
	assert_eq(GameState.get_experience(GameEnums.ResonanceTag.KNOWLEDGE), know_before + 18)

	# 3. NEUTRAL (Refuge Condenser & Corridor Graffiti): atmospheric text, zero stat mutation
	var hp_snap: int = GameState.player_hp
	var cor_snap: float = MindViceManager.livello_corruzione
	var condenser: WorldInteractable = refuge.get_node("InteractableCondenser") as WorldInteractable
	var cond_res: Dictionary = refuge.interact_with_world_interactable(condenser)
	assert_true(bool(cond_res["executed"]))
	assert_eq(int(cond_res["outcome"]), GameEnums.InteractionOutcomeType.NEUTRAL)
	var graffiti: WorldInteractable = corridor.get_node("InteractableGraffiti") as WorldInteractable
	var graf_res: Dictionary = corridor.interact_with_world_interactable(graffiti)
	assert_true(bool(graf_res["executed"]))
	assert_eq(GameState.player_hp, hp_snap, "Neutral interactables must not alter HP.")
	assert_almost_eq(MindViceManager.livello_corruzione, cor_snap, 0.001, "Neutral interactables must not alter Corruption.")

	# 4. BAD_IMMEDIATE (Corridor Pulsing Mycopathy Vial): -12 HP, +10 Corruption, status_bleed flag
	var vial: WorldInteractable = corridor.get_node("InteractableMycoVial") as WorldInteractable
	var vial_res: Dictionary = corridor.interact_with_world_interactable(vial)
	assert_true(bool(vial_res["executed"]))
	assert_eq(int(vial_res["outcome"]), GameEnums.InteractionOutcomeType.BAD_IMMEDIATE)
	assert_eq(GameState.player_hp, hp_snap - 12, "BAD_IMMEDIATE vial must deal 12 HP damage.")
	assert_almost_eq(MindViceManager.livello_corruzione, cor_snap + 10.0, 0.001, "BAD_IMMEDIATE vial must spike Corruption +10.")
	assert_true(bool(GameState.get_narrative_flag(&"status_bleed", false)), "BAD_IMMEDIATE vial must set bleed status flag.")

	# 5. BAD_DELAYED (Refuge Elena's Personal Locket): silently sets elena_trust_broken = true & triggers hostile dialogue!
	var locket: WorldInteractable = refuge.get_node("InteractableElenaLocket") as WorldInteractable
	assert_false(bool(GameState.get_narrative_flag(&"elena_trust_broken", false)))
	var locket_res: Dictionary = refuge.interact_with_world_interactable(locket)
	assert_true(bool(locket_res["executed"]))
	assert_eq(int(locket_res["outcome"]), GameEnums.InteractionOutcomeType.BAD_DELAYED)
	assert_true(
		bool(GameState.get_narrative_flag(&"elena_trust_broken", false)),
		"Tampering with Elena's locket must set silent delayed hostility flag elena_trust_broken."
	)
	var hostile_balloon: DimenticanzaDialogueBalloon = await refuge.interact_with_beloved()
	assert_not_null(hostile_balloon)
	assert_true(
		hostile_balloon.get_displayed_line().contains("clasp") or hostile_balloon.get_displayed_line().contains("locket"),
		"Elena must react suspiciously/hostilely after her locket is tampered with."
	)
	hostile_balloon.dialogue_finished.emit()
	await get_tree().process_frame


func test_w08d_leave_it_permanently_neutralizes_enemy_and_flee_grace_and_silent_steps() -> void:
	# 1. Verify PlayerController disables exploration footsteps by default (W08-D Fix 4)
	var corridor: VsSector1Corridor = CORRIDOR_SCENE.instantiate() as VsSector1Corridor
	add_child(corridor)
	assert_false(corridor.player.footsteps_enabled, "Exploration footsteps must be disabled by default.")

	# 2. Verify standard FLEE applies 2.5s grace cooldown & prevents instant re-trigger
	assert_true(corridor.map_enemy.trigger_encounter())
	assert_true(corridor.is_in_combat())
	var flee_scene: CombatScene = corridor.combat_layer.get_child(0) as CombatScene
	assert_true(flee_scene.get_combat_manager().perform_flee())
	await get_tree().process_frame
	assert_false(corridor.is_in_combat())
	assert_false(corridor.map_enemy.is_defeated, "Standard FLEE must not mark enemy defeated.")
	assert_gte(corridor.map_enemy.flee_grace_timer, 2.0, "Standard FLEE must apply 2.5s aggro grace cooldown.")
	assert_false(corridor.map_enemy.trigger_encounter(), "MapEnemy must NOT re-trigger combat during FLEE grace cooldown.")

	# Expire cooldown, re-engage, sever BOTH offensive arms -> ENEMY_INCAPACITATED -> [LEAVE IT] -> SPARED_INCAPACITATED!
	corridor.map_enemy.flee_grace_timer = 0.0
	assert_true(corridor.map_enemy.trigger_encounter())
	var spare_scene: CombatScene = corridor.combat_layer.get_child(0) as CombatScene
	var mgr: CombatManager = spare_scene.get_combat_manager()
	var hemato: KinesisData = GameState.unlocked_kinesis[0]
	var sure_art: KinesisSpellData = hemato.spells[2].duplicate(true) as KinesisSpellData
	sure_art.is_sure_hit = true
	sure_art.ap_cost = 1
	assert_true(mgr.perform_kinesis_spell(hemato, sure_art, GameEnums.AnatomicalSlot.LEFT_ARM))
	assert_true(mgr.perform_kinesis_spell(hemato, sure_art, GameEnums.AnatomicalSlot.RIGHT_ARM))
	assert_eq(mgr.state, CombatManager.CombatState.ENEMY_INCAPACITATED)
	assert_true(mgr.perform_leave_it())
	await get_tree().process_frame

	assert_false(corridor.is_in_combat())
	assert_true(corridor.map_enemy.is_incapacitated_spared, "[LEAVE IT] must permanently neutralize MapEnemy.")
	assert_false(corridor.map_enemy.trigger_encounter(), "Spared incapacitated MapEnemy must NEVER re-trigger combat.")
	assert_true(
		bool(GameState.get_narrative_flag(MapEnemy.spared_flag_for(corridor.map_enemy.enemy_id), false)),
		"Spared state must persist in GameState.narrative_flags."
	)

	corridor.queue_free()
	await get_tree().process_frame

	# 3. Re-entering Sector 1 Corridor must keep the spared enemy permanently neutralized!
	var corridor_revisit: VsSector1Corridor = CORRIDOR_SCENE.instantiate() as VsSector1Corridor
	add_child_autofree(corridor_revisit)
	assert_true(corridor_revisit.map_enemy.is_incapacitated_spared, "Re-entering Corridor must preserve spared incapacitated enemy.")
	assert_false(corridor_revisit.map_enemy.trigger_encounter(), "Re-entered Corridor must NEVER re-trigger spared enemy.")
