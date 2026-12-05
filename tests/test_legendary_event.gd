extends GutTest
## Legendaries waiting on the map (2026-12-04): Pyrewall back at Port 443 after the game, drawn from
## art_src/forgelings/00-Pyrewall/pyrewall_overworld.png (idle, idle, wings opening).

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


func _pyrewall() -> LegendaryEvent:
	for e in world.events:
		if e is LegendaryEvent and e.species_id == "pyrewall":
			return e
	return null


func test_pyrewall_waits_for_the_post_game() -> void:
	_open("port_city")
	var p := _pyrewall()
	assert_not_null(p, "on the Port 443 pier")
	assert_false(p.visible, "not before the post-game")
	assert_false(world.map.occupied.has(p.cell), "and not solid")
	assert_false(p.can_interact())


func test_pyrewall_idles_then_spreads_its_wings_and_battles() -> void:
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
	assert_has(world.dialogue_log, "Its wings open: two brick firewalls, every flame kept inside where it belongs.")


func test_once_caught_or_beaten_it_is_gone() -> void:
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
