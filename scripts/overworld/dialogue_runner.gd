class_name DialogueRunner
extends RefCounted
## Runs a dialogue script (a list of steps from data/dialogue/*.json) in the overworld:
##   {"text": "Hi!", "speaker": "Mom"}
##   {"choice": "Heal your Daemons?", "yes": [steps], "no": [steps]}
##   {"if_flag": "got_coffee", "then": [steps], "else": [steps]}
##   {"cmd": "set_flag", "flag": "x", "value": true}      value defaults to true
##   {"cmd": "give_item", "item": "coffee", "count": 2}
##   {"cmd": "give_daemon", "species": "dustbunny", "level": 5}
##   {"cmd": "heal_party"}
##   {"cmd": "start_battle", "trainer": "kevin_town"}   or  "foe": [["spigeon", 9]] (ends the dialogue)
##        with "foe": "wild": true makes it a wild battle (Keys work), "done_flag" is set when you win or catch
##   {"cmd": "give_cert", "cert": "desktop_support"}
##   {"if_cert": "networking", "then": [steps], "else": [steps]}
##   {"if_ticket": "tkt_printer", "then": [steps], "else": [steps]}   "then" while that ticket is open (2026-12-05):
##        a ticket's task can only be done once you have the ticket, so it never opens already finished
##   {"choose": "Which fix?", "options": [{"label": "CLEAN DUST", "then": [steps]}, ...], "cancel": [steps]}
##        up to 8 answers in the side list (labels up to 12 characters); BACK runs "cancel"
##   {"if_var": "load", "op": "<=", "value": 10, "then": [steps], "else": [steps]}   ops: == != < <= > >=
##   {"cmd": "add_var", "var": "load", "value": -4}  /  {"cmd": "set_var", "var": "stage", "value": 0}
##   {"cmd": "clear_flags", "flags": ["brk_a", "brk_b"]}
##   {"cmd": "send_player", "spawn": "entrance"}     fade out and back in at a spawn point on this map
##   {"cmd": "clean_quarantined"}                   Help Desk: offer to clean every corrupted Forgeling you caught
##   {"cmd": "sfx", "id": "error"}                 play a sound effect (AudioManager ids)
##   {"cmd": "demo_teaser"}                          the Port City teaser battle (glitched, uncatchable, flees)
##   {"cmd": "end_demo"}                              sets demo_complete, saves, rolls the end card + credits
##   {"cmd": "move_npc", "npc": "kid", "path": ["left", "right"]}   npc "self" = whoever is talking
##        or "to": "player" (walk up to the player) / "to": "home" (walk back to where they started); "run": true
##   {"cmd": "show_npc", "npc": "kevin_burst", "facing": "up"}  /  {"cmd": "hide_npc", "npc": "kevin_burst"}
##   {"cmd": "open_shop", "stock": ["coffee", "thumb_drive"]}   Supply Closet buy/sell
##   {"cmd": "open_rack"}                                         Server Rack storage
##   {"cmd": "open_swag_store"}                                   Swag Store: spend Kudos Points (Kudos, rewards.json)
##   {"cmd": "name_player"}                                       pick or type the player's name
##   {"cmd": "choose_starter", "options": ["chipmunk", "pingo", "glowbit"], "level": 5}
##        sets flags got_starter and starter_<species>
##   {"cmd": "move_player", "path": ["down"]}                     walk the player in a cutscene
##   {"cmd": "open_ticket", "ticket": "onb_battle"}              put a help desk ticket in the queue (data/tickets.json)
##   {"cmd": "skip_tickets", "category": "onboarding"}           close a category's tickets as skipped (rewards paid)
##   {"cmd": "include", "dialogue": "hx_a1_cert1"}           play another dialogue's steps right here (2026-12-05: the
##        hx_ story scenes are written once and included by the map events that play them)
##   {"cmd": "phone", "kind": "text", "from": "Marge", "lines": ["..."]}   a text (or "kind": "email" with a
##        "subject") buzzes in: shown with the sender, and kept in the phone's MESSAGES (TICKETS app)
## Text can use {player} for the player's name and {var:load} for a counter's value.

## A text or email arrives: two buzzes, who it's from, then the message, and it's kept on the phone.
static func phone_message(w: Overworld, step: Dictionary, fill: Callable) -> void:
	var from := String(fill.call(step["from"]))
	var kind := String(step["kind"])
	var subject := String(fill.call(step.get("subject", "")))
	var lines: Array = []
	for line: String in step["lines"]:
		lines.append(String(fill.call(line)))
	GameState.messages.append({"from": from, "kind": kind, "subject": subject, "lines": lines})
	AudioManager.play_sfx("phone")
	if kind == "text":
		await w.say("*BZZT* Your phone buzzes. A text from %s." % from)
	elif subject.is_empty():
		await w.say("*BZZT* Your phone buzzes. New email from %s." % from)
	else:
		await w.say("*BZZT* Your phone buzzes. New email from %s: \"%s\"" % [from, subject])
	var speaker := ("TEXT: " if kind == "text" else "EMAIL: ") + from
	for line: String in lines:
		await w.say(line, speaker)


## Until the intro asks for a name (Phase 7).
const DEFAULT_PLAYER_NAME := "New Hire"

var world: Overworld
var npc: NpcEvent
var stopped := false


func _init(p_world: Overworld, p_npc: NpcEvent = null) -> void:
	world = p_world
	npc = p_npc


func run(steps: Array) -> void:
	for step: Dictionary in steps:
		if stopped:
			return
		await _run_step(step)


func _run_step(step: Dictionary) -> void:
	if step.has("text"):
		await world.say(_fill(step["text"]), _fill(step.get("speaker", "")))
	elif step.has("choice"):
		var yes := await world.ask(_fill(step["choice"]), step.get("speaker", ""))
		await run(step.get("yes" if yes else "no", []))
	elif step.has("if_flag"):
		var flag_set: bool = GameState.flags.get(step["if_flag"], false)
		await run(step.get("then" if flag_set else "else", []))
	elif step.has("choose"):
		var labels := PackedStringArray()
		for option: Dictionary in step["options"]:
			labels.append(_fill(option["label"]))
		var pick := await world.choose(_fill(step["choose"]), labels, step.get("speaker", ""), step.get("title", "CHOOSE"))
		await run(step["options"][pick].get("then", []) if pick >= 0 else step.get("cancel", []))
	elif step.has("if_var"):
		await run(step.get("then" if compare(int(GameState.counters.get(step["if_var"], 0)), step["op"], int(step["value"])) else "else", []))
	elif step.has("if_cert"):
		var has_cert: bool = step["if_cert"] in GameState.certifications
		await run(step.get("then" if has_cert else "else", []))
	elif step.has("if_ticket"):
		var is_open: bool = GameState.tickets.get(step["if_ticket"], "") == "open"
		await run(step.get("then" if is_open else "else", []))
	else:
		await _command(step)


func _command(step: Dictionary) -> void:
	match step["cmd"]:
		"phone":
			await phone_message(world, step, _fill)
		"include":
			await run(DataRegistry.dialogues.get(String(step["dialogue"]), []))
		"set_flag":
			GameState.flags[step["flag"]] = step.get("value", true)
			await _story_upgrades()
		"add_var":
			GameState.counters[step["var"]] = int(GameState.counters.get(step["var"], 0)) + int(step["value"])
		"set_var":
			GameState.counters[step["var"]] = int(step["value"])
		"clear_flags":
			for flag: String in step["flags"]:
				GameState.flags.erase(flag)
		"sfx":
			AudioManager.play_sfx(step["id"])
		"clean_quarantined":
			await _clean_quarantined(step.get("speaker", "Help Desk"))
		"demo_teaser":
			stopped = true
			world.start_battle(Demo.teaser_battle_config())
		"end_demo":
			stopped = true
			world.end_demo()
		"send_player":
			stopped = true  # the Overworld does the move once the sign / NPC / trigger is finished
			world.pending_send = step["spawn"]
		"give_item":
			var count := int(step.get("count", 1))
			GameState.bag[step["item"]] = int(GameState.bag.get(step["item"], 0)) + count
			AudioManager.play_jingle("item_get")
			var item_name: String = DataRegistry.get_item(step["item"])["name"]
			await world.show_message("You received %s%s!" % [item_name, " x%d" % count if count > 1 else ""])
		"give_daemon":
			var rng := RandomNumberGenerator.new()
			rng.randomize()
			var d := DaemonInstance.create(step["species"], int(step["level"]), rng, 1)
			var where := GameState.add_daemon(d)
			AudioManager.play_jingle("new_forgeling")
			await world.show_message("You received %s!" % d.display_name())
			if where == "rack":
				await world.show_message("Your stack is full, so %s went to the Server Rack." % d.display_name())
		"heal_party":
			GameState.heal_stack()
			AudioManager.play_jingle("heal")
			# Black-outs bring you back to the last place you healed.
			GameState.last_help_desk = GameState.location.duplicate()
		"start_battle":
			stopped = true
			var config: Dictionary
			if step.has("trainer"):
				config = BattleScene.trainer_config(step["trainer"])
			else:
				var wild: bool = step.get("wild", false)
				config = {"foe": step["foe"], "wild": wild, "trainer_name": step.get("trainer_name", "")}
				config["ai"] = step.get("ai", "random" if wild else "basic")
				if step.has("done_flag"):
					config["done_flag"] = step["done_flag"]
				for key in ["uncatchable", "foe_flees_after"]:  # scripted fights: no Keys, the foe leaves on its own
					if step.has(key):
						config[key] = step[key]
			world.start_battle(config)
		"give_cert":
			if not step["cert"] in GameState.certifications:
				GameState.certifications.append(step["cert"])
				AudioManager.play_jingle("cert")
				await world.show_message("You earned the %s!" % DataRegistry.certifications[step["cert"]]["name"])
				await _story_upgrades()
		"open_shop":
			await world.field_menus.shop(step["stock"])
		"open_rack":
			await world.field_menus.rack_screen()
		"open_swag_store":
			await world.field_menus.swag_store()
		"name_player":
			GameState.player_name = await world.field_menus.choose_name()
		"choose_starter":
			var species_id := await world.field_menus.choose_starter(step["options"])
			var rng := RandomNumberGenerator.new()
			rng.randomize()
			var starter := DaemonInstance.create(species_id, int(step.get("level", 5)), rng, GameState.trainer_id)
			GameState.add_daemon(starter)
			GameState.flags["got_starter"] = true
			GameState.flags["starter_" + species_id] = true
			AudioManager.play_jingle("new_forgeling")
			await world.show_message("You received %s!" % starter.display_name())
		"move_player":
			await world.move_player(step["path"])
		"move_npc":
			var who: NpcEvent = npc if step["npc"] == "self" else world.find_npc(step["npc"])
			if who != null:
				var run: bool = step.get("run", false)
				if step.get("to", "") == "player":
					await who.move_path(who.path_to_player(), run)
					who.face(world.player.cell - who.cell)
					world.player.face(who.cell - world.player.cell)
				elif step.get("to", "") == "home":
					await who.move_path(who.path_home(), run)
				else:
					await who.move_path(step["path"], run)
		"show_npc":
			var shown: NpcEvent = world.find_npc(step["npc"])
			if shown != null:
				shown.appear()
				if step.has("facing"):
					shown.face(NpcEvent.FACINGS.get(step["facing"], shown.facing))
		"open_ticket":
			if Progress.open_ticket(step["ticket"]):
				var t: Dictionary = DataRegistry.tickets[step["ticket"]]
				AudioManager.play_sfx("select")
				await world.show_message("New ticket %s from %s: %s" % [Progress.ticket_number(step["ticket"]), t["from"], t["title"]])
		"skip_tickets":
			var lines := Progress.skip_tickets(step["category"])
			if not lines.is_empty():
				AudioManager.play_sfx("confirm")
				for line in lines:
					await world.show_message(line)
		"hide_npc":
			var gone: NpcEvent = world.find_npc(step["npc"])
			if gone != null:
				gone.disappear()


## Upgrades triggered by a story flag or a Certification (species "trigger": "flag" / "cert").
func _story_upgrades() -> void:
	for pair: Array in GameState.apply_story_upgrades():
		AudioManager.play_jingle("upgrade")
		await world.show_message("%s upgraded into %s!" % [pair[0], pair[1]])


## The Help Desk scan for corrupted Forgelings in the Quarantined pocket (nothing if it's empty).
func _clean_quarantined(speaker: String) -> void:
	var count := GameState.quarantined.size()
	if count == 0 or not GameState.corruption_revealed():
		return
	await world.say("Your Quarantined pocket has %d corrupted Forgelings in it. Unauthorized code, the works." % count, speaker)
	if not await world.ask("Run a scan and clean %s?" % ("it" if count == 1 else "them"), speaker):
		await world.say("They'll stay locked up until you're ready.", speaker)
		return
	await world.say("Have you tried turning it off and on again?", speaker)
	while not GameState.quarantined.is_empty():
		var d: DaemonInstance = GameState.quarantined[0]
		var err_name := d.display_name()
		world.text_box.visible = false
		await world.field_menus.clean_animation(d)
		var where := GameState.clean_quarantined(0)
		await world.show_message("%s was restored to %s!" % [err_name, d.clean_name().to_upper()])
		match where:
			"stack":
				await world.show_message("%s joined your Active Stack." % d.display_name())
			"rack":
				await world.show_message("Your stack is full, so %s went to the Server Rack." % d.display_name())
			"full":
				await world.show_message("Every rack is full! %s had to be released." % d.display_name())


static func compare(a: int, op: String, b: int) -> bool:
	match op:
		"==":
			return a == b
		"!=":
			return a != b
		"<":
			return a < b
		"<=":
			return a <= b
		">":
			return a > b
		">=":
			return a >= b
	return false


static func _fill(text: String) -> String:
	var player_name := GameState.player_name if not GameState.player_name.is_empty() else DEFAULT_PLAYER_NAME
	text = text.replace("{player}", player_name)
	while "{var:" in text:
		var start := text.find("{var:")
		var end := text.find("}", start)
		if end < 0:
			break
		var name := text.substr(start + 5, end - start - 5)
		text = text.substr(0, start) + str(int(GameState.counters.get(name, 0))) + text.substr(end + 1)
	return text
