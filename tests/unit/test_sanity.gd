extends GutTest

const PROBE_FILE_PATH: String = "user://sanity_probe.tmp"
const PROBE_PAYLOAD: String = "LOOM_SANDBOX_OK"


func test_viewport_and_pixel_art_settings() -> void:
	assert_eq(
		int(ProjectSettings.get_setting("display/window/size/viewport_width")),
		640,
		"Viewport width must be 640px."
	)
	assert_eq(
		int(ProjectSettings.get_setting("display/window/size/viewport_height")),
		360,
		"Viewport height must be 360px."
	)
	assert_eq(
		int(ProjectSettings.get_setting("display/window/size/window_width_override")),
		1280,
		"2x desktop test window width must be 1280px."
	)
	assert_eq(
		int(ProjectSettings.get_setting("display/window/size/window_height_override")),
		720,
		"2x desktop test window height must be 720px."
	)
	assert_eq(
		String(ProjectSettings.get_setting("display/window/stretch/mode")),
		"viewport",
		"Stretch mode must be 'viewport'."
	)
	assert_eq(
		String(ProjectSettings.get_setting("display/window/stretch/aspect")),
		"keep",
		"Stretch aspect must be 'keep'."
	)
	assert_eq(
		String(ProjectSettings.get_setting("display/window/stretch/scale_mode")),
		"integer",
		"Scale mode must be 'integer'."
	)
	assert_eq(
		int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter")),
		0,
		"Default canvas texture filter must be Nearest (0)."
	)
	assert_true(
		bool(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel")),
		"2D transform pixel snapping must be enabled."
	)
	assert_true(
		bool(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel")),
		"2D vertex pixel snapping must be enabled."
	)
	assert_eq(
		String(ProjectSettings.get_setting("rendering/renderer/rendering_method")),
		"gl_compatibility",
		"Renderer must be 'gl_compatibility'."
	)


func test_required_addons_present() -> void:
	assert_true(
		DirAccess.dir_exists_absolute("res://addons/dialogue_manager"),
		"addons/dialogue_manager directory must exist."
	)
	assert_true(
		FileAccess.file_exists("res://addons/dialogue_manager/plugin.cfg"),
		"Dialogue Manager plugin.cfg must exist."
	)
	assert_true(
		DirAccess.dir_exists_absolute("res://addons/gut"),
		"addons/gut directory must exist."
	)
	assert_true(
		FileAccess.file_exists("res://addons/gut/plugin.cfg"),
		"GUT plugin.cfg must exist."
	)


func test_user_sandbox_read_write_access() -> void:
	var write_file: FileAccess = FileAccess.open(PROBE_FILE_PATH, FileAccess.WRITE)
	assert_not_null(write_file, "user:// must be writable for meta-horror and save sandbox.")
	if write_file != null:
		write_file.store_string(PROBE_PAYLOAD)
		write_file.close()

	assert_true(
		FileAccess.file_exists(PROBE_FILE_PATH),
		"Written probe file must exist in user://."
	)

	var read_file: FileAccess = FileAccess.open(PROBE_FILE_PATH, FileAccess.READ)
	assert_not_null(read_file, "user:// probe file must be readable.")
	var read_content: String = ""
	if read_file != null:
		read_content = read_file.get_as_text()
		read_file.close()

	assert_eq(read_content, PROBE_PAYLOAD, "Read-back content from user:// must match written payload.")

	var remove_err: Error = DirAccess.remove_absolute(ProjectSettings.globalize_path(PROBE_FILE_PATH))
	assert_eq(remove_err, OK, "Cleanup of temporary probe file in user:// must succeed.")
