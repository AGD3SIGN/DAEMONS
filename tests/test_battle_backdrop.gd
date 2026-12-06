extends GutTest
## Painted battle backgrounds per area (2026-12-05, Brandon: "make each battle scene different based on
## route/environment/department"). Art: docs/art-prompts/11-battle-backgrounds.md, imported by
## tools/art_import/import_battle_bg.py into assets/battle_bg/.

const DIR := "res://assets/battle_bg/"


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	GameState.reset()


func _arena(layout := BattleLayout.wide()) -> BattleArena:
	var arena := BattleArena.new()
	arena.layout = layout
	arena.size = layout.frame
	arena.view_rect = Rect2(Vector2.ZERO, layout.frame)
	add_child_autofree(arena)
	return arena


## Every background in assets/battle_bg belongs to a real map and comes with its two pads.
func test_every_background_is_a_real_area_with_both_pads() -> void:
	var found := 0
	for file in DirAccess.get_files_at(DIR):
		if not file.ends_with(".png") or file.contains("_pad_"):
			continue
		found += 1
		var id := file.get_basename()
		var map_id := id.trim_suffix("_err")
		assert_true(map_id in DataRegistry.map_ids(), "%s is named after a map" % file)
		assert_true(ResourceLoader.exists(DIR + id + "_pad_foe.png"), "%s has its enemy pad" % id)
		assert_true(ResourceLoader.exists(DIR + id + "_pad_player.png"), "%s has its player pad" % id)
		var tex: Texture2D = load(DIR + file)
		assert_eq(tex.get_size(), Vector2(320, 214), "%s is 320x214 (drawn at 3x)" % file)
	assert_gte(found, 1, "Route 1 has one")


func test_route_1_shows_its_painting_and_other_areas_keep_the_server_floor() -> void:
	var arena := _arena()
	assert_true(arena.set_backdrop("route_1"))
	assert_true(arena.has_backdrop())
	assert_eq(arena.backdrop_rect(), Rect2(0, 0, 960, 642), "3x, lined up with the frame")
	assert_false(arena.set_backdrop("no_such_area"), "no art: the drawn arena")
	assert_false(arena.has_backdrop())
	assert_false(arena.set_backdrop(""))
	assert_true(arena.set_backdrop("route_1", true), "no _err version yet: the normal one")


func test_pads_sit_on_the_pad_spots_and_slide_in_from_the_sides() -> void:
	var arena := _arena()
	arena.set_backdrop("route_1")
	var foe := arena.pad_rect(true)
	var mine := arena.pad_rect(false)
	assert_almost_eq(foe.get_center().x, arena.layout.wild_pad.get_center().x, 2.0, "under the foe")
	assert_almost_eq(mine.get_center().x, arena.layout.host_pad.get_center().x, 2.0, "under you")
	assert_eq(foe.size, Vector2(107, 30) * 3.0, "same 3x pixels as the scene")
	assert_lt(absf(foe.get_center().y - arena.layout.wild_pad.get_center().y), 12.0)
	arena.pad_in = 0.0
	assert_gt(arena.pad_rect(true).position.x, foe.position.x + 500.0, "the foe's pad starts off to the right")
	assert_lt(arena.pad_rect(false).position.x, mine.position.x - 500.0, "yours starts off to the left")


func test_phone_layout_lines_the_scene_up_with_its_horizon() -> void:
	var arena := _arena(BattleLayout.tall())
	arena.set_backdrop("route_1")
	var r := arena.backdrop_rect()
	assert_eq(r.position, Vector2(-160, 236 - 300), "centered across, same horizon")
	assert_almost_eq(arena.pad_rect(true).size.x, arena.layout.wild_pad.size.x * 1.1, 0.5, "pads fit the smaller spots")


func test_overworld_battles_name_their_area() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/overworld/overworld.gd")
	assert_string_contains(source, "config[\"backdrop\"] = map.map_id")


func test_a_route_1_battle_plays_with_its_background() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var team: Array[DaemonInstance] = [DaemonInstance.create("chipmunk", 12, rng, 1)]
	var scene: BattleScene = load(BattleScene.SCENE).instantiate()
	scene.setup({"auto": true, "time_scale": 0.0, "seed": 11, "foe": [["dustbunny", 5]], "player_stack": team,
		"items": {}, "backdrop": "route_1"})
	add_child_autofree(scene)
	await wait_for_signal(scene.finished, 30.0)
	assert_true(scene.arena.has_backdrop())
	assert_eq(scene.arena.pad_in, 1.0, "pads in place")
	assert_eq(scene.arena.zone_name(), "ROUTE 1: CABLE RUN", "the zone tag names the area")
	assert_ne(scene.result.get("outcome", ""), "")


## 2026-12-05 (Brandon: on a wide window "the walls look blurred and not blended in the whole view"): the scene's
## edge columns used to be stretched out to the sides. Now the scene itself grows to fill the width, its horizon
## staying where the pads stand.
func test_a_wide_view_is_filled_by_the_scene_itself() -> void:
	var arena := _arena()
	arena.set_backdrop("route_1")
	assert_eq(arena.backdrop_rect().size, Vector2(960, 642), "3x on a view the size of the frame")
	arena.view_rect = Rect2(-189, 0, 1338, 640)  # a 2000x957 window
	var r := arena.backdrop_rect()
	assert_lte(r.position.x, -189.0, "reaches the left edge")
	assert_gte(r.end.x, 1149.0, "and the right")
	var k := r.size.x / 320.0
	assert_almost_eq(r.position.y + 100.0 * k, arena.layout.horizon, 1.0, "the painted horizon stays on the layout's")
