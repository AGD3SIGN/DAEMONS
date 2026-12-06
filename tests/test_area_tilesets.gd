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


## 2026-12-05 (Brandon: "The tree borders need to look like the trees that are actually separated"): towns draw
## their forests as separate painted trees (tools/tiles/nature.py) over a dark floor, with plain ground under the
## trees along every side.
func test_town_forests_are_separate_trees() -> void:
	var view := MapView.new()
	add_child_autofree(view)
	assert_true(view.load_map("onboarding_town"))
	assert_not_null(view.forest, "the town has a forest")
	assert_gt(view.forest.tree_count(), 200, "one tree per tree cell, plus more between them")
	var edge := Vector2i(DataRegistry.tiles["tree"]["edge"][0], DataRegistry.tiles["tree"]["edge"][1])
	assert_eq(view.layer.get_cell_atlas_coords(Vector2i(1, 5)), edge, "beside the grass: ground under the tree")
	assert_ne(view.layer.get_cell_atlas_coords(Vector2i(0, 0)), edge, "deep in the forest: forest floor")
	assert_false(view.is_walkable(Vector2i(1, 5)), "trees still block")
	var route := MapView.new()
	add_child_autofree(route)
	route.load_map("route_1")
	assert_null(route.forest, "Route 1's 'trees' are corridor walls")


## Cable tangles: a 2x2 pattern so no tile edges show, and "over" cells drawn just above characters standing in
## them (Brandon: "it should look like I'm submerged in a pile of cables").
func test_standing_in_cables_hides_your_legs() -> void:
	var view := MapView.new()
	add_child_autofree(view)
	view.load_map("onboarding_town")
	var a := view.layer.get_cell_atlas_coords(Vector2i(2, 2))
	var b := view.layer.get_cell_atlas_coords(Vector2i(3, 2))
	var c := view.layer.get_cell_atlas_coords(Vector2i(4, 2))
	assert_ne(a, b, "neighbors use different parts of the pattern")
	assert_eq(a, c, "and it repeats every 2 cells")
	var over: TileMapLayer = view.get_node("Over2")
	assert_eq(over.z_index, CharacterSprites.depth(2) + 1, "above someone standing in row 2")
	assert_lt(over.z_index, CharacterSprites.depth(3), "below someone in the row in front")
	assert_ne(over.get_cell_source_id(Vector2i(3, 2)), -1, "the tangle has an over cell")
	assert_eq(over.get_cell_source_id(Vector2i(10, 2)), -1, "grass doesn't")


## 2026-12-05 (Brandon: "give me the seamless prompts for the grass and water tiles"): Port City and DevOps Heights
## have repainted ground (art_src/tiles/<theme>_seamless.png). Where any two variants meet, the color step across
## the join is no bigger than the steps inside the tiles, so no grid shows.
func test_repainted_ground_has_no_visible_joins() -> void:
	for spec: Array in [["harbor", "grass"], ["harbor", "water"], ["terraces", "grass"]]:
		var img: Image = load(OverworldTiles.texture_path(spec[0])).get_image()
		var t: Dictionary = DataRegistry.tiles[spec[1]]
		var cells: Array = [t["atlas"]] + t.get("variants", [])
		var a := OverworldTiles.ART_SIZE
		var steps := {}
		for c1: Array in cells:
			for c2: Array in cells:
				for y in a:
					for x in a:  # x = a - 1 is the join between c1's right edge and c2's left edge
						var p := img.get_pixel(int(c1[0]) * a + x, int(c1[1]) * a + y)
						var q := img.get_pixel(int(c1[0]) * a + x + 1, int(c1[1]) * a + y) if x < a - 1 \
								else img.get_pixel(int(c2[0]) * a, int(c2[1]) * a + y)
						steps[x] = float(steps.get(x, 0.0)) + absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)
		var inside := 0.0
		for x in a - 1:
			inside = maxf(inside, steps[x])
		assert_lte(steps[a - 1], inside, "%s %s: the join is no sharper than the texture" % spec)


## 2026-12-05 (Brandon: "Everything needs to have depth and looks blended in with the environment"): DepthView
## shades houses, shores and cable tangles from tile names alone.
func test_houses_shores_and_tangles_have_depth() -> void:
	var view := MapView.new()
	add_child_autofree(view)
	view.load_map("onboarding_town")
	var d := view.depth
	assert_not_null(d)
	assert_gt(d.shading_at(Vector2i(5, 5)), 0, "the roof's corner has a ridge and outline")
	assert_gt(d.shading_at(Vector2i(6, 7)), 0, "the wall under the eave is shaded")
	assert_gt(d.shading_at(Vector2i(10, 7)), 0, "the building throws a shadow to its right")
	assert_gt(d.shading_at(Vector2i(6, 8)), 0, "and below it")
	assert_gt(d.shading_at(Vector2i(5, 16)), 0, "the pond's top shore has a bank and its shadow")
	assert_eq(d.shading_at(Vector2i(14, 12)), 0, "path with path all around is left alone")
	var route := MapView.new()
	add_child_autofree(route)
	route.load_map("route_1")  # indoors (a service corridor): its hot zones are still cable tangles
	var tangle := Vector2i(-1, -1)
	for y in route.size_cells.y:
		for x in route.size_cells.x:
			if tangle.x < 0 and route.tile_info(Vector2i(x, y))["name"] == "cable_tangle" \
					and route.tile_info(Vector2i(x, y - 1))["name"] != "cable_tangle":
				tangle = Vector2i(x, y)
	assert_gt(route.depth.shading_at(tangle), 0, "grass grows over the top of a tangle")
	assert_true(route.has_node("Edges%d" % tangle.y), "and stays in front of the cables when someone stands in them")


## 2026-12-05 (Brandon: "keep the IT related equipment inside the buildings and then on the outside, have like the
## 'tall grass'"): outdoor hot zones are tall grass, and outdoor props are nature, drawn by tools/tiles/nature.py.
func test_outdoors_is_tall_grass_and_nature() -> void:
	var view := MapView.new()
	add_child_autofree(view)
	view.load_map("onboarding_town")
	assert_eq(view.tile_info(Vector2i(3, 2))["behavior"], "hot_zone", "still where wild Forgelings are")
	assert_eq(view.depth.shading_at(Vector2i(2, 2)), 0, "tall grass keeps its own edge")
	var over: TileMapLayer = view.get_node("Over2")
	assert_ne(over.get_cell_source_id(Vector2i(3, 2)), -1, "blades in front of someone standing in it")
	var nature_src := FileAccess.get_file_as_string("res://tools/tiles/nature.py")
	for theme: String in DepthView.OUTDOOR:
		assert_true(nature_src.contains('"%s"' % theme), "%s is outdoors in nature.py too" % theme)
	var img: Image = load(OverworldTiles.texture_path("town")).get_image()
	var at: Array = DataRegistry.tiles["prop_a"]["atlas"]
	var c := img.get_pixel(int(at[0]) * 32 + 16, int(at[1]) * 32 + 16)
	assert_gt(c.g, maxf(c.r, c.b), "the town's first prop is a green bush, not IT gear")


## The painted rows at a roof tile's top and bottom (outline, eave) are gone, so tall roofs don't show bands.
func test_roofs_stack_without_bands() -> void:
	for theme in ["harbor", "terraces", "town"]:
		var img: Image = load(OverworldTiles.texture_path(theme)).get_image()
		var at: Array = DataRegistry.tiles["roof_blue"]["atlas"]
		var a := OverworldTiles.ART_SIZE
		var lum := func(y: int) -> float:
			var s := 0.0
			for x in a:
				s += img.get_pixel(int(at[0]) * a + x, int(at[1]) * a + y).get_luminance()
			return s / a
		var mid := 0.0
		for y in range(8, 24):
			mid += lum.call(y) / 16.0
		assert_gt(lum.call(a - 1), mid * 0.8, "%s: no dark eave painted into the bottom row" % theme)
		assert_gt(lum.call(0), mid * 0.8, "%s: no dark outline painted into the top row" % theme)
