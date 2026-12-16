class_name ZoneMinimapCanvas
extends Control

## Custom Canvas rendering topological links for the 20 nodes of the active La Galleria zone (Week 10).

var edges_to_draw: Array[Dictionary] = []
var map_faded_by_space_oblivion: bool = false


func set_graph_edges(edges: Array[Dictionary], space_burned: bool) -> void:
	edges_to_draw = edges
	map_faded_by_space_oblivion = space_burned
	queue_redraw()


func _draw() -> void:
	# Subtle gothic grid frame
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.055, 0.06, 0.92), true)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.45, 0.36, 0.22, 0.65), false, 2.0)

	if map_faded_by_space_oblivion:
		return

	for e: Dictionary in edges_to_draw:
		var a: Vector2 = e["from"] as Vector2
		var b: Vector2 = e["to"] as Vector2
		var is_active: bool = bool(e.get("active", false))
		var is_one_way: bool = bool(e.get("one_way", false))
		var col: Color = Color(0.88, 0.72, 0.36, 0.85) if is_active else Color(0.38, 0.35, 0.32, 0.55)
		if is_one_way:
			col = Color(0.85, 0.28, 0.28, 0.80)
		draw_line(a, b, col, 2.4 if is_active else 1.4, true)
