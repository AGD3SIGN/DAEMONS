class_name OverworldTiles
extends RefCounted
## Builds an overworld TileSet from a tileset PNG + data/tiles.json. Each tile carries custom
## data ("name", "collision", "behavior") that movement reads; no per-tile scripts.
##
## Every area has its own tileset (2026-12-05): assets/tiles/<theme>.png, named by "tileset" in the map file and
## drawn by tools/tiles/build_tilesets.py to match the area's battle background. They all share one layout, so
## data/tiles.json stays the same for every theme. A tile's "variants" are other atlas cells with the same name,
## collision and behavior; MapView scatters them so big areas don't look stamped.

const TILE_SIZE := 16
## Atlas tiles are 32x32 texture pixels (2026-12-05: painted sheets keep their detail), drawn into the 16-pixel
## world grid at half scale by MapView. The grid, movement and collision still count in 16-pixel cells.
const ART_SIZE := 32
const DEFAULT_THEME := "default"
const SOURCE_ID := 0

static var _tile_sets: Dictionary = {}   # theme -> TileSet
static var _coords_by_name: Dictionary = {}
static var _variants_by_name: Dictionary = {}
static var _edge_by_name: Dictionary = {}
static var _pattern_by_name: Dictionary = {}
static var _over_by_name: Dictionary = {}


static func texture_path(theme: String) -> String:
	return "res://assets/tiles/%s.png" % theme


static func tile_set(theme: String = DEFAULT_THEME) -> TileSet:
	if not ResourceLoader.exists(texture_path(theme)):
		theme = DEFAULT_THEME
	if _tile_sets.has(theme):
		return _tile_sets[theme]
	var ts := TileSet.new()
	ts.tile_size = Vector2i(ART_SIZE, ART_SIZE)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "name")
	ts.set_custom_data_layer_type(0, TYPE_STRING)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(1, "collision")
	ts.set_custom_data_layer_type(1, TYPE_BOOL)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(2, "behavior")
	ts.set_custom_data_layer_type(2, TYPE_STRING)

	var source := TileSetAtlasSource.new()
	source.texture = load(texture_path(theme))
	source.texture_region_size = Vector2i(ART_SIZE, ART_SIZE)
	ts.add_source(source, SOURCE_ID)
	_coords_by_name = {}
	_variants_by_name = {}
	_edge_by_name = {}
	_pattern_by_name = {}
	_over_by_name = {}
	for tile_name: String in DataRegistry.tiles:
		var t: Dictionary = DataRegistry.tiles[tile_name]
		var cells: Array[Vector2i] = [Vector2i(int(t["atlas"][0]), int(t["atlas"][1]))]
		for v: Array in t.get("variants", []):
			cells.append(Vector2i(int(v[0]), int(v[1])))
		var edge := Vector2i(-1, -1)
		if t.has("edge"):
			edge = Vector2i(int(t["edge"][0]), int(t["edge"][1]))
			_edge_by_name[tile_name] = edge
		var extra: Array[Vector2i] = []
		if edge.x >= 0:
			extra.append(edge)
		for key in ["pattern", "over"]:
			if t.has(key):
				var list: Array[Vector2i] = []
				for v: Array in t[key]:
					list.append(Vector2i(int(v[0]), int(v[1])))
				extra.append_array(list)
				(_pattern_by_name if key == "pattern" else _over_by_name)[tile_name] = list
		for coords in cells + extra:
			source.create_tile(coords)
			var data := source.get_tile_data(coords, 0)
			data.set_custom_data("name", tile_name)
			data.set_custom_data("collision", bool(t["collision"]))
			data.set_custom_data("behavior", String(t["behavior"]))
		_coords_by_name[tile_name] = cells[0]
		_variants_by_name[tile_name] = cells
	_tile_sets[theme] = ts
	return ts


## The cell drawn above a character standing on `tile_name` at `cell` (their legs vanish into it), or (-1, -1).
static func over_at(tile_name: String, cell: Vector2i) -> Vector2i:
	tile_set()
	if not _over_by_name.has(tile_name):
		return Vector2i(-1, -1)
	return _over_by_name[tile_name][_parity(cell)]


static func _parity(cell: Vector2i) -> int:
	return posmod(cell.x, 2) + 2 * posmod(cell.y, 2)


## A forest's separate-tree art (tools/tiles/nature.py): assets/tiles/<theme>_tree.png, or null if the theme's
## "tree" isn't a tree (a wall, a cliff).
static func tree_texture(theme: String) -> Texture2D:
	var path := "res://assets/tiles/%s_tree.png" % theme
	return load(path) if ResourceLoader.exists(path) else null


static func coords_of(tile_name: String) -> Vector2i:
	tile_set()
	return _coords_by_name.get(tile_name, Vector2i(-1, -1))


## The atlas cell to draw `tile_name` with at `cell`: its "edge" (front face: a wall's face, a tree's trunk) when
## the tile below is something else, otherwise the base look about half the time and one of its variants the
## rest. Fixed per cell, so a map always looks the same.
static func coords_at(tile_name: String, cell: Vector2i, below: String = "") -> Vector2i:
	tile_set()
	if _edge_by_name.has(tile_name) and below != "" and below != tile_name:
		return _edge_by_name[tile_name]
	if _pattern_by_name.has(tile_name):  # a 2x2 pattern that wraps, so no tile edges show
		return _pattern_by_name[tile_name][_parity(cell)]
	var cells: Array = _variants_by_name.get(tile_name, [])
	if cells.size() <= 1:
		return coords_of(tile_name)
	var h := absi((cell.x * 73856093) ^ (cell.y * 19349663)) % 100
	if h < 50:
		return cells[0]
	return cells[1 + h % (cells.size() - 1)]
