extends GutTest

const DIFFUSE_ASSETS: Array[String] = [
	"res://assets/art/portraits/portrait_beloved.png",
	"res://assets/art/portraits/portrait_player.png",
	"res://assets/art/sprites/rat_mutant_combat.png",
	"res://assets/art/sprites/player_sheet.png",
	"res://assets/art/sprites/beloved_npc.png",
	"res://assets/art/sprites/mnemonic_etcher.png",
	"res://assets/art/sprites/rat_mutant_map.png",
	"res://assets/art/tiles/sector1_tileset.png",
	"res://assets/art/props/sector1_props.png",
]

const NORMAL_ASSETS: Array[String] = [
	"res://assets/art/portraits/portrait_beloved_n.png",
	"res://assets/art/portraits/portrait_player_n.png",
	"res://assets/art/sprites/rat_mutant_combat_n.png",
	"res://assets/art/sprites/player_sheet_n.png",
	"res://assets/art/sprites/beloved_npc_n.png",
	"res://assets/art/sprites/mnemonic_etcher_n.png",
	"res://assets/art/sprites/rat_mutant_map_n.png",
	"res://assets/art/tiles/sector1_tileset_n.png",
	"res://assets/art/props/sector1_props_n.png",
]

const SHADER_PATHS: Array[String] = [
	"res://assets/shaders/face_erasure.gdshader",
	"res://assets/shaders/mind_vice_glitch.gdshader",
	"res://assets/shaders/fog_drift.gdshader",
]

const ANATOMY_UI_ASSETS: Array[String] = [
	"res://assets/art/ui/anatomy/body_skin.png",
	"res://assets/art/ui/anatomy/body_muscles.png",
	"res://assets/art/ui/anatomy/body_organs.png",
	"res://assets/art/ui/anatomy/body_bones.png",
	"res://assets/art/ui/anatomy/body_nervous_snp.png",
	"res://assets/art/ui/anatomy/body_corruption_overlay.png",
	"res://assets/art/ui/anatomy/brain_snc_detail.png",
	"res://assets/art/ui/anatomy/brain_corruption_overlay.png",
	"res://assets/art/ui/anatomy/skin/face_zoom.png",
	"res://assets/art/ui/anatomy/skin/hands_zoom.png",
	"res://assets/art/ui/anatomy/skin/feet_zoom.png",
	"res://assets/art/ui/anatomy/organs/heart.png",
	"res://assets/art/ui/anatomy/organs/lungs.png",
	"res://assets/art/ui/anatomy/organs/liver.png",
	"res://assets/art/ui/anatomy/organs/stomach.png",
	"res://assets/art/ui/anatomy/organs/intestine.png",
	"res://assets/art/ui/anatomy/organs/thyroid.png",
	"res://assets/art/ui/anatomy/brain/frontal.png",
	"res://assets/art/ui/anatomy/brain/temporal.png",
	"res://assets/art/ui/anatomy/brain/parietal.png",
	"res://assets/art/ui/anatomy/brain/occipital.png",
	"res://assets/art/ui/anatomy/brain/limbic.png",
	"res://assets/art/ui/anatomy/brain/cerebellum_brainstem.png",
]


func test_all_pilot_textures_and_normal_maps_load_cleanly() -> void:
	for path: String in DIFFUSE_ASSETS:
		var tex: Texture2D = ResourceLoader.load(path) as Texture2D
		assert_not_null(tex, "Diffuse texture must load cleanly: %s" % path)
		assert_gt(tex.get_width(), 0)
		assert_gt(tex.get_height(), 0)

	for n_path: String in NORMAL_ASSETS:
		var n_tex: Texture2D = ResourceLoader.load(n_path) as Texture2D
		assert_not_null(n_tex, "Normal map must load cleanly: %s" % n_path)
		assert_gt(n_tex.get_width(), 0)

	var light_tex: Texture2D = ResourceLoader.load("res://assets/art/ui/light_radial.png") as Texture2D
	assert_not_null(light_tex, "Radial light mask must load cleanly.")

	for a_path: String in ANATOMY_UI_ASSETS:
		var a_tex: Texture2D = ResourceLoader.load(a_path) as Texture2D
		assert_not_null(a_tex, "Anatomy UI plate must load cleanly: %s" % a_path)
		assert_gt(a_tex.get_width(), 0)
		assert_gt(a_tex.get_height(), 0)


func test_all_three_gothic_shaders_compile_with_expected_uniforms() -> void:
	for s_path: String in SHADER_PATHS:
		var sh: Shader = ResourceLoader.load(s_path) as Shader
		assert_not_null(sh, "Shader must load cleanly: %s" % s_path)
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = sh
		assert_not_null(mat.shader)

	# Verify exact uniform parameter support on face_erasure & mind_vice_glitch
	var erasure_mat: ShaderMaterial = ShaderMaterial.new()
	erasure_mat.shader = ResourceLoader.load("res://assets/shaders/face_erasure.gdshader") as Shader
	erasure_mat.set_shader_parameter("erasure_amount", 1.0)
	assert_almost_eq(float(erasure_mat.get_shader_parameter("erasure_amount")), 1.0, 0.001)

	var glitch_mat: ShaderMaterial = ShaderMaterial.new()
	glitch_mat.shader = ResourceLoader.load("res://assets/shaders/mind_vice_glitch.gdshader") as Shader
	glitch_mat.set_shader_parameter("intensity", 0.75)
	assert_almost_eq(float(glitch_mat.get_shader_parameter("intensity")), 0.75, 0.001)


func test_audio_manager_interactive_stream_and_sfx_headless_safe() -> void:
	var stream: AudioStreamInteractive = AudioManager.get_interactive_stream()
	assert_not_null(stream, "AudioManager must initialize AudioStreamInteractive.")
	assert_eq(stream.clip_count, 2)
	assert_eq(stream.get_clip_name(0), &"exploration")
	assert_eq(stream.get_clip_name(1), &"combat")
	assert_not_null(stream.get_clip_stream(0), "Exploration OGG clip must be attached.")
	assert_not_null(stream.get_clip_stream(1), "Combat OGG clip must be attached.")

	watch_signals(AudioManager)
	AudioManager.play_music_state(&"combat")
	assert_eq(AudioManager.get_current_music_state(), &"combat")
	assert_signal_emitted_with_parameters(AudioManager, "music_state_changed", [&"combat"])

	AudioManager.play_music_state(&"exploration")
	assert_eq(AudioManager.get_current_music_state(), &"exploration")

	AudioManager.set_mind_vice_distortion(0.6)
	assert_almost_eq(AudioManager.get_mind_vice_distortion(), 0.6, 0.001)
	AudioManager.set_mind_vice_distortion(0.0)

	for sfx_key: Variant in AudioManager.SFX_PATHS.keys():
		assert_true(
			AudioManager.play_sfx(sfx_key as StringName),
			"SFX '%s' must be loaded and headless-playable." % String(sfx_key)
		)

	# W08-E Layer 2: Verify reactive tension music layer is loaded & scales with Corruption/Lucidity
	assert_not_null(AudioManager.get_tension_layer_stream(), "Reactive tension layer OGG must be loaded.")
	MindViceManager.reset_for_new_run()
	AudioManager.play_music_state(&"exploration")
	var tension_calm_db: float = AudioManager.get_tension_volume_db()
	MindViceManager.add_corruption(70.0)
	var tension_corrupt_db: float = AudioManager.get_tension_volume_db()
	assert_gt(tension_corrupt_db, tension_calm_db + 10.0, "Reactive tension layer volume must rise when Corruption increases.")
	MindViceManager.reset_for_new_run()

	# W08-D Fix 4 / W08-E Layer 3: Verify 10-cue generative ambient pool & anti-repeat scheduler
	assert_eq(AudioManager.get_ambient_cue_count(), 10, "AudioManager must preload all 10 generative ambient cues.")
	AudioManager.play_music_state(&"exploration")
	var prev_idx: int = -1
	for _i: int in range(15):
		var next_idx: int = AudioManager.pick_next_ambient_cue_index()
		assert_gte(next_idx, 0)
		assert_lt(next_idx, 10)
		if prev_idx >= 0:
			assert_ne(next_idx, prev_idx, "Generative ambient scheduler must never pick the same cue twice in a row.")
		AudioManager.play_random_ambient_cue()
		prev_idx = AudioManager._last_ambient_index

	# Switching to combat must suspend exploration ambient cue playback
	AudioManager.play_music_state(&"combat")
	assert_false(AudioManager.play_random_ambient_cue(), "Exploration ambient cues must suspend during combat.")
	AudioManager.play_music_state(&"exploration")


func test_legal_ai_asset_log_covers_all_generated_art_and_audio_files() -> void:
	var f: FileAccess = FileAccess.open("res://LEGAL_AI_ASSET_LOG.csv", FileAccess.READ)
	assert_not_null(f, "LEGAL_AI_ASSET_LOG.csv must be readable.")
	var logged_paths: Dictionary = {}
	var line_idx: int = 0
	while not f.eof_reached():
		var row: PackedStringArray = f.get_csv_line()
		if line_idx > 0 and row.size() >= 9 and not row[1].strip_edges().is_empty():
			logged_paths[row[1].strip_edges()] = true
		line_idx += 1
	f.close()

	var all_expected: Array[String] = []
	for p: String in DIFFUSE_ASSETS:
		all_expected.append(p.trim_prefix("res://"))
	for p: String in NORMAL_ASSETS:
		all_expected.append(p.trim_prefix("res://"))
	all_expected.append("assets/art/ui/light_radial.png")
	for a_path: String in ANATOMY_UI_ASSETS:
		all_expected.append(a_path.trim_prefix("res://"))
	all_expected.append("assets/audio/music/bgm_exploration.ogg")
	all_expected.append("assets/audio/music/bgm_tension_layer.ogg")
	all_expected.append("assets/audio/music/bgm_combat.ogg")
	for sfx_path: Variant in AudioManager.SFX_PATHS.values():
		all_expected.append(String(sfx_path).trim_prefix("res://"))
	for amb_path: String in AudioManager.AMBIENT_CUE_PATHS:
		all_expected.append(amb_path.trim_prefix("res://"))

	for rel_path: String in all_expected:
		assert_true(
			logged_paths.has(rel_path),
			"LEGAL_AI_ASSET_LOG.csv is missing provenance entry for '%s'." % rel_path
		)
