class_name MapView
extends Node2D
## One loaded map: a TileMapLayer built from data/maps/<id>.json, plus questions movement asks
## ("can I walk here?", "what's this tile's behavior?"). All answers come from TileSet custom data.

const TILE := OverworldTiles.TILE_SIZE
const FACING_VECTORS := {"up": Vector2i.UP, "down": Vector2i.DOWN, "left": Vector2i.LEFT, "right": Vector2i.RIGHT}

var map_id: String = ""
var map_data: Dictionary = {}
var size_cells := Vector2i.ZERO
var layer: TileMapLayer
## Cable tangles' "over" cells, one layer per row, drawn above characters standing in that row.
var overs: Array = []
## Separate trees for themes whose "tree" is a real tree (OverworldTiles.tree_texture).
var forest: Node2D
## Shading for depth: roofs, eaves, building shadows, shores, the edges of cable tangles (DepthView).
var depth: DepthView
## Cells taken by NPCs and other solid events (Phase 4b fills this in).
var occupied: Dictionary = {}


## Builds the map. Returns false if the map couldn't be loaded.
func load_map(id: String) -> bool:
	map_id = id
	map_data = DataRegistry.get_map(id)
	if map_data.is_empty():
		return false
	for old in [layer, forest, depth] + overs:
		if old != null:
			old.queue_free()
	overs = []
	var theme := String(map_data.get("tileset", OverworldTiles.DEFAULT_THEME))
	layer = TileMapLayer.new()
	layer.name = "Ground"
	layer.tile_set = OverworldTiles.tile_set(theme)
	layer.scale = Vector2.ONE * float(TILE) / OverworldTiles.ART_SIZE  # 32px art in 16px cells
	add_child(layer)
	var legend: Dictionary = map_data["legend"]
	var rows: Array = map_data["rows"]
	size_cells = Vector2i(String(rows[0]).length(), rows.size())
	var tree_tex := OverworldTiles.tree_texture(theme)
	var over_rows := {}   # row -> {cell: atlas coords}
	var names: Array = []
	for y in rows.size():
		var name_row: Array = []
		for ch in String(rows[y]):
			name_row.append(String(legend[ch]))
		names.append(name_row)
	var atlas: Texture2D = (layer.tile_set.get_source(OverworldTiles.SOURCE_ID) as TileSetAtlasSource).texture
	depth = DepthView.new()
	depth.name = "Depth"
	depth.scale = layer.scale
	var cells := {}
	for tile_name in ["grass", "wall", "roof_red", "roof_blue"]:
		cells[tile_name] = OverworldTiles.coords_at(tile_name, Vector2i(0, 0))
	depth.setup(names, atlas, cells, theme)
	for y in rows.size():
		var row := String(rows[y])
		for x in row.length():
			var cell := Vector2i(x, y)
			var tile_name: String = legend[row[x]]
			var below: String = legend[String(rows[y + 1])[x]] if y + 1 < rows.size() else ""
			if tree_tex != null and tile_name == "tree":
				# A forest of separate trees (drawn by `forest`): plain ground under the ones on its sides, dark
				# forest floor inside.
				below = "" if _all_trees_around(cell) else "grass"
			layer.set_cell(cell, OverworldTiles.SOURCE_ID, OverworldTiles.coords_at(tile_name, cell, below))
			var over := OverworldTiles.over_at(tile_name, cell)
			if over.x >= 0:
				over_rows.get_or_add(y, {})[cell] = over
	for y: int in over_rows:
		# Above a character standing in this row (their legs vanish into the cables), below the next row's.
		var o := TileMapLayer.new()
		o.name = "Over%d" % y
		o.tile_set = layer.tile_set
		o.scale = layer.scale
		o.z_index = CharacterSprites.depth(y) + 1
		for cell: Vector2i in over_rows[y]:
			o.set_cell(cell, OverworldTiles.SOURCE_ID, over_rows[y][cell])
		add_child(o)
		overs.append(o)
		var edges := DepthView.new()  # the grass over the pile's edges stays in front of the cables
		edges.name = "Edges%d" % y
		edges.scale = layer.scale
		edges.z_index = o.z_index
		edges.set_rects(depth.edges_for_row(y), atlas)
		add_child(edges)
		overs.append(edges)
	add_child(depth)
	forest = null
	if tree_tex != null:
		forest = ForestView.new()
		forest.name = "Forest"
		forest.setup(tree_tex, _tree_spots())
		add_child(forest)
	return true


func _is_tree(cell: Vector2i) -> bool:
	if not is_inside(cell):
		return true  # the forest carries on past the map's edge
	var row := String(map_data["rows"][cell.y])
	return String(map_data["legend"][row[cell.x]]) == "tree"


func _all_trees_around(cell: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if not _is_tree(cell + d):
			return false
	return true


## Where the forest's trees stand (top-left, in map pixels), back to front: one per tree cell, and one more
## between every 2x2 block of tree cells, so a forest is packed with separate trees and no tile edges show.
func _tree_spots() -> Array[Vector3]:
	var spots: Array[Vector3] = []   # x, y, mirrored (0/1)
	for y in size_cells.y:
		for x in size_cells.x:
			var cell := Vector2i(x, y)
			if not _is_tree(cell):
				continue
			var h := absi((x * 73856093) ^ (y * 19349663))
			spots.append(Vector3(x * TILE + (h % 3) - 1, y * TILE, h % 2))
			if _is_tree(cell + Vector2i(1, 0)) and _is_tree(cell + Vector2i(0, 1)) and _is_tree(cell + Vector2i(1, 1)) \
					and y + 1 < size_cells.y and x + 1 < size_cells.x:
				spots.append(Vector3(x * TILE + TILE / 2, y * TILE + TILE / 2, (h / 7) % 2))
	spots.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	return spots


func pixel_size() -> Vector2i:
	return size_cells * TILE


func is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size_cells.x and cell.y < size_cells.y


## {"name", "collision", "behavior"} for a cell. Outside the map counts as a wall.
func tile_info(cell: Vector2i) -> Dictionary:
	if not is_inside(cell):
		return {"name": "", "collision": true, "behavior": "none"}
	var data := layer.get_cell_tile_data(cell)
	if data == null:
		return {"name": "", "collision": true, "behavior": "none"}
	return {"name": data.get_custom_data("name"), "collision": data.get_custom_data("collision"),
		"behavior": data.get_custom_data("behavior")}


## Can something step onto this cell normally? Ledges only work downward (handled by the mover).
func is_walkable(cell: Vector2i) -> bool:
	var info := tile_info(cell)
	if info["collision"] or occupied.has(cell):
		return false
	return not info["behavior"] in ["water", "counter", "ledge_down"]


func spawn(spawn_name: String = "default") -> Dictionary:
	var spawns: Dictionary = map_data.get("spawns", {})
	var sp: Dictionary = spawns.get(spawn_name, spawns.get("default", {"x": 0, "y": 0, "facing": "down"}))
	return {"cell": Vector2i(int(sp["x"]), int(sp["y"])), "facing": FACING_VECTORS.get(sp.get("facing", "down"), Vector2i.DOWN)}
