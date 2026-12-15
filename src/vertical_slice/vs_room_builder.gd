class_name VsRoomBuilder
extends RefCounted

## Builds non-repeating gothic floor & perimeter wall tile grids from sector1_tileset.png (+ _n.png)
## using crisp pixel-snapped 32x32 Sprite2D tiles with full CanvasTexture normal-map lighting (W08-C).

const TILE_SIZE: int = 32


## tile_grid is an Array of rows (11 rows x 20 cols for 640x360), where each cell is Vector2i(col, row)
## inside the 256x128 (8x4) sector1_tileset.png atlas.
static func build_tile_grid(parent: Node2D, tiles_ct: CanvasTexture, tile_grid: Array) -> void:
	if parent == null or tiles_ct == null:
		return
	for child: Node in parent.get_children():
		child.queue_free()

	for gy: int in range(tile_grid.size()):
		var row: Array = tile_grid[gy] as Array
		for gx: int in range(row.size()):
			var atlas_coord: Vector2i = row[gx] as Vector2i
			var sp: Sprite2D = Sprite2D.new()
			sp.texture = tiles_ct
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.region_enabled = true
			sp.region_rect = Rect2(
				float(atlas_coord.x * TILE_SIZE),
				float(atlas_coord.y * TILE_SIZE),
				float(TILE_SIZE),
				float(TILE_SIZE)
			)
			sp.centered = false
			sp.position = Vector2(float(gx * TILE_SIZE), float(gy * TILE_SIZE))
			parent.add_child(sp)


## Curated non-repeating 20x12 gothic Refuge tile layout (warm sanctuary masonry, liturgical rug, brass pipes, cracks).
static func get_refuge_tile_grid() -> Array:
	var grid: Array = []
	# Row 0 & Row 1: Gothic perimeter north wall (arches, brass pipes, sconce brackets, ashlar masonry)
	grid.append([
		Vector2i(4, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(7, 1),
		Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 1), Vector2i(2, 1), Vector2i(7, 1),
		Vector2i(1, 1), Vector2i(0, 1), Vector2i(2, 1), Vector2i(1, 1), Vector2i(0, 1),
		Vector2i(7, 1), Vector2i(2, 1), Vector2i(1, 1), Vector2i(0, 1), Vector2i(5, 1),
	])
	grid.append([
		Vector2i(4, 1), Vector2i(0, 3), Vector2i(0, 3), Vector2i(5, 2), Vector2i(0, 3),
		Vector2i(1, 2), Vector2i(0, 3), Vector2i(4, 2), Vector2i(0, 3), Vector2i(0, 3),
		Vector2i(0, 3), Vector2i(6, 2), Vector2i(0, 3), Vector2i(1, 2), Vector2i(0, 3),
		Vector2i(0, 3), Vector2i(5, 2), Vector2i(0, 3), Vector2i(7, 2), Vector2i(5, 1),
	])
	# Rows 2..9: Mixed non-repeating Refuge floor variants (row 2 of tileset: 0..7)
	var refuge_rows: Array = [
		[4, 0, 1, 0, 5, 0, 4, 0, 0, 6, 0, 4, 0, 1, 0, 5, 0, 0, 7, 5],
		[4, 6, 0, 3, 0, 1, 0, 4, 2, 2, 2, 2, 0, 0, 6, 0, 1, 0, 0, 5],
		[4, 0, 5, 0, 0, 0, 1, 0, 2, 2, 2, 2, 4, 0, 0, 3, 0, 5, 1, 5],
		[4, 1, 0, 0, 6, 0, 0, 0, 2, 2, 2, 2, 0, 1, 0, 0, 4, 0, 0, 5],
		[4, 0, 0, 7, 0, 4, 0, 1, 0, 0, 6, 0, 0, 0, 5, 0, 0, 1, 6, 5],
		[4, 5, 1, 0, 0, 0, 3, 0, 4, 0, 0, 1, 7, 0, 0, 4, 0, 0, 0, 5],
		[4, 0, 6, 0, 1, 0, 0, 5, 0, 6, 0, 0, 0, 3, 0, 1, 7, 0, 4, 5],
		[4, 7, 0, 4, 0, 1, 0, 0, 7, 0, 1, 0, 6, 0, 4, 0, 0, 1, 7, 5],
	]
	for r_data: Array in refuge_rows:
		var row: Array = []
		for c_idx: int in range(20):
			var v: int = int(r_data[c_idx])
			if c_idx == 0:
				row.append(Vector2i(4, 1))
			elif c_idx == 19:
				row.append(Vector2i(5, 1))
			else:
				row.append(Vector2i(v, 2))
		grid.append(row)
	# Row 10 & 11: Bottom foreground parapet wall
	var bot_row: Array = []
	for c_idx: int in range(20):
		if c_idx == 0:
			bot_row.append(Vector2i(4, 1))
		elif c_idx == 19:
			bot_row.append(Vector2i(5, 1))
		else:
			bot_row.append(Vector2i(6, 1))
	grid.append(bot_row)
	grid.append(bot_row.duplicate())
	return grid


## Curated non-repeating 20x12 gothic Sector 1 Conduit layout (grates, ichor, dried blood, cables, rubble, mycopathy moss).
static func get_corridor_tile_grid() -> Array:
	var grid: Array = []
	# Row 0: Gothic north conduit wall (pipes, cracked organic tendrils, blind arches, sconces)
	grid.append([
		Vector2i(4, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 1), Vector2i(0, 1),
		Vector2i(7, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(1, 1), Vector2i(2, 1),
		Vector2i(3, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(7, 1), Vector2i(3, 1),
		Vector2i(2, 1), Vector2i(1, 1), Vector2i(3, 1), Vector2i(2, 1), Vector2i(5, 1),
	])
	# Row 1: Shadowed base along north wall + rubble/pipes
	grid.append([
		Vector2i(4, 1), Vector2i(1, 0), Vector2i(6, 0), Vector2i(0, 0), Vector2i(5, 0),
		Vector2i(0, 0), Vector2i(4, 0), Vector2i(1, 0), Vector2i(6, 0), Vector2i(3, 0),
		Vector2i(4, 0), Vector2i(0, 0), Vector2i(5, 0), Vector2i(1, 0), Vector2i(7, 0),
		Vector2i(3, 0), Vector2i(6, 0), Vector2i(7, 0), Vector2i(1, 0), Vector2i(5, 1),
	])
	# Rows 2..9: Mixed 8-variant gothic conduit floor (row 0 of tileset: 0..7)
	var corr_rows: Array = [
		[4, 0, 1, 5, 0, 0, 2, 0, 1, 6, 0, 4, 0, 2, 0, 3, 7, 0, 6, 5],
		[4, 6, 0, 2, 1, 0, 5, 0, 3, 0, 1, 0, 5, 0, 4, 0, 2, 7, 0, 5],
		[4, 0, 5, 0, 0, 4, 0, 1, 0, 2, 0, 3, 0, 1, 0, 7, 0, 3, 1, 5],
		[4, 1, 0, 3, 0, 5, 0, 6, 0, 0, 4, 0, 2, 0, 5, 0, 4, 0, 7, 5],
		[4, 0, 2, 0, 1, 0, 3, 0, 5, 1, 0, 6, 0, 3, 0, 2, 0, 1, 3, 5],
		[4, 6, 0, 1, 5, 0, 0, 2, 0, 7, 3, 0, 1, 0, 4, 0, 7, 6, 0, 5],
		[4, 0, 4, 0, 0, 6, 1, 0, 7, 3, 7, 0, 5, 1, 0, 3, 0, 2, 7, 5],
		[4, 1, 6, 3, 0, 1, 0, 6, 3, 7, 1, 6, 0, 4, 7, 0, 6, 7, 3, 5],
	]
	for r_data: Array in corr_rows:
		var row: Array = []
		for c_idx: int in range(20):
			var v: int = int(r_data[c_idx])
			if c_idx == 0:
				row.append(Vector2i(4, 1))
			elif c_idx == 19:
				row.append(Vector2i(5, 1))
			else:
				row.append(Vector2i(v, 0))
		grid.append(row)
	# Row 10 & 11: Bottom foreground parapet wall
	var bot_row: Array = []
	for c_idx: int in range(20):
		if c_idx == 0:
			bot_row.append(Vector2i(4, 1))
		elif c_idx == 19:
			bot_row.append(Vector2i(5, 1))
		else:
			bot_row.append(Vector2i(6, 1))
	grid.append(bot_row)
	grid.append(bot_row.duplicate())
	return grid
