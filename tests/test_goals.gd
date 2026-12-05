extends GutTest
## Story goals and phone messages (2026-12-05, Brandon: "if I was to leave the building where I get my first
## Forgeling, a text comes across my phone or email that pings the player if they drift from the assignment").

var world: Overworld


func before_each() -> void:
	GameState.reset()
	SceneRouter.params = {}


func after_each() -> void:
	SceneRouter.params = {}
	GameState.reset()


func _open(map_id: String, picks: Array = []) -> void:
	SceneRouter.params = {"map": map_id}
	world = load(Overworld.SCENE).instantiate()
	world.allow_scene_change = false
	world.auto_advance_text = true
	world.auto_choice = true
	world.auto_picks = picks
	add_child_autofree(world)
	world.set_time_scale(0.0)
	await wait_until(func() -> bool: return world.is_idle(), 10.0)


func _logged(part: String) -> bool:
	return world.dialogue_log.any(func(l: String) -> bool: return part in l)


func test_every_goal_points_at_real_maps() -> void:
	assert_gte(DataRegistry.goals.size(), 3)
	for g: Dictionary in DataRegistry.goals:
		for key in ["maps", "wait_in"]:
			for map_id: String in g.get(key, []):
				assert_true(map_id in DataRegistry.map_ids(), "%s: %s '%s' is a map" % [g["id"], key, map_id])


func test_no_goals_until_the_story_starts() -> void:
	assert_eq(Goals.collect("onboarding_town"), "")
	assert_eq(Goals.on_step("player_house"), "")
	GameState.flags["intro_done"] = true
	assert_eq(Goals.collect("player_house"), "goal_a1_report_in", "Marge texts after you wake up")
	assert_eq(Goals.collect("player_house"), "", "once")
	assert_eq(Goals.reminder(), "Get to the Help Desk (blue roof, south of the big road).")


func test_wandering_off_the_assignment_gets_a_nudge_then_another() -> void:
	GameState.flags["intro_done"] = true
	Goals.collect("player_house")
	for i in 100:
		assert_eq(Goals.on_step("onboarding_town"), "", "on track: town and the Help Desk")
	var sent: Array[String] = []
	for i in 300:
		var n := Goals.on_step("kevin_house")
		if not n.is_empty():
			sent.append(n)
	assert_eq(sent, ["goal_a1_report_in_nudge_1", "goal_a1_report_in_nudge_2", "goal_a1_report_in_nudge_3"])
	assert_eq(int(GameState.counters["goal_drift_a1_report_in"]), 300)


func test_hr_emails_you_as_you_step_out_of_the_help_desk() -> void:
	for flag in ["intro_done", "got_starter", "kevin_rival_1_done", "kevin_left_help_desk", "goal_a1_report_in"]:
		GameState.flags[flag] = true
	assert_eq(Goals.collect("help_desk"), "", "not inside the building")
	await _open("onboarding_town", [0])  # TRAIN ME
	assert_true(_logged("New email from HR"), "the email buzzes in")
	for id in ["onb_battle", "onb_catch", "onb_items"]:
		assert_eq(GameState.tickets.get(id), "open", "%s is in the queue" % id)
	assert_eq(GameState.bag.get("coffee", 0), 1, "the Coffee voucher")
	assert_eq(GameState.messages.size(), 1)
	assert_eq(GameState.messages[0]["from"], "HR")
	assert_false(_logged("Patch Town, north up Route 1"), "the real assignment waits for the training")


func test_waiving_training_brings_marges_assignment_right_away() -> void:
	for flag in ["intro_done", "got_starter", "kevin_rival_1_done", "kevin_left_help_desk", "goal_a1_report_in"]:
		GameState.flags[flag] = true
	await _open("onboarding_town", [1])  # SKIP IT
	assert_eq(GameState.tickets.get("onb_battle"), "skipped")
	assert_true(_logged("Your first real assignment"), "Marge texts the assignment")
	assert_true(GameState.flags.get("goal_a1_onboarding_done", false))
	assert_true(GameState.flags.get("goal_a1_patch_town", false))
	assert_eq(GameState.messages.size(), 2, "HR's email and Marge's text")
	assert_string_contains(Goals.reminder(), "Patch Town")


func test_messages_are_saved() -> void:
	GameState.messages.append({"from": "Marge", "kind": "text", "subject": "", "lines": ["Hi"]})
	var d := GameState.to_dict()
	GameState.reset()
	assert_eq(GameState.messages.size(), 0)
	GameState.from_dict(d)
	assert_eq(GameState.messages.size(), 1)
	assert_eq(GameState.messages[0]["lines"], ["Hi"])


func test_phone_lists_messages_newest_first() -> void:
	GameState.messages.append({"from": "Marge", "kind": "text", "subject": "", "lines": ["Morning!"]})
	GameState.messages.append({"from": "HR", "kind": "email", "subject": "Welcome aboard!", "lines": ["Hi"]})
	var rows := FieldMenus.message_rows()
	assert_eq(rows[0], "EML HR: Welcome aboard!")
	assert_eq(rows[1], "TXT Marge: Morning!")
	assert_eq(FieldMenus.message_lines(GameState.messages[1])[0], "Email from HR: \"Welcome aboard!\"")
