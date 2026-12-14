extends SceneTree

## Best-effort helper to render 4 PNG screenshots of scenes/ui/mind_vice_bar.tscn
## across the 4 Mind Vice thresholds into docs/reports/screenshots/.

const OUTPUT_DIR: String = "res://docs/reports/screenshots"
const BAR_SCENE_PATH: String = "res://scenes/ui/mind_vice_bar.tscn"


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		quit(0)
		return
	call_deferred("_run_capture")


func _run_capture() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var packed: PackedScene = ResourceLoader.load(BAR_SCENE_PATH) as PackedScene
	if packed == null:
		quit(1)
		return

	var canvas_bg: ColorRect = ColorRect.new()
	canvas_bg.color = Color(0.08, 0.07, 0.08, 1.0)
	canvas_bg.size = Vector2(320, 64)
	root.add_child(canvas_bg)

	var bar: Control = packed.instantiate() as Control
	if bar == null:
		quit(1)
		return
	bar.position = Vector2(20, 20)
	canvas_bg.add_child(bar)

	var states: Array[Dictionary] = [
		{ "name": "lucid", "cor": 10.0, "luc": 80.0, "void": 10.0, "threshold": 0 },
		{ "name": "cracked", "cor": 25.0, "luc": 45.0, "void": 20.0, "threshold": 1 },
		{ "name": "fractured", "cor": 40.0, "luc": 20.0, "void": 30.0, "threshold": 2 },
		{ "name": "collapse", "cor": 50.0, "luc": 0.0, "void": 40.0, "threshold": 3 },
	]

	for entry: Dictionary in states:
		bar.call(
			"apply_vice_state",
			float(entry["cor"]),
			float(entry["luc"]),
			float(entry["void"]),
			int(entry["threshold"])
		)
		await process_frame
		await process_frame
		var tex: ViewportTexture = root.get_texture()
		if tex != null:
			var img: Image = tex.get_image()
			if img != null:
				var crop: Image = img.get_region(Rect2i(0, 0, 320, 64))
				var out_path: String = ProjectSettings.globalize_path(
					OUTPUT_DIR.path_join("mind_vice_%s.png" % String(entry["name"]))
				)
				crop.save_png(out_path)
	quit(0)
