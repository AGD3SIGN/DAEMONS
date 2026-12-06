class_name Overworld
extends Node2D
## The overworld scene: loads a map and its events, places the player, and handles what happens
## around them: warps (with a fade), trigger zones, talking to NPCs and signs (A while facing),
## hidden items, dialogue (text box + yes/no), wild encounters in hot zones, and the pause menu
## (Space/Tab/Start) with CMDB, Active Stack and Bag.
##
## Open it with SceneRouter.goto(Overworld.SCENE, {"map": "onboarding_town", "spawn": "default"}).
## With no "map" param it returns to GameState.location (e.g. after a battle), else Onboarding Town.

signal battle_requested(config: Dictionary)
signal map_loaded(map_id: String)
signal demo_ended
signal quit_to_title_requested

const SCENE := "res://scenes/overworld/overworld.tscn"
const DEFAULT_MAP := "onboarding_town"
const FADE_TIME := 0.2

var map: MapView
var player: PlayerController
var events: Array[MapEvent] = []

## Tests / automation knobs.
var time_scale: float = 1.0
var auto_advance_text := false
var auto_choice: Variant = null      # true / false answers every yes/no question automatically (or an Array: one answer per question, in order)
var auto_picks: Variant = null  # tests: Array of answer indexes for choose()
var encounter_rate_override: float = -1.0  # >= 0 replaces the map's encounter rate (tests)
var encounter_rng := RandomNumberGenerator.new()
var allow_scene_change := true       # false: start_battle only emits battle_requested
var dialogue_log: Array[String] = []  # every line shown, in order

var text_box: TextBox
var control_hint: ControlHint
var _ui_root: Control  # the HUD layer's root: Kudos cards and other overlays go here
var field_menus: FieldMenus
var _speaker_tab: Panel
var _speaker_label: Label
var _fade: ColorRect
var _banner: Panel
var _banner_label: Label
var _busy := false   # dialogue or warp in progress
var _scripted_move := false  # move_player in a cutscene: steps don't warp/trigger/encounter
var _tint: CanvasModulate


func _ready() -> void:
	encounter_rng.randomize()
	GameState.clock_running = true
	_build_ui()
	var params := SceneRouter.params
	if params.has("map"):
		load_map(params["map"], params.get("spawn", "default"))
	elif GameState.location.has("map"):
		var loc := GameState.location
		load_map(loc["map"])
		player.setup(map, Vector2i(int(loc["x"]), int(loc["y"])), MapView.FACING_VECTORS.get(loc.get("facing", "down"), Vector2i.DOWN))
	else:
		load_map(DEFAULT_MAP)
	_check_arrival.call_deferred()


func set_time_scale(value: float) -> void:
	time_scale = value
	player.time_scale = value
	text_box.time_scale = value


# --- maps and events ---------------------------------------------------------

func load_map(map_id: String, spawn_name: String = "default") -> bool:
	if map != null:
		remove_child(map)
		map.queue_free()
	events.clear()
	map = MapView.new()
	map.name = "Map"
	add_child(map)
	move_child(map, 0)
	if not map.load_map(map_id):
		push_error("Overworld: couldn't load map '%s'" % map_id)
		return false
	if player == null:
		player = PlayerController.new()
		player.name = "Player"
		player.time_scale = time_scale
		add_child(player)
		player.stepped.connect(_on_stepped)
	var sp := map.spawn(spawn_name)
	player.setup(map, sp["cell"], sp["facing"])
	_spawn_events()
	refresh_barriers()
	_remember_location()
	GameState.visit(map_id)
	_apply_map_mood()
	_show_banner(String(map.map_data.get("name", map_id)))
	map_loaded.emit(map_id)
	return true


## Map music and the optional darkness tint (e.g. the Wi-Fi Dead Zone).
func _apply_map_mood() -> void:
	AudioManager.play_music(String(map.map_data.get("music", "")))
	if _tint == null:
		_tint = CanvasModulate.new()
		add_child(_tint)
	refresh_tint()


## A map's "tint" darkens it; "dark_until_flag" keeps it dark (brownout) until that flag is set.
func refresh_tint() -> void:
	if _tint == null or map == null:
		return
	var data := map.map_data
	var tint := String(data.get("tint", "#ffffff"))
	if data.has("dark_until_flag"):
		tint = "#ffffff" if GameState.flags.get(data["dark_until_flag"], false) else String(data.get("dark_tint", "#40405c"))
	_tint.color = Color(tint)


## Re-checks every laser door, camera and dark room (after dialogue changes flags).
func refresh_barriers() -> void:
	for event in events:
		if event is BarrierEvent or event is CameraEvent:
			event.refresh()
	refresh_tint()


## Trigger zones under the player when they arrive (cutscenes on entering a map).
func _check_arrival() -> void:
	if not is_inside_tree() or _busy:
		return
	for event in events:
		if event is TriggerEvent and event.contains(player.cell) and event.is_active():
			_busy = true
			player.input_enabled = false
			await event.run()
			await flush_pending_send()
			await check_progress()
			return
	await check_progress()  # e.g. back from a battle that finished a ticket


func _spawn_events() -> void:
	for data: Dictionary in map.map_data.get("events", []):
		if data.has("hide_if_flag") and GameState.flags.get(data["hide_if_flag"], false):
			continue
		var event := _new_event(data["type"])
		event.world = self
		event.configure(data)
		events.append(event)
		map.add_child(event)


static func _new_event(type: String) -> MapEvent:
	match type:
		"warp":
			return WarpEvent.new()
		"sign":
			return SignEvent.new()
		"npc":
			return NpcEvent.new()
		"trigger":
			return TriggerEvent.new()
		"barrier":
			return BarrierEvent.new()
		"camera":
			return CameraEvent.new()
		"legendary":
			return LegendaryEvent.new()
	return HiddenItemEvent.new()


func find_npc(npc_id: String) -> NpcEvent:
	for event in events:
		if event is NpcEvent and event.npc_id == npc_id:
			return event
	return null


func is_idle() -> bool:
	return not _busy and not player.moving


## No dialogue, menu, warp or cutscene running (walking still counts as free).
func is_free() -> bool:
	return not _busy


## Two events can share a tile when the story swaps one for the other (Pyrewall at Port 443 in Act 2 and after
## the game); the one you can talk to right now wins.
func _event_at(cell: Vector2i) -> MapEvent:
	var fallback: MapEvent = null
	for event in events:
		if event.cell == cell and not event is WarpEvent and not event is TriggerEvent and not event is BarrierEvent:
			if event.can_interact():
				return event
			if fallback == null:
				fallback = event
	return fallback


# --- stepping, warping, triggers ---------------------------------------------

func _on_stepped(cell: Vector2i, _behavior: String) -> void:
	_remember_location()
	if _scripted_move:
		return
	for event in events:
		if event is WarpEvent and event.cell == cell:
			warp_to(event.to_map, event.to_spawn)
			return
	for event in events:
		if event is TriggerEvent and event.contains(cell) and event.is_active():
			_busy = true
			player.input_enabled = false
			await event.run()
			await flush_pending_send()
			await check_progress()
			return
	for event in events:
		if event is NpcEvent and trainer_sees_player(event):
			await engage_trainer(event, true)
			return
	if await _check_cameras():
		return
	if GameState.repel_steps > 0:
		GameState.repel_steps -= 1
		if GameState.repel_steps == 0:
			_busy = true
			player.input_enabled = false
			await show_message("The Firewall Rule expired.")
			_busy = false
			player.input_enabled = true
	var nudge := Goals.on_step(map.map_id)
	if not nudge.is_empty():  # wandered off the assignment: someone checks in
		await run_dialogue(nudge)
		return
	_check_encounter(cell)


func _check_encounter(cell: Vector2i) -> void:
	var info := map.tile_info(cell)
	if not info["behavior"] in ["hot_zone", "water"] or not GameState.has_usable_daemon():
		return
	var table: Dictionary = DataRegistry.encounters.get(map.map_id, {})
	if table.is_empty():
		return
	var rate := encounter_rate_override if encounter_rate_override >= 0.0 else float(table["rate"])
	var hit := Encounters.roll(map.map_id, info["name"], encounter_rng, GameState.lead_level(), GameState.repel_steps > 0, rate)
	if not hit.is_empty():
		start_wild_battle(hit["species"], hit["level"], bool(hit.get("corrupted", false)))


## Security cameras turn on your steps; if one sees you after turning, you're walked back to its spawn point.
func _check_cameras() -> bool:
	var spotter: CameraEvent = null
	for event in events:
		if event is CameraEvent:
			event.on_player_step()
			if spotter == null and event.sees(player.cell):
				spotter = event
	if spotter == null:
		return false
	_busy = true
	player.input_enabled = false
	AudioManager.play_sfx("alarm")
	await spotter.flash()
	text_box.visible = true
	if spotter.dialogue_id.is_empty():
		await say("CAMERA: Unauthorized movement detected. Returning you to the entrance.")
	else:
		await DialogueRunner.new(self).run(DataRegistry.get_dialogue(spotter.dialogue_id))
	text_box.visible = false
	_speaker_tab.visible = false
	for event in events:
		if event is CameraEvent:
			event.reset()
	await warp_to(map.map_id, spotter.send_to)
	return true


## True if an unbeaten trainer is looking straight at the player within its sight range,
## with nothing solid in between.
func trainer_sees_player(npc: NpcEvent) -> bool:
	if not npc.is_undefeated_trainer() or npc.sight() <= 0 or npc.moving:
		return false
	for distance in range(1, npc.sight() + 1):
		var cell := npc.cell + npc.facing * distance
		if cell == player.cell:
			return true
		if not map.is_walkable(cell):
			return false
	return false


## "!" → walk up (if they spotted you) → intro line → battle.
func engage_trainer(npc: NpcEvent, walk_up: bool) -> void:
	_busy = true
	player.input_enabled = false
	await npc.show_alert(0.6 * time_scale)
	if walk_up:
		var gap := absi(player.cell.x - npc.cell.x) + absi(player.cell.y - npc.cell.y) - 1
		for i in gap:
			if not await npc.step(npc.facing):
				break
	player.face(-npc.facing)
	var t := npc.trainer_data()
	await say(String(t["intro"]), String(t["name"]))
	text_box.visible = false
	_speaker_tab.visible = false
	start_battle(BattleScene.trainer_config(npc.trainer_id))
	if not allow_scene_change:
		_busy = false
		player.input_enabled = true


## extra: more battle config, e.g. a legendary's "done_flag" (set once it's caught or beaten).
func start_wild_battle(species_id: String, level: int, corrupted: bool = false, extra: Dictionary = {}) -> void:
	_busy = true
	player.input_enabled = false
	if not GameState.cmdb_found_at.has(species_id):
		GameState.cmdb_found_at[species_id] = String(map.map_data.get("name", map.map_id))
	await _encounter_flash()
	var config := {"foe": [[species_id, level, corrupted]], "wild": true}
	config.merge(extra)
	start_battle(config)
	if not allow_scene_change:
		_busy = false
		player.input_enabled = true


## White flashes, then black, like stumbling into something in tall grass.
func _encounter_flash() -> void:
	var tween := create_tween()
	for i in (0 if Settings.calm_effects() else 3):  # SHAKE & FLASH off: straight to the fade
		tween.tween_property(_fade, "color", Color(1, 1, 1, 0.8), 0.08 * time_scale)
		tween.tween_property(_fade, "color", Color(1, 1, 1, 0.0), 0.08 * time_scale)
	tween.tween_property(_fade, "color", Color(0, 0, 0, 1), 0.25 * time_scale)
	await tween.finished
	if not allow_scene_change:
		_fade.color = Color(0, 0, 0, 0)


## Pause > CONFIG > QUIT TO TITLE: fade out and go back to the title screen (saving is asked before this).
func quit_to_title() -> void:
	_busy = true
	player.input_enabled = false
	quit_to_title_requested.emit()
	if not allow_scene_change:
		return
	await _fade_to(1.0)
	GameState.clock_running = false
	SceneRouter.goto(DemoEnd.TITLE)


func warp_to(map_id: String, spawn_name: String = "default") -> void:
	_busy = true
	player.input_enabled = false
	await _fade_to(1.0)
	load_map(map_id, spawn_name)
	await _fade_to(0.0)
	_busy = false
	player.input_enabled = true
	_check_arrival()


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, FADE_TIME * time_scale)
	await tween.finished


func _remember_location() -> void:
	var facing_name := "down"
	for facing_key: String in MapView.FACING_VECTORS:
		if MapView.FACING_VECTORS[facing_key] == player.facing:
			facing_name = facing_key
	GameState.location = {"map": map.map_id, "x": player.cell.x, "y": player.cell.y, "facing": facing_name}


# --- talking -----------------------------------------------------------------

## Press A: talk to / read / pick up whatever the player is facing. Counters reach one tile further.
func interact() -> void:
	if not is_idle():
		return
	var target := player.cell + player.facing
	if map.tile_info(target)["behavior"] == "counter":
		target += player.facing
	var event := _event_at(target)
	if event == null or not event.can_interact():
		return
	_busy = true
	player.input_enabled = false
	await event.interact()
	_busy = false
	player.input_enabled = true
	await flush_pending_send()
	await check_progress()


## Help desk tickets and Kudos (Progress): pays and announces anything finished since the last check. Runs whenever
## the player gets control back (after talking, a trigger, the phone, a map change or a battle).
func check_progress() -> void:
	if not is_inside_tree() or not is_instance_valid(map) or _leaving:
		return  # on the way to a battle: the notes wait until you're back
	var notes := Progress.collect()
	if not notes.is_empty():
		var was_busy := _busy
		_busy = true
		player.input_enabled = false
		for note: Dictionary in notes:
			if note["kind"] == "kudos":
				text_box.visible = false
				_speaker_tab.visible = false
				await KudosCard.present(_ui_root, String(note["id"]), auto_advance_text)
				continue
			AudioManager.play_sfx("select" if note["kind"] == "new_ticket" else "confirm")
			for line: String in note["lines"]:
				await say(line)
		text_box.visible = false
		_speaker_tab.visible = false
		if not was_busy:
			_busy = false
			player.input_enabled = true
	await _check_goals()


## The story's next assignment, when one is ready to start here (Goals): usually a text or email arrives.
func _check_goals() -> void:
	for i in 3:  # finishing one goal can start the next right away
		if not is_inside_tree() or _leaving:
			return
		var dialogue_id := Goals.collect(map.map_id)
		if dialogue_id.is_empty():
			return
		var was_busy := _busy
		await run_dialogue(dialogue_id)
		if was_busy:
			_busy = true
			player.input_enabled = false


## Dialogue's "send_player" can't reload the map while the sign or NPC that started it is still running (the
## event would be freed mid-await), so it's queued and done here once the event is finished.
var pending_send := ""
var _leaving := false  # a battle is starting: this scene is about to go away


func flush_pending_send() -> void:
	if pending_send.is_empty():
		return
	var spawn := pending_send
	pending_send = ""
	await warp_to(map.map_id, spawn)


## Runs a dialogue by id. The text box shows while it runs; movement is paused.
func run_dialogue(dialogue_id: String, npc: NpcEvent = null) -> void:
	_busy = true
	player.input_enabled = false
	text_box.visible = true
	await DialogueRunner.new(self, npc).run(DataRegistry.get_dialogue(dialogue_id))
	refresh_barriers()
	text_box.visible = false
	_speaker_tab.visible = false
	_busy = false
	player.input_enabled = true


## One line of dialogue (types out, waits for A).
func say(text: String, speaker: String = "") -> void:
	dialogue_log.append(text)
	_set_speaker(speaker)
	text_box.visible = true
	text_box.auto_advance = auto_advance_text
	await text_box.show_text(text)


## A message outside a dialogue script (e.g. "You found a Coffee!").
func show_message(text: String) -> void:
	var was_visible := text_box.visible
	await say(text)
	text_box.visible = was_visible


## Yes/No question. Returns true for yes.
## default_yes = false starts the cursor on NO (for choices that throw something away).
## A question with up to 8 short answers (side list, top right). Returns the index, or -1 for BACK.
## Tests answer through auto_picks (indexes, in order).
func choose(question: String, options: PackedStringArray, speaker: String = "", title: String = "CHOOSE") -> int:
	dialogue_log.append(question)
	_set_speaker(speaker)
	text_box.visible = true
	text_box.show_now(question)
	if auto_picks != null:
		await get_tree().process_frame
		return int(auto_picks.pop_front()) if not auto_picks.is_empty() else -1
	var r := await field_menus.side.choose(title, options)
	field_menus.side.close()
	return int(r["index"]) if r["action"] == "pick" else -1


func ask(question: String, speaker: String = "", default_yes: bool = true) -> bool:
	dialogue_log.append(question)
	_set_speaker(speaker)
	text_box.visible = true
	text_box.show_now(question)
	if auto_choice != null:
		await get_tree().process_frame
		if auto_choice is Array:  # tests: answers in order (e.g. a quiz), then "no"
			return bool(auto_choice.pop_front()) if not auto_choice.is_empty() else false
		return bool(auto_choice)
	return await field_menus.confirm(default_yes)


## Walks the player along a path during a cutscene (no warps, triggers or encounters).
func move_player(path: Array) -> void:
	_scripted_move = true
	for dir_name: Variant in path:
		var dir: Vector2i = MapView.FACING_VECTORS.get(dir_name, Vector2i.ZERO)
		if dir != Vector2i.ZERO:
			await player.try_step(dir)
	_scripted_move = false
	_remember_location()


## The end of the Acts 1–3 demo: remember it, save (so CONTINUE comes back here), then the end card + credits.
func end_demo() -> void:
	GameState.flags["demo_complete"] = true
	_remember_location()
	demo_ended.emit()
	if allow_scene_change:
		SaveManager.save_game()
		SceneRouter.goto(DemoEnd.SCENE)


func start_battle(config: Dictionary) -> void:
	_leaving = allow_scene_change
	_remember_location()
	config["return_scene"] = SCENE
	if not config.has("zone"):  # the battle arena's palette for this area (Battle Scene spec)
		config["zone"] = String(map.map_data.get("battle_zone", BattleStyle.DEFAULT_ZONE))
	if not config.has("backdrop"):  # the area's painted battle background, if it has one (assets/battle_bg/)
		config["backdrop"] = map.map_id
	battle_requested.emit(config)
	if allow_scene_change:
		SceneRouter.goto(BattleScene.SCENE, {"battle": config})


func _set_speaker(speaker: String) -> void:
	_speaker_tab.visible = not speaker.is_empty()
	_speaker_label.text = speaker
	_speaker_tab.size.x = speaker.length() * 8 + 14


# --- input -------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and is_idle():
		get_viewport().set_input_as_handled()
		interact()
	elif event.is_action_pressed("menu") and is_idle():
		get_viewport().set_input_as_handled()
		open_pause()
	elif event.is_action_pressed("map") and is_idle():
		get_viewport().set_input_as_handled()
		open_pause("MAP")


## Opens your phone (the menu button) or goes straight to one app ("MAP" for the map button).
func open_pause(app: String = "") -> void:
	_busy = true
	player.input_enabled = false
	AudioManager.play_sfx("select")
	await field_menus.open_pause(app)
	if not field_menus.escape_warp.is_empty():
		var to := field_menus.escape_warp
		field_menus.escape_warp = {}
		await warp_to(String(to["map"]), String(to["spawn"]))
		return
	_busy = false
	player.input_enabled = true
	await check_progress()


# --- UI ----------------------------------------------------------------------

## With the touch overlay showing (phone held sideways), the text box fits between the d-pad and A/B.
func _fit_text_box(_shown: bool = false) -> void:
	if text_box != null:
		text_box.offset_left = 2.0 + TouchControls.reserved_left()
		text_box.offset_right = -2.0 - TouchControls.reserved_right()
	if _speaker_tab != null:
		var width := _speaker_tab.size.x
		_speaker_tab.offset_left = 6.0 + TouchControls.reserved_left()
		_speaker_tab.size.x = width


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	var root := Control.new()
	root.theme = UiTheme.get_theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	_ui_root = root

	_banner = Panel.new()
	_banner.position = Vector2(4, -24)
	_banner.size = Vector2(130, 20)
	root.add_child(_banner)
	_banner_label = Label.new()
	_banner_label.position = Vector2(8, 5)
	_banner.add_child(_banner_label)

	control_hint = ControlHint.new()
	control_hint.world = self
	root.add_child(control_hint)

	field_menus = FieldMenus.new()
	field_menus.world = self
	root.add_child(field_menus)

	text_box = TextBox.new()
	text_box.anchor_left = 0
	text_box.anchor_right = 1
	text_box.anchor_top = 1
	text_box.anchor_bottom = 1
	text_box.offset_left = 2
	text_box.offset_right = -2
	text_box.offset_top = -48
	text_box.offset_bottom = -2
	text_box.visible = false
	root.add_child(text_box)
	TouchControls.shown_changed.connect(_fit_text_box)
	get_viewport().size_changed.connect(_fit_text_box)
	_fit_text_box()

	_speaker_tab = Panel.new()
	_speaker_tab.anchor_top = 1
	_speaker_tab.anchor_bottom = 1
	_speaker_tab.offset_left = 6
	_speaker_tab.offset_top = -64
	_speaker_tab.offset_bottom = -46
	_speaker_tab.visible = false
	root.add_child(_speaker_tab)
	_speaker_label = Label.new()
	_speaker_label.position = Vector2(7, 5)
	_speaker_tab.add_child(_speaker_label)


	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_fade)


func hide_speaker() -> void:
	_speaker_tab.visible = false


## True while the area-name banner is on screen (the corner control hint steps aside for it).
func banner_showing() -> bool:
	return _banner != null and _banner.position.y > -24.0


func _show_banner(text: String) -> void:
	_banner_label.text = text
	_banner.size.x = maxf(80.0, text.length() * 8 + 16)
	_banner.position.y = -24
	var tween := create_tween()
	tween.tween_property(_banner, "position:y", 4.0, 0.25 * time_scale)
	tween.tween_interval(1.8 * time_scale)
	tween.tween_property(_banner, "position:y", -24.0, 0.25 * time_scale)
