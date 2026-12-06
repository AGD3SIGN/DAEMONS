extends GutTest
## Area tilesets (2026-12-05, Brandon: "have the environment be a little more detailed as you walk around just so it
## fits the same feel as the battle backgrounds"). Drawn by tools/tiles/build_tilesets.py into assets/tiles/.


func test_every_map_with_a_battle_background_has_its_own_tileset() -> void:
	for file in DirAccess.get_files_at("res://assets/battle_bg/"):
		if not file.ends_with(".png") or file.contains("_pad_"):
			continue
		var map_id := file.get_basename().trim_suffix("_err")
		var theme := String(DataRegistry.get_map(map_id).get("tileset", ""))
		assert_ne(theme, "", "%s has a tileset" % map_id)
		assert_ne(theme, OverworldTiles.DEFAULT_THEME, "%s isn't on the default look" % map_id)


func test_tilesets_share_one_layout() -> void:
	var themes := {}
	for id in DataRegistry.map_ids():
		themes[String(DataRegistry.get_map(id).get("tileset", OverworldTiles.DEFAULT_THEME))] = true
	for theme: String in themes:
		var tex: Texture2D = load(OverworldTiles.texture_path(theme))
		assert_not_null(tex, theme)
		if tex:
			assert_eq(tex.get_size(), Vector2(256, 256), "%s is the 8x8 atlas of 32x32 tiles" % theme)


func test_variants_and_edges_walk_like_the_tile_they_dress_up() -> void:
	var ts := OverworldTiles.tile_set("cable_run")
	var source: TileSetAtlasSource = ts.get_source(OverworldTiles.SOURCE_ID)
	for tile_name: String in DataRegistry.tiles:
		var t: Dictionary = DataRegistry.tiles[tile_name]
		var looks: Array = t.get("variants", []).duplicate()
		if t.has("edge"):
			looks.append(t["edge"])
		for v: Array in looks:
			var data := source.get_tile_data(Vector2i(int(v[0]), int(v[1])), 0)
			assert_eq(data.get_custom_data("name"), tile_name)
			assert_eq(data.get_custom_data("collision"), bool(t["collision"]))
			assert_eq(data.get_custom_data("behavior"), String(t["behavior"]))


func test_a_wall_shows_its_face_only_where_the_wall_ends() -> void:
	var edge := Vector2i(DataRegistry.tiles["tree"]["edge"][0], DataRegistry.tiles["tree"]["edge"][1])
	assert_eq(OverworldTiles.coords_at("tree", Vector2i(3, 3), "grass"), edge, "front row: the face")
	assert_ne(OverworldTiles.coords_at("tree", Vector2i(3, 3), "tree"), edge, "behind it: the top")
	assert_ne(OverworldTiles.coords_at("tree", Vector2i(3, 3), ""), edge, "the map's bottom edge: the top")


func test_ground_is_scattered_but_the_same_every_time() -> void:
	var seen := {}
	for x in 20:
		seen[OverworldTiles.coords_at("grass", Vector2i(x, 7))] = true
	assert_gt(seen.size(), 1, "big areas aren't one stamp")
	assert_eq(OverworldTiles.coords_at("grass", Vector2i(5, 9)), OverworldTiles.coords_at("grass", Vector2i(5, 9)))


func test_route_1_draws_with_its_own_tiles() -> void:
	var view := MapView.new()
	add_child_autofree(view)
	assert_true(view.load_map("route_1"))
	var source: TileSetAtlasSource = view.layer.tile_set.get_source(OverworldTiles.SOURCE_ID)
	assert_eq(source.texture.resource_path, "res://assets/tiles/cable_run.png")
	assert_true(view.is_walkable(Vector2i(10, 5)), "the walkway is still walkable")
	assert_false(view.is_walkable(Vector2i(0, 5)), "the corridor wall still blocks")
	var cell_px := view.layer.to_global(view.layer.map_to_local(Vector2i(3, 2))) - view.global_position
	assert_eq(cell_px, Vector2(3.5, 2.5) * OverworldTiles.TILE_SIZE, "32x32 tiles land on the 16-pixel grid")


## Painted sheets (docs/art-prompts/12-tile-sheets.md) are read in the order tools/tiles/sheet_slots.json lists.
func test_every_area_tileset_has_a_painted_sheet_slot_list() -> void:
	var slots: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tools/tiles/sheet_slots.json"))
	for id in DataRegistry.map_ids():
		var theme := String(DataRegistry.get_map(id).get("tileset", OverworldTiles.DEFAULT_THEME))
		if theme == OverworldTiles.DEFAULT_THEME:
			continue
		assert_true(slots.has(theme), "%s has a slot list" % theme)
		var list: Array = slots.get(theme, [])
		assert_lte(list.size(), 30, "%s fits the 6x5 sheet" % theme)
		var m: Dictionary = DataRegistry.get_map(id)
		var used := {}
		for row: String in m["rows"]:
			for ch in row:
				used[m["legend"][ch]] = true
		for tile_name: String in used:
			assert_true(tile_name in list, "%s's sheet asks for %s (used by %s)" % [theme, tile_name, id])
