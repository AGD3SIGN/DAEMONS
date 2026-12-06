extends GutTest
## The hx_ story scenes (docs/story-agent-prompt.md) are written once and played by map events, directly or through
## {"cmd": "include"} (2026-12-05). Every one plays somewhere, or waits here for its area or because a built scene
## already covers the beat.

const WAITING := {
	# Areas that aren't built yet.
	"hx_a3_route_3": "Route 3", "hx_a4_route_4": "Route 4", "hx_a5_cert5": "Data/Analytics Dept",
	"hx_a6_cert7": "Mobile Dept", "hx_a6_cert8": "AI Lab", "hx_a7_final_route": "final route",
	"hx_a7_csuite": "HQ Tower", "hx_a7_board": "HQ Tower", "hx_a7_free_sudofox": "HQ Tower",
	"hx_a7_restore": "HQ Tower", "hx_a7_patch_forge": "HQ Tower", "hx_a7_epilogue": "HQ Tower",
	# Beats a built scene already plays (keep one; these are the alternates).
	"hx_a1_onboarding_tickets": "HR's onboarding email (act1_phone)", "hx_a1_ticket_printer": "mom_printer",
	"hx_a1_ticket_router": "patch_router", "hx_a2_port_443_traffic": "port443_breach",
	"hx_a2_demo_teaser": "demo_teaser_scene", "hx_a5_forge": "hexforge_arrival",
}

var world: Overworld


func _used_dialogues() -> Dictionary:
	var used := {}
	for map_id in DataRegistry.map_ids():
		for e: Dictionary in DataRegistry.get_map(map_id).get("events", []):
			if e.has("dialogue"):
				used[e["dialogue"]] = true
	for id: String in DataRegistry.dialogues:
		_includes(DataRegistry.dialogues[id], used)
	return used


func _includes(steps: Array, used: Dictionary) -> void:
	for step: Dictionary in steps:
		if step.get("cmd", "") == "include":
			used[step["dialogue"]] = true
		for branch in ["yes", "no", "then", "else", "cancel"]:
			_includes(step.get(branch, []), used)


func test_every_story_scene_plays_or_waits_for_a_reason() -> void:
	var used := _used_dialogues()
	for id: String in DataRegistry.dialogues:
		if not id.begins_with("hx_"):
			continue
		if WAITING.has(id):
			assert_false(used.has(id), "%s is wired now; take it off the waiting list" % id)
		else:
			assert_true(used.has(id), "%s plays somewhere" % id)


func test_the_sysadmin_is_never_on_screen() -> void:
	for map_id in DataRegistry.map_ids():
		for e: Dictionary in DataRegistry.get_map(map_id).get("events", []):
			assert_false(String(e.get("id", "")).begins_with("cron"), "%s: no on-screen sysadmin (GDD §4)" % map_id)


func _open(map_id: String) -> void:
	SceneRouter.params = {"map": map_id, "spawn": "default"}
	world = load(Overworld.SCENE).instantiate()
	world.allow_scene_change = false
	world.auto_advance_text = true
	world.auto_choice = true
	add_child_autofree(world)
	world.set_time_scale(0.0)
	await wait_process_frames(2)


func _logged(part: String) -> bool:
	for line in world.dialogue_log:
		if part in line:
			return true
	return false


func test_an_included_scene_plays_inside_the_built_one() -> void:
	GameState.reset()
	GameState.flags["intro_done"] = true
	GameState.flags["got_starter"] = true
	GameState.flags["kevin_left_help_desk"] = true
	await _open("help_desk")
	world.player.setup(world.map, Vector2i(1, 7), Vector2i.UP)
	await world.interact()
	assert_true(_logged("Initials in the corner: W.T."), "tape_label_1 plays hx_a1_first_tape_label")
	assert_true(GameState.flags.get("found_tape_label_1", false), "and still sets its flag")


func after_each() -> void:
	SceneRouter.params = {}
	GameState.reset()
