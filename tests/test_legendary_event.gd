extends GutTest
## Legendaries waiting on the map (2026-12-04): Pyrewall back at Port 443 after the game, drawn from
## art_src/forgelings/00-Pyrewall/pyrewall_overworld.png (idle, idle, wings opening).
## The Pyrewall arc (2026-12-05): watch-only on the Port 443 pier in Act 2, gone once corruption is revealed,
## ERR::PYREWALL wired into the Hexforge (Act 5, a story fight you can't catch), pulled away through Port 443,
## restored in Act 7, then catchable at Port 443 after the game with a ticket pointing the way.

var world: Overworld


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	SceneRouter.params = {}
	GameState.reset()


func _open(map_id: String, spawn: String = "default") -> void:
	SceneRouter.params = {"map": map_id, "spawn": spawn}
	world = load(Overworld.SCENE).instantiate()
	add_child_autofree(world)
	world.allow_scene_change = false
	world.auto_advance_text = true
	world.auto_choice = true
	world.set_time_scale(0.0)


func _pyrewall(flag: String = "pyrewall_settled") -> LegendaryEvent:
	for e in world.events:
		if e is LegendaryEvent and e.species_id == "pyrewall" and e.flag == flag:
			return e
	return null


func test_pyrewall_waits_for_the_post_game() -> void:
	_open("port_city")
	var p := _pyrewall()
	assert_not_null(p, "on the Port 443 pier")
	assert_false(p.visible, "not before the post-game")
	assert_ne(world.map.occupied.get(p.cell), p, "and not solid")
	assert_false(p.can_interact())


func test_pyrewall_idles_then_spreads_its_wings_and_battles() -> void:
	GameState.flags["corruption_revealed"] = true
	GameState.flags["postgame"] = true
	_open("port_city")
	var p := _pyrewall()
	assert_true(p.visible)
	assert_eq(world.map.occupied.get(p.cell), p, "solid")
	assert_eq(p.sprite.hframes, 4, "idle, idle, wings half open, wings open")
	p._process(0.0)
	assert_eq(p.sprite.frame, 0)
	p._process(LegendaryEvent.IDLE_FRAME_TIME)
	assert_eq(p.sprite.frame, 1, "idles on the first two frames")
	p._process(LegendaryEvent.IDLE_FRAME_TIME)
	assert_eq(p.sprite.frame, 0)
	watch_signals(world)
	world.player.setup(world.map, p.cell + Vector2i.DOWN, Vector2i.UP)
	await world.interact()
	assert_signal_emitted(world, "battle_requested")
	var config: Dictionary = get_signal_parameters(world, "battle_requested")[0]
	assert_eq(config["foe"], [["pyrewall", 70, false]])
	assert_true(config["wild"])
	assert_eq(config["done_flag"], "pyrewall_settled")
	assert_has(world.dialogue_log, "Its wings open: two brick firewalls, every flame kept inside where it belongs. No more stutter.")


func test_once_caught_or_beaten_it_is_gone() -> void:
	GameState.flags["corruption_revealed"] = true
	GameState.flags["postgame"] = true
	GameState.flags["pyrewall_settled"] = true
	_open("port_city")
	var p := _pyrewall()
	assert_false(p.visible)
	assert_false(world.map.occupied.has(p.cell))


func test_catching_a_wild_battles_foe_sets_its_done_flag() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	GameState.add_daemon(DaemonInstance.create("chipmunk", 12, rng, 1))
	GameState.bag = {"root_key": 1}
	var scene: BattleScene = load(BattleScene.SCENE).instantiate()
	scene.setup({"foe": [["wormby", 3]], "wild": true, "done_flag": "test_legend_done", "auto": true,
		"auto_policy": "capture", "time_scale": 0.0, "seed": 3})
	add_child_autofree(scene)
	await wait_for_signal(scene.finished, 30.0)
	assert_eq(scene.result["outcome"], "caught")
	assert_true(GameState.flags.get("test_legend_done", false))


func test_overworld_art_is_a_row_of_frames() -> void:
	var tex: Texture2D = load(LegendaryEvent.sprite_path("pyrewall_overworld"))
	assert_eq(tex.get_height(), LegendaryEvent.FRAME_SIZE.y)
	assert_eq(tex.get_width(), LegendaryEvent.FRAME_SIZE.x * 4)
	var img := tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var colors := {}
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a > 0.5:
				colors[c.to_html()] = true
	assert_lte(colors.size(), 16, "16 colors at most, like the battle sheets")


func test_validator_checks_legendaries() -> void:
	var v := DataValidator.new()
	var parse_errors := PackedStringArray()
	v.validate(DataRegistry.read_raw(parse_errors))
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/maps/port_city.json"))
	m["events"].append({"type": "legendary", "species": "not_a_forgeling", "x": 27, "y": 2, "level": 70, "flag": "x"})
	m["events"].append({"type": "legendary", "species": "pyrewall", "x": 0, "y": 5, "level": 70, "flag": "y"})
	m["events"].append({"type": "legendary", "species": "chipmunk", "x": 27, "y": 2, "level": 5, "flag": "z"})
	var errors := Array(v.validate_map(m, "port_city"))
	assert_eq(errors.size(), 4, "unknown species + its art, solid tile, no chipmunk art: %s" % [errors])


# --- the Pyrewall arc --------------------------------------------------------------

func test_act_2_pyrewall_is_watch_only() -> void:
	_open("port_city")
	var p := _pyrewall("corruption_revealed")
	assert_not_null(p)
	assert_true(p.visible, "on the pier from the start")
	assert_false(p.battle)
	assert_eq(world.map.occupied.get(p.cell), p)
	watch_signals(world)
	world.player.setup(world.map, p.cell + Vector2i.DOWN, Vector2i.UP)
	await world.interact()
	assert_signal_not_emitted(world, "battle_requested", "it doesn't take meetings with new hires")
	assert_true(GameState.flags.get("pyrewall_seen", false))


func test_the_pier_is_empty_between_the_reveal_and_the_post_game() -> void:
	GameState.flags["corruption_revealed"] = true
	_open("port_city")
	assert_false(_pyrewall("corruption_revealed").visible)
	assert_false(_pyrewall().visible)
	assert_false(world.map.occupied.has(Vector2i(27, 2)))


func test_post_game_pyrewall_wins_the_shared_tile() -> void:
	GameState.flags["corruption_revealed"] = true
	GameState.flags["postgame"] = true
	_open("port_city")
	assert_eq(world._event_at(Vector2i(27, 2)), _pyrewall(), "the one you can talk to")


func test_the_hexforge_gate_opens_after_the_reveal() -> void:
	_open("abandoned_data_center")
	var gate: BarrierEvent = null
	for e in world.events:
		if e is BarrierEvent and e.cell == Vector2i(27, 1):
			gate = e
	assert_not_null(gate)
	assert_false(gate.should_be_open())
	GameState.flags["corruption_revealed"] = true
	assert_true(gate.should_be_open())


func test_err_pyrewall_is_a_story_fight_you_cannot_catch() -> void:
	GameState.flags["corruption_revealed"] = true
	_open("the_hexforge")
	var p := _pyrewall("pyrewall_forge_fought")
	assert_true(p.visible)
	assert_true(p.corrupted)
	assert_eq(p.sprite.modulate, LegendaryEvent.GLITCH_TINT, "glitch tint")
	watch_signals(world)
	world.player.setup(world.map, p.cell + Vector2i.DOWN, Vector2i.UP)
	await world.interact()
	var config: Dictionary = get_signal_parameters(world, "battle_requested")[0]
	assert_eq(config["foe"], [["pyrewall", 40, true]])
	assert_true(config["uncatchable"])
	assert_eq(config["foe_flees_after"], 4)
	assert_true(config["story"])
	assert_eq(config["done_flag"], "pyrewall_forge_fought")


func test_err_pyrewall_waits_for_the_reveal() -> void:
	_open("the_hexforge")
	assert_false(_pyrewall("pyrewall_forge_fought").visible)


func test_err_pyrewall_breaks_away_and_the_story_moves_on() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	GameState.add_daemon(DaemonInstance.create("mainmunk", 40, rng, 1))
	GameState.bag = {"root_key": 3}
	var scene: BattleScene = load(BattleScene.SCENE).instantiate()
	scene.setup({"foe": [["pyrewall", 40, true]], "wild": true, "uncatchable": true, "foe_flees_after": 1,
		"story": true, "done_flag": "test_forge_done", "auto": true, "auto_policy": "capture", "time_scale": 0.0,
		"seed": 3})
	add_child_autofree(scene)
	assert_true(scene.state.uncatchable)
	assert_eq(scene.state.foe_flees_after, 1)
	assert_eq(scene.state.sides[BattleState.FOE].active().display_name(), "ERR::PYREWALL")
	await wait_for_signal(scene.finished, 30.0)
	assert_ne(scene.result["outcome"], "caught")
	if scene.result["outcome"] in ["foe_fled", "player_won", "player_lost"]:
		assert_true(GameState.flags.get("test_forge_done", false), "outcome %s" % scene.result["outcome"])


func test_after_the_fight_it_is_pulled_through_port_443() -> void:
	GameState.flags["corruption_revealed"] = true
	GameState.flags["hexforge_arrived"] = true
	GameState.flags["pyrewall_forge_fought"] = true
	GameState.location = {"map": "the_hexforge", "x": 7, "y": 5, "facing": "up"}
	SceneRouter.params = {"map": "the_hexforge", "spawn": "default"}
	world = load(Overworld.SCENE).instantiate()
	world.allow_scene_change = false
	world.auto_advance_text = true
	add_child_autofree(world)
	world.set_time_scale(0.0)
	world.player.setup(world.map, Vector2i(7, 5), Vector2i.UP)
	await world._check_arrival()
	assert_true(GameState.flags.get("pyrewall_taken", false))
	assert_has(world.dialogue_log, "REMOTE SESSION OPENED. PULLING ASSET THROUGH PORT 443.")
	assert_false(_pyrewall("pyrewall_forge_fought").visible)


func test_tickets_follow_pyrewall() -> void:
	GameState.flags["pyrewall_taken"] = true
	Progress.collect()
	assert_eq(GameState.tickets.get("pyrewall_missing"), "open")
	GameState.flags["traced_port443"] = true  # walked to the empty pier
	GameState.flags["postgame"] = true
	Progress.collect()
	assert_eq(GameState.tickets.get("pyrewall_missing"), "resolved")
	assert_eq(GameState.tickets.get("pyrewall_home"), "open", "the obvious chance to catch it")
	GameState.flags["pyrewall_settled"] = true
	Progress.collect()
	assert_eq(GameState.tickets.get("pyrewall_home"), "resolved")


func test_the_empty_pier_has_a_clue_for_the_ticket() -> void:
	GameState.flags["corruption_revealed"] = true
	GameState.flags["pyrewall_taken"] = true
	_open("port_city")
	world.player.setup(world.map, Vector2i(27, 2), Vector2i.UP)
	await world._check_arrival()
	assert_true(GameState.flags.get("traced_port443", false))
	assert_has(world.dialogue_log, "Whoever took Pyrewall didn't break in. They logged in.")
