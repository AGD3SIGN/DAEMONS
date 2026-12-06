class_name DataValidator
extends RefCounted
## Checks parsed game data for missing fields, bad values and broken cross-references.
## Every problem becomes one readable line, e.g.
##   species › chipmunk › learnset[2]: unknown move 'heatsnk_slam'
## After validate(), the id-indexed records are available in types / moves / species / items.

const STATS: PackedStringArray = ["uptime", "throughput", "hardening", "compute", "encryption", "bandwidth"]
## Stats that can be raised/lowered in battle (Uptime can't; accuracy/evasion can).
const STAGE_STATS: PackedStringArray = ["throughput", "hardening", "compute", "encryption", "bandwidth", "accuracy", "evasion"]
const STATUSES: PackedStringArray = ["throttled", "infected", "overheated", "standby", "hung", "looping"]
## Wild encounter rarity tiers, most to least common (weights in balance.json › encounter_rarity).
const RARITY_TIERS: PackedStringArray = ["common", "uncommon", "rare", "very_rare"]
const CATEGORIES: PackedStringArray = ["physical", "special", "status"]
const GROWTH_RATES: PackedStringArray = ["fast", "medium_fast", "medium_slow", "slow", "erratic", "fluctuating"]
const POCKETS: PackedStringArray = ["items", "keys", "scripts", "key_items"]
const MULTIPLIERS: Array[float] = [0.0, 0.5, 2.0]
const TILE_BEHAVIORS: PackedStringArray = ["none", "hot_zone", "ledge_down", "water", "door", "counter",
	"slide_up", "slide_down", "slide_left", "slide_right"]
## GDD: corruption is a slow reveal. Areas before the Power Plant (Act 4) may never roll corrupted Forgelings.
const PRE_POWER_PLANT_AREAS: PackedStringArray = ["onboarding_town", "route_1", "patch_town", "route_2",
	"wifi_dead_zone", "port_city", "route_3", "the_basement", "devops_heights", "route_4"]
const COMPARE_OPS: PackedStringArray = ["==", "!=", "<", "<=", ">", ">="]
const FACINGS: PackedStringArray = ["up", "down", "left", "right"]
const DIALOGUE_COMMANDS := {
	"set_flag": ["flag"],
	"give_item": ["item"],
	"give_daemon": ["species", "level"],
	"heal_party": [],
	"start_battle": [],  # needs "trainer" (id from data/trainers) or "foe"
	"give_cert": ["cert"],
	"move_npc": ["npc"],  # plus "path" (directions) or "to": "player"; optional "run"
	"show_npc": ["npc"],
	"hide_npc": ["npc"],
	"open_shop": ["stock"],
	"open_rack": [],
	"open_swag_store": [],
	"name_player": [],
	"choose_starter": ["options"],
	"move_player": ["path"],
	"add_var": ["var", "value"],
	"set_var": ["var", "value"],
	"clear_flags": ["flags"],
	"send_player": ["spawn"],
	"end_demo": [],
	"sfx": ["id"],
	"clean_quarantined": [],
	"demo_teaser": [],
	"open_ticket": ["ticket"],
	"skip_tickets": ["category"],
	"phone": ["from", "kind", "lines"],
	"include": ["dialogue"],
}
const EVENT_TYPES := {
	"warp": ["to_map", "to_spawn"],
	"sign": ["dialogue"],
	"npc": ["id", "facing"],  # plus "dialogue" and/or "trainer"
	"trigger": ["dialogue"],
	"hidden_item": ["item", "flag"],
	"barrier": ["open_flags"],
	"camera": ["facing", "range"],
	"legendary": ["species", "level", "flag"],
}

## effect id -> required param names
const MOVE_EFFECTS := {
	"none": [],
	"status_chance": ["status", "chance"],
	"stat_change": ["target", "changes", "chance"],
	"drain": ["fraction"],
	"recoil": ["fraction"],
	"heal": ["fraction"],
	"multi_hit": ["min", "max"],
}
const ITEM_EFFECTS := {
	"heal_uptime": ["amount"],
	"full_restore": [],
	"revive": ["fraction"],
	"repel": ["steps"],
	"escape": [],
	"capture": ["bonus"],
	"level_up": [],
	"evolve": [],
}
## Upgrade triggers (GDD: items and events, not only levels): level reached, an upgrade item used (firmware,
## patches), a story flag set, or holding at least N Certifications. "sync" is the old Discohare special.
const EVOLUTION_TRIGGERS := {
	"level": ["level"],
	"item": ["item"],
	"flag": ["flag"],
	"cert": ["certs"],
	"sync": [],
}

var errors: PackedStringArray = []
var types: Dictionary = {}       # id -> {id, name, color}
var type_chart: Dictionary = {}  # attacker id -> {defender id -> multiplier}
var moves: Dictionary = {}
var species: Dictionary = {}
var items: Dictionary = {}
var config_profiles: Dictionary = {}
var tiles: Dictionary = {}   # tile name -> {name, atlas, collision, behavior}
var dialogues: Dictionary = {}  # dialogue id -> list of steps
var goals: Array = []            # data/goals.json, in order
var encounters: Dictionary = {}  # map id -> {rate, zones: {tile name: [slots]}}
var trainers: Dictionary = {}    # trainer id -> {name, team, ai, prize, sight, intro, defeat, after, cert}
var certifications: Dictionary = {}  # cert id -> {id, name, department, type, order}
var title_screen: Dictionary = {}  # tagline, prompt, boot_log, featured legendaries (data/title_screen.json)
var feedback: Dictionary = {}      # Feedback form config (data/feedback.json)
var rarity_weights: Dictionary = {}  # balance.json › encounter_rarity, read before the encounter tables
var balance: Dictionary = {}       # EXP rate and blackout penalty (data/balance.json)
var region_map: Dictionary = {}    # phone Maps app layout (data/region_map.json)
var demo_end: Dictionary = {}      # end-of-demo card and credits (data/demo_end.json)
var whats_new: Dictionary = {}     # update notes for the title screen (data/whats_new.json)
var level_caps: Array = []         # level cap per Certification count (data/level_caps.json)
var demo_roster: Dictionary = {}   # demo areas + pending candidates (data/demo_roster.json)
var tickets: Dictionary = {}       # help desk tickets (data/tickets.json)
var kudos: Dictionary = {}         # Kudos (data/kudos.json)
var rewards: Dictionary = {}       # KP tiers, ranks and the Swag Store (data/rewards.json); store is id -> entry


## raw = {"types": ..., "moves": ..., "species": ..., "items": ..., "config_profiles": ...}
## (each value is the parsed JSON of that file)
func validate(raw: Dictionary) -> PackedStringArray:
	errors = PackedStringArray()
	_validate_types(raw.get("types"))
	_validate_profiles(raw.get("config_profiles"))
	_validate_tiles(raw.get("tiles"))
	moves = _index(raw.get("moves"), "moves")
	items = _index(raw.get("items"), "items")
	species = _index(raw.get("species"), "species")
	for id: String in moves:
		_validate_move(moves[id], "moves › " + id)
	for id: String in items:
		_validate_item(items[id], "items › " + id)
	var numbers := {}
	for id: String in species:
		_validate_species(species[id], "species › " + id)
		if _int(species[id], "number", "species › " + id, 0, 999):
			var n := int(species[id]["number"])
			if numbers.has(n):
				_err("species › " + id, "CMDB number %d is already used by '%s'" % [n, numbers[n]])
			numbers[n] = id
	_validate_certifications(raw.get("certifications"))
	_validate_trainers(raw.get("trainers", {}))
	_validate_tickets(raw.get("tickets"))
	_validate_rewards(raw.get("rewards"))
	_validate_kudos(raw.get("kudos"))
	_validate_dialogue_files(raw.get("dialogue", {}))
	_validate_goals(raw.get("goals"))
	var bal: Variant = raw.get("balance")
	rarity_weights = bal.get("encounter_rarity", {}) if typeof(bal) == TYPE_DICTIONARY else {}
	_validate_encounters(raw.get("encounters", {}))
	_validate_title_screen(raw.get("title_screen"))
	_validate_feedback(raw.get("feedback"))
	_validate_balance(raw.get("balance"))
	_validate_region_map(raw.get("region_map"))
	_validate_demo_end(raw.get("demo_end"))
	_validate_level_caps(raw.get("level_caps"))
	_validate_demo_roster(raw.get("demo_roster"))
	_validate_whats_new(raw.get("whats_new"))
	return errors


# --- title screen ------------------------------------------------------------

func _validate_title_image(sprite: Dictionary, where: String) -> void:
	for field in ["image", "kinds"]:
		var path := str(sprite.get(field, ""))
		if not path.begins_with("res://") or not ResourceLoader.exists(path):
			_err(where, "'%s' must be a res:// image that exists (got '%s')" % [field, path])
	var pixel: Variant = sprite.get("pixel")
	if not (typeof(pixel) in [TYPE_INT, TYPE_FLOAT]) or float(pixel) <= 0.0:
		_err(where, "'pixel' must be a positive number (screen px per sprite pixel)")
	if sprite.has("lid") and not Color.html_is_valid(str(sprite["lid"])):
		_err(where, "'lid' must be a #hex color")


const TITLE_ANIMS := ["flicker", "core", "core_accent", "eye"]


## The featured legendaries rotate on the title. A sprite is either a pixel map (the LEFT half, 16 wide,
## mirrored in game) or an image with its animation map (tools/art_import/import_title_art.py).
func _validate_title_screen(raw: Variant) -> void:
	title_screen = {}
	if typeof(raw) != TYPE_DICTIONARY:
		_err("title_screen", "title_screen.json is missing or isn't an object")
		return
	title_screen = raw
	_string(raw, "tagline", "title_screen")
	_string(raw, "prompt", "title_screen")
	var log: Variant = raw.get("boot_log")
	if typeof(log) != TYPE_ARRAY or log.is_empty():
		_err("title_screen", "'boot_log' must be a list of lines")
	var featured: Variant = raw.get("featured")
	if typeof(featured) != TYPE_ARRAY or featured.is_empty():
		_err("title_screen", "'featured' must list at least one legendary")
		return
	for i in featured.size():
		var f: Variant = featured[i]
		var where := "title_screen › featured[%d]" % i
		if typeof(f) != TYPE_DICTIONARY:
			_err(where, "must be an object")
			continue
		for field in ["id", "label", "name", "fusion", "flavor", "a11y"]:
			_string(f, field, where)
		# A featured Daemon that's a species shows its CMDB number; one that isn't yet needs "number".
		if not species.has(f.get("id", "")):
			_string(f, "number", where)
		var sprite: Variant = f.get("sprite")
		if typeof(sprite) != TYPE_DICTIONARY:
			_err(where, "'sprite' must be an object: half/palette/anim, or image/kinds/pixel")
			continue
		if sprite.has("image"):
			_validate_title_image(sprite, where + " › sprite")
			continue
		var palette: Variant = sprite.get("palette", {})
		var anim: Variant = sprite.get("anim", {})
		var half: Variant = sprite.get("half")
		if typeof(half) != TYPE_ARRAY or half.is_empty():
			_err(where + " › sprite", "'half' must be a list of rows")
			continue
		for r in half.size():
			var row: Variant = half[r]
			if typeof(row) != TYPE_STRING or (row as String).length() > 16:
				_err(where + " › sprite", "row %d must be text of at most 16 characters" % r)
				continue
			for ch in (row as String):
				if ch != "." and not (palette as Dictionary).has(ch):
					_err(where + " › sprite", "row %d uses '%s', which isn't in the palette" % [r, ch])
		for ch: String in palette:
			var c: String = str(palette[ch])
			if c != "accent" and not Color.html_is_valid(c):
				_err(where + " › sprite", "palette '%s' must be a #hex color or \"accent\"" % ch)
		for ch: String in anim:
			if not TITLE_ANIMS.has(anim[ch]):
				_err(where + " › sprite", "anim '%s' must be one of %s" % [ch, TITLE_ANIMS])


# --- types -------------------------------------------------------------------

func _validate_types(raw: Variant) -> void:
	types = {}
	type_chart = {}
	if typeof(raw) != TYPE_DICTIONARY:
		_err("types", "types.json must be an object with 'types' and 'chart'")
		return
	types = _index(raw.get("types"), "types")
	for id: String in types:
		var where := "types › " + id
		_string(types[id], "name", where)
		var color: Variant = types[id].get("color")
		if typeof(color) != TYPE_STRING or not Color.html_is_valid(color):
			_err(where, "'color' must be a hex color like \"#e0703c\"")
		var immunities: Variant = types[id].get("status_immunities", [])
		if typeof(immunities) != TYPE_ARRAY:
			_err(where, "'status_immunities' must be a list of status ids")
		else:
			for status: Variant in immunities:
				if not status in STATUSES:
					_err(where, "unknown status '%s' in status_immunities" % str(status))
	var chart: Variant = raw.get("chart")
	if typeof(chart) != TYPE_DICTIONARY:
		_err("types", "'chart' must be an object")
		return
	for atk: String in chart:
		var row: Variant = chart[atk]
		if not types.has(atk):
			_err("types › chart", "unknown attacking type '%s'" % atk)
			continue
		if typeof(row) != TYPE_DICTIONARY:
			_err("types › chart › " + atk, "row must be an object")
			continue
		type_chart[atk] = {}
		for def: String in row:
			if not types.has(def):
				_err("types › chart › " + atk, "unknown defending type '%s'" % def)
			elif not _is_number(row[def]) or not float(row[def]) in MULTIPLIERS:
				_err("types › chart › %s › %s" % [atk, def], "multiplier must be 0, 0.5 or 2 (blank = 1)")
			else:
				type_chart[atk][def] = float(row[def])


# --- overworld tiles and maps ------------------------------------------------

func _validate_tiles(raw: Variant) -> void:
	tiles = {}
	if typeof(raw) != TYPE_ARRAY:
		_err("tiles", "tiles.json is missing or isn't a list")
		return
	var seen_atlas := {}
	for i in raw.size():
		var t: Variant = raw[i]
		var where := "tiles[%d]" % i
		if typeof(t) != TYPE_DICTIONARY or not _string(t, "name", where):
			continue
		where = "tiles › " + String(t["name"])
		if tiles.has(t["name"]):
			_err(where, "duplicate tile name")
			continue
		tiles[t["name"]] = t
		var atlas: Variant = t.get("atlas")
		if typeof(atlas) != TYPE_ARRAY or atlas.size() != 2 or not _is_int(atlas[0]) or not _is_int(atlas[1]) or atlas[0] < 0 or atlas[1] < 0:
			_err(where, "'atlas' must be [column, row]")
		elif seen_atlas.has(str(atlas)):
			_err(where, "same atlas cell as '%s'" % seen_atlas[str(atlas)])
		else:
			seen_atlas[str(atlas)] = t["name"]
		if typeof(t.get("collision")) != TYPE_BOOL:
			_err(where, "'collision' must be true or false")
		_one_of(t, "behavior", where, TILE_BEHAVIORS)
		# Extra looks for the same tile, scattered by MapView (2026-12-05); "edge" is its front face.
		# "pattern" (4 cells picked by cell parity) and "over" (drawn above characters standing on it, one per
		# pattern cell) are for cable tangles that don't show tile edges (tools/tiles/nature.py).
		var looks: Array = t.get("variants", []).duplicate()
		if t.has("edge"):
			looks.append(t["edge"])
		for key in ["pattern", "over"]:
			if t.has(key):
				if typeof(t[key]) != TYPE_ARRAY or t[key].size() != 4:
					_err(where, "'%s' must be 4 cells: [x even, y even], [x odd, y even], [x even, y odd], [x odd, y odd]" % key)
				else:
					looks.append_array(t[key])
		if t.has("over") and not t.has("pattern"):
			_err(where, "'over' needs a 'pattern'")
		for v: Variant in looks:
			if typeof(v) != TYPE_ARRAY or v.size() != 2 or not _is_int(v[0]) or not _is_int(v[1]):
				_err(where, "'variants' must be a list of [column, row]")
			elif seen_atlas.has(str(v)):
				_err(where, "variant %s uses the same atlas cell as '%s'" % [str(v), seen_atlas[str(v)]])
			else:
				seen_atlas[str(v)] = t["name"]


## Checks one map file (data/maps/<id>.json). Needs tiles validated first.
func validate_map(m: Variant, map_id: String) -> PackedStringArray:
	var before := errors.size()
	var where := "maps › " + map_id
	if typeof(m) != TYPE_DICTIONARY:
		_err(where, "must be an object")
		return errors.slice(before)
	if m.get("id") != map_id:
		_err(where, "'id' must match the file name")
	_string(m, "name", where)
	if m.has("tileset") and not ResourceLoader.exists(OverworldTiles.texture_path(String(m["tileset"]))):
		_err(where, "'tileset' must name a file in assets/tiles/")
	if m.has("tint") and (typeof(m["tint"]) != TYPE_STRING or not Color.html_is_valid(m["tint"])):
		_err(where, "'tint' must be a hex color")
	if m.has("escape"):  # where Ctrl+Z takes you from this dungeon
		var esc: Variant = m["escape"]
		if typeof(esc) != TYPE_DICTIONARY or not esc.has("map") or not esc.has("spawn"):
			_err(where, "'escape' must be {\"map\": id, \"spawn\": name}")
	if m.has("battle_zone") and not String(m["battle_zone"]) in BattleStyle.ZONES:
		_err(where, "'battle_zone' must be one of: %s" % ", ".join(PackedStringArray(BattleStyle.ZONES.keys())))
	var legend: Variant = m.get("legend")
	if typeof(legend) != TYPE_DICTIONARY or legend.is_empty():
		_err(where, "'legend' must map characters to tile names")
		legend = {}
	for ch: String in legend:
		if ch.length() != 1:
			_err(where + " › legend", "key '%s' must be one character" % ch)
		elif not tiles.has(legend[ch]):
			_err(where + " › legend", "'%s' is an unknown tile '%s'" % [ch, str(legend[ch])])
	var rows: Variant = m.get("rows")
	if typeof(rows) != TYPE_ARRAY or rows.is_empty():
		_err(where, "'rows' must be a non-empty list of strings")
		return errors.slice(before)
	var width := String(rows[0]).length()
	for y in rows.size():
		var row := String(rows[y])
		if row.length() != width:
			_err(where, "row %d is %d wide, expected %d" % [y, row.length(), width])
		for x in row.length():
			if not legend.has(row[x]):
				_err(where, "unknown character '%s' at (%d, %d)" % [row[x], x, y])
	var spawns: Variant = m.get("spawns")
	if typeof(spawns) != TYPE_DICTIONARY or not spawns.has("default"):
		_err(where, "'spawns' must include \"default\"")
		return errors.slice(before)
	for spawn_name: String in spawns:
		var sp: Dictionary = spawns[spawn_name]
		var sw := where + " › spawns › " + spawn_name
		if not _int(sp, "x", sw, 0, width - 1) or not _int(sp, "y", sw, 0, rows.size() - 1):
			continue
		_one_of(sp, "facing", sw, FACINGS)
		var ch: String = String(rows[int(sp["y"])])[int(sp["x"])]
		var tile: Dictionary = tiles.get(legend.get(ch, ""), {})
		if tile.get("collision", true) or tile.get("behavior") == "water":
			_err(sw, "spawn is on a tile you can't stand on")
	_validate_events(m.get("events", []), where, rows, legend)
	return errors.slice(before)


func _validate_events(events: Variant, where: String, rows: Array, legend: Dictionary) -> void:
	if typeof(events) != TYPE_ARRAY:
		_err(where, "'events' must be a list")
		return
	var npc_ids := {}
	var width := String(rows[0]).length()
	for i in events.size():
		var e: Variant = events[i]
		var ew := "%s › events[%d]" % [where, i]
		if typeof(e) != TYPE_DICTIONARY or not _one_of(e, "type", ew, EVENT_TYPES.keys()):
			continue
		ew += " (%s)" % e["type"]
		if not _int(e, "x", ew, 0, width - 1) or not _int(e, "y", ew, 0, rows.size() - 1):
			continue
		var missing := false
		for key: String in EVENT_TYPES[e["type"]]:
			if not e.has(key):
				_err(ew, "needs '%s'" % key)
				missing = true
		if missing:
			continue
		var row := String(rows[int(e["y"])])
		var tile: Dictionary = tiles.get(legend.get(row[int(e["x"])], ""), {}) if int(e["x"]) < row.length() else {}
		if e.has("dialogue") and not dialogues.has(e["dialogue"]):
			_err(ew, "unknown dialogue '%s'" % str(e["dialogue"]))
		match e["type"]:
			"warp":
				if not FileAccess.file_exists("res://data/maps/%s.json" % e["to_map"]):
					_err(ew, "warp to unknown map '%s'" % str(e["to_map"]))
			"npc":
				_one_of(e, "facing", ew, FACINGS)
				if not e.has("dialogue") and not e.has("trainer"):
					_err(ew, "an NPC needs 'dialogue', 'trainer' or both")
				if e.has("trainer") and not trainers.has(e["trainer"]):
					_err(ew, "unknown trainer '%s'" % str(e["trainer"]))
				if npc_ids.has(e["id"]):
					_err(ew, "duplicate npc id '%s'" % str(e["id"]))
				npc_ids[e["id"]] = true
				if tile.get("collision", true):
					_err(ew, "NPC stands on a solid tile")
				if e.has("hidden") and typeof(e["hidden"]) != TYPE_BOOL:
					_err(ew, "'hidden' must be true or false")
				var look: Variant = e.get("look", {})
				if typeof(look) == TYPE_DICTIONARY and look.has("sprite"):
					var sprite_path := "res://assets/sprites/characters/%s.png" % str(look["sprite"])
					if not ResourceLoader.exists(sprite_path):  # not FileAccess: exports repack images, the .png isn't there
						_err(ew, "no character art '%s' (expected %s)" % [str(look["sprite"]), sprite_path])
			"trigger":
				if e.has("w"):
					_int(e, "w", ew, 1, width)
				if e.has("h"):
					_int(e, "h", ew, 1, rows.size())
			"barrier":
				if typeof(e["open_flags"]) != TYPE_ARRAY:
					_err(ew, "'open_flags' must be a list of flags")
			"camera":
				_one_of(e, "facing", ew, FACINGS)
				_int(e, "range", ew, 1, 20)
				for f: Variant in e.get("turns", []):
					if not f in FACINGS:
						_err(ew, "'turns' must list up/down/left/right")
				if e.has("turn_every"):
					_int(e, "turn_every", ew, 1, 20)
				if not tile.get("collision", false):
					_err(ew, "a camera is mounted on a wall (solid tile)")
			"legendary":
				if not species.has(e["species"]):
					_err(ew, "unknown species '%s'" % str(e["species"]))
				_int(e, "level", ew, 1, 100)
				_string(e, "flag", ew)
				if tile.get("collision", true):
					_err(ew, "a legendary stands on a solid tile")
				var art := LegendaryEvent.sprite_path(str(e.get("sprite", str(e["species"]) + "_overworld")))
				if not ResourceLoader.exists(art):
					_err(ew, "no overworld art (expected %s)" % art)
			"hidden_item":
				if not items.has(e["item"]):
					_err(ew, "unknown item '%s'" % str(e["item"]))
				_string(e, "flag", ew)


# --- dialogue ----------------------------------------------------------------

## raw = {file name: {dialogue id: [steps]}}. Ids must be unique across all files.
func _validate_dialogue_files(raw: Variant) -> void:
	dialogues = {}
	if typeof(raw) != TYPE_DICTIONARY:
		_err("dialogue", "dialogue files didn't load")
		return
	for file: String in raw:
		var content: Variant = raw[file]
		if typeof(content) != TYPE_DICTIONARY:
			_err("dialogue › " + file, "must be an object of dialogue id -> steps")
			continue
		for id: String in content:
			if dialogues.has(id):
				_err("dialogue › %s › %s" % [file, id], "duplicate dialogue id")
				continue
			dialogues[id] = content[id]
			_validate_steps(content[id], "dialogue › %s › %s" % [file, id])
	for id: String in dialogues:  # after every file is in, so an include can point at any of them
		_check_includes(dialogues[id], id, "dialogue › " + id)


## {"cmd": "include"} must name a dialogue that exists, and a dialogue can't include itself.
func _check_includes(steps: Variant, self_id: String, where: String) -> void:
	if typeof(steps) != TYPE_ARRAY:
		return
	for step: Variant in steps:
		if typeof(step) != TYPE_DICTIONARY:
			continue
		if step.get("cmd", "") == "include":
			var target := String(step.get("dialogue", ""))
			if not dialogues.has(target):
				_err(where, "include: unknown dialogue '%s'" % target)
			elif target == self_id:
				_err(where, "a dialogue can't include itself")
		for branch in ["yes", "no", "then", "else", "cancel"]:
			_check_includes(step.get(branch, []), self_id, where)
		for option: Variant in step.get("options", []):
			if typeof(option) == TYPE_DICTIONARY:
				_check_includes(option.get("then", []), self_id, where)


func _validate_steps(steps: Variant, where: String) -> void:
	if typeof(steps) != TYPE_ARRAY:
		_err(where, "must be a list of steps")
		return
	for i in steps.size():
		var step: Variant = steps[i]
		var sw := "%s[%d]" % [where, i]
		if typeof(step) != TYPE_DICTIONARY:
			_err(sw, "each step must be an object")
			continue
		var kinds := 0
		for key in ["text", "choice", "choose", "if_flag", "if_cert", "if_var", "if_ticket", "cmd"]:
			if step.has(key):
				kinds += 1
		if kinds != 1:
			_err(sw, "needs exactly one of text, choice, choose, if_flag, if_cert, if_var, if_ticket or cmd")
			continue
		if step.has("text"):
			_string(step, "text", sw)
		elif step.has("choice"):
			_string(step, "choice", sw)
			_validate_steps(step.get("yes", []), sw + " › yes")
			_validate_steps(step.get("no", []), sw + " › no")
		elif step.has("choose"):
			_string(step, "choose", sw)
			var options: Variant = step.get("options")
			if typeof(options) != TYPE_ARRAY or options.size() < 2 or options.size() > 8:
				_err(sw, "'options' must list 2 to 8 answers")
			else:
				for j in options.size():
					var o: Variant = options[j]
					var ow := "%s › options[%d]" % [sw, j]
					if typeof(o) != TYPE_DICTIONARY or not _string(o, "label", ow):
						_err(ow, "each answer needs a 'label'")
						continue
					if String(o["label"]).length() > 12:
						_err(ow, "label '%s' is longer than 12 characters (the side list is narrow)" % o["label"])
					_validate_steps(o.get("then", []), ow + " › then")
			_validate_steps(step.get("cancel", []), sw + " › cancel")
		elif step.has("if_var"):
			_string(step, "if_var", sw)
			_one_of(step, "op", sw, COMPARE_OPS)
			if not _is_int(step.get("value")):
				_err(sw, "'value' must be a whole number")
			_validate_steps(step.get("then", []), sw + " › then")
			_validate_steps(step.get("else", []), sw + " › else")
		elif step.has("if_flag") or step.has("if_cert") or step.has("if_ticket"):
			if step.has("if_flag"):
				_string(step, "if_flag", sw)
			elif step.has("if_ticket"):
				if not tickets.has(step["if_ticket"]):
					_err(sw, "unknown ticket '%s'" % str(step["if_ticket"]))
			elif not certifications.has(step["if_cert"]):
				_err(sw, "unknown certification '%s'" % str(step["if_cert"]))
			_validate_steps(step.get("then", []), sw + " › then")
			_validate_steps(step.get("else", []), sw + " › else")
		else:
			_validate_command(step, sw)


func _validate_command(step: Dictionary, where: String) -> void:
	if not _one_of(step, "cmd", where, DIALOGUE_COMMANDS.keys()):
		return
	for key: String in DIALOGUE_COMMANDS[step["cmd"]]:
		if not step.has(key):
			_err(where, "'%s' needs '%s'" % [step["cmd"], key])
			return
	match step["cmd"]:
		"add_var", "set_var":
			_string(step, "var", where)
			if not _is_int(step["value"]):
				_err(where, "'value' must be a whole number")
		"clear_flags":
			if typeof(step["flags"]) != TYPE_ARRAY:
				_err(where, "'flags' must be a list")
		"set_flag":
			_string(step, "flag", where)
			if step.has("value") and typeof(step["value"]) != TYPE_BOOL:
				_err(where, "'value' must be true or false")
		"give_item":
			if not items.has(step["item"]):
				_err(where, "unknown item '%s'" % str(step["item"]))
			if step.has("count"):
				_int(step, "count", where, 1, 99)
		"open_ticket":
			if not tickets.has(step["ticket"]):
				_err(where, "unknown ticket '%s'" % str(step["ticket"]))
		"skip_tickets":
			var found := false
			for t: Dictionary in tickets.values():
				found = found or t.get("category") == step["category"]
			if not found:
				_err(where, "no ticket has category '%s'" % str(step["category"]))
		"give_daemon":
			if not species.has(step["species"]):
				_err(where, "unknown species '%s'" % str(step["species"]))
			_int(step, "level", where, 1, 100)
		"start_battle":
			if step.has("trainer"):
				if not trainers.has(step["trainer"]):
					_err(where, "unknown trainer '%s'" % str(step["trainer"]))
			elif step.has("foe"):
				_validate_team(step["foe"], where + " › foe")
				if step.has("wild") and typeof(step["wild"]) != TYPE_BOOL:
					_err(where, "'wild' must be true or false")
				if step.has("done_flag"):
					_string(step, "done_flag", where)
				if step.has("uncatchable") and typeof(step["uncatchable"]) != TYPE_BOOL:
					_err(where, "'uncatchable' must be true or false")
				if step.has("foe_flees_after"):
					_int(step, "foe_flees_after", where, 1, 20)
			else:
				_err(where, "'start_battle' needs 'trainer' or 'foe'")
			if step.has("ai"):
				_one_of(step, "ai", where, ["random", "basic", "smart"])
		"give_cert":
			if not certifications.has(step["cert"]):
				_err(where, "unknown certification '%s'" % str(step["cert"]))
		"open_shop":
			var stock: Variant = step["stock"]
			if typeof(stock) != TYPE_ARRAY or stock.is_empty():
				_err(where, "'stock' must be a list of item ids")
			else:
				for item_id: Variant in stock:
					if not items.has(item_id):
						_err(where, "unknown item '%s' in stock" % str(item_id))
					elif int(items[item_id].get("price", 0)) <= 0:
						_err(where, "'%s' has no price, so it can't be sold in a shop" % str(item_id))
		"choose_starter":
			var options: Variant = step["options"]
			if typeof(options) != TYPE_ARRAY or options.is_empty():
				_err(where, "'options' must be a list of species")
			else:
				for species_id: Variant in options:
					if not species.has(species_id):
						_err(where, "unknown species '%s'" % str(species_id))
			if step.has("level"):
				_int(step, "level", where, 1, 100)
		"move_player":
			var player_path: Variant = step["path"]
			if typeof(player_path) != TYPE_ARRAY or player_path.is_empty():
				_err(where, "'path' must be a list of directions")
			else:
				for dir: Variant in player_path:
					if not dir in FACINGS:
						_err(where, "unknown direction '%s' in path" % str(dir))
		"move_npc":
			_string(step, "npc", where)
			if step.has("to"):
				if not step["to"] in ["player", "home"]:
					_err(where, "'to' can only be \"player\" or \"home\"")
				return
			var path: Variant = step.get("path")
			if typeof(path) != TYPE_ARRAY or path.is_empty():
				_err(where, "'path' must be a list like [\"left\", \"left\"]")
			else:
				for dir: Variant in path:
					if not dir in FACINGS:
						_err(where, "unknown direction '%s' in path" % str(dir))


## [[species_id, level], ...]
func _validate_team(team: Variant, where: String) -> void:
	if typeof(team) != TYPE_ARRAY or team.is_empty() or team.size() > 6:
		_err(where, "must be a list of 1 to 6 [species, level] pairs")
		return
	for entry: Variant in team:
		if typeof(entry) != TYPE_ARRAY or not entry.size() in [2, 3] or not species.has(entry[0]) or not _is_int(entry[1]) or entry[1] < 1 or entry[1] > 100:
			_err(where, "bad entry %s (want [species_id, level 1-100] or [species_id, level, true] for corrupted)" % JSON.stringify(entry))
		elif entry.size() == 3 and (typeof(entry[2]) != TYPE_BOOL or (entry[2] and not species[entry[0]].has("corrupted"))):
			_err(where, "%s: the third value is corrupted (true/false), and only species with a corrupted block can be" % JSON.stringify(entry))


# --- certifications and trainers ---------------------------------------------

func _validate_certifications(raw: Variant) -> void:
	certifications = _index(raw, "certifications")
	for id: String in certifications:
		var c: Dictionary = certifications[id]
		var where := "certifications › " + id
		_string(c, "name", where)
		_string(c, "department", where)
		_one_of(c, "type", where, types.keys())
		_int(c, "order", where, 1, 99)


## raw = {file name: {trainer id: {...}}}. Ids are unique across files.
func _validate_trainers(raw: Variant) -> void:
	trainers = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return
	for file: String in raw:
		var content: Variant = raw[file]
		if typeof(content) != TYPE_DICTIONARY:
			_err("trainers › " + file, "must be an object of trainer id -> trainer")
			continue
		for id: String in content:
			var where := "trainers › %s › %s" % [file, id]
			if trainers.has(id):
				_err(where, "duplicate trainer id")
				continue
			var t: Variant = content[id]
			if typeof(t) != TYPE_DICTIONARY:
				_err(where, "must be an object")
				continue
			trainers[id] = t
			_string(t, "name", where)
			_validate_team(t.get("team"), where + " › team")
			_one_of(t, "ai", where, ["random", "basic", "smart"])
			_int(t, "prize", where, 0, 999999)
			if t.has("sight"):
				_int(t, "sight", where, 0, 10)
			for key in ["intro", "defeat", "after"]:
				_string(t, key, where)
			if t.has("story") and typeof(t["story"]) != TYPE_BOOL:
				_err(where, "'story' must be true or false")
			if t.has("sprite") and not ResourceLoader.exists("res://assets/sprites/characters/%s.png" % str(t["sprite"])):
				_err(where, "no character art '%s' for the battle intro" % str(t["sprite"]))
			if t.has("cert") and not certifications.has(t["cert"]):
				_err(where, "unknown certification '%s'" % str(t["cert"]))


# --- wild encounters ---------------------------------------------------------

## raw = {map id: {"rate": 0..1, "zones": {tile name: [{species, min, max, weight}]}}}
func _validate_encounters(raw: Variant) -> void:
	encounters = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return
	for map_id: String in raw:
		var table: Variant = raw[map_id]
		var where := "encounters › " + map_id
		if typeof(table) != TYPE_DICTIONARY:
			_err(where, "must be an object with 'rate' and 'zones'")
			continue
		encounters[map_id] = table
		if not FileAccess.file_exists("res://data/maps/%s.json" % map_id):
			_err(where, "no map called '%s'" % map_id)
		if not _is_number(table.get("rate")) or float(table["rate"]) <= 0.0 or float(table["rate"]) > 1.0:
			_err(where, "'rate' must be a chance per step above 0 and at most 1")
		var zones: Variant = table.get("zones")
		if typeof(zones) != TYPE_DICTIONARY or zones.is_empty():
			_err(where, "'zones' must map tile names to encounter lists")
			continue
		for tile_name: String in zones:
			var zw := where + " › " + tile_name
			if not tiles.has(tile_name):
				_err(zw, "unknown tile '%s'" % tile_name)
			elif not tiles[tile_name]["behavior"] in ["hot_zone", "water"]:
				_err(zw, "tile '%s' isn't a hot_zone or water tile" % tile_name)
			var slots: Variant = zones[tile_name]
			if typeof(slots) != TYPE_ARRAY or slots.is_empty():
				_err(zw, "must be a non-empty list")
				continue
			for i in slots.size():
				var slot: Variant = slots[i]
				var sw := "%s[%d]" % [zw, i]
				if typeof(slot) != TYPE_DICTIONARY:
					_err(sw, "must be an object")
					continue
				if not species.has(slot.get("species")):
					_err(sw, "unknown species '%s'" % str(slot.get("species")))
				if _int(slot, "min", sw, 1, 100) and _int(slot, "max", sw, 1, 100) and slot["min"] > slot["max"]:
					_err(sw, "'min' can't be above 'max'")
				# Either a rarity tier (balance.json › encounter_rarity) or a raw weight.
				if slot.has("rarity"):
					if not rarity_weights.has(slot["rarity"]):
						_err(sw, "'rarity' must be one of %s" % ", ".join(PackedStringArray(rarity_weights.keys())))
				else:
					_int(slot, "weight", sw, 1, 1000)
				if slot.has("corrupted_chance"):
					var cc: Variant = slot["corrupted_chance"]
					if not (typeof(cc) == TYPE_FLOAT or typeof(cc) == TYPE_INT) or float(cc) < 0.0 or float(cc) > 1.0:
						_err(sw, "'corrupted_chance' must be 0.0 to 1.0")
					elif float(cc) > 0.0 and map_id in PRE_POWER_PLANT_AREAS:
						_err(sw, "no corrupted Forgelings before the Power Plant (GDD: the reveal is Act 4)")
					elif float(cc) > 0.0 and not species.get(slot.get("species"), {}).has("corrupted"):
						_err(sw, "'%s' has no corrupted block, so it can't roll corrupted" % str(slot.get("species")))


# --- config profiles ---------------------------------------------------------

## 21 profiles: each non-Uptime stat pair (up, down) once, plus one neutral "balanced" (up/down null).
func _validate_profiles(raw: Variant) -> void:
	config_profiles = _index(raw, "config_profiles")
	var battle_stats := Array(STATS).slice(1)  # everything except uptime
	var seen_pairs := {}
	for id: String in config_profiles:
		var p: Dictionary = config_profiles[id]
		var where := "config_profiles › " + id
		_string(p, "name", where)
		var up: Variant = p.get("up")
		var down: Variant = p.get("down")
		if up == null and down == null:
			continue
		if not up in battle_stats or not down in battle_stats:
			_err(where, "'up' and 'down' must both be null (neutral) or one of: %s" % ", ".join(PackedStringArray(battle_stats)))
		elif up == down:
			_err(where, "'up' and 'down' are the same stat; use null for a neutral profile")
		elif seen_pairs.has([up, down]):
			_err(where, "same up/down pair as '%s'" % seen_pairs[[up, down]])
		else:
			seen_pairs[[up, down]] = id
	if typeof(raw) == TYPE_ARRAY and config_profiles.size() != 21:
		_err("config_profiles", "expected 21 profiles, found %d" % config_profiles.size())


# --- moves -------------------------------------------------------------------

## Optional "fx": the move's battle effect, a list of steps (see scripts/battle/ui/battle_fx.gd).
func _validate_fx(m: Dictionary, where: String) -> void:
	if not m.has("fx"):
		return
	var fx: Variant = m["fx"]
	if typeof(fx) != TYPE_ARRAY:
		_err(where, "'fx' must be a list of steps")
		return
	for i in fx.size():
		var sw := "%s › fx[%d]" % [where, i]
		var step: Variant = fx[i]
		if typeof(step) != TYPE_DICTIONARY:
			_err(sw, "each fx step must be an object like {\"kind\": \"burst\"}")
			continue
		_one_of(step, "kind", sw, BattleFx.KINDS)
		if step.has("glyph") and not String(step["glyph"]) in BattleFx.GLYPHS:
			_err(sw, "unknown glyph '%s' (allowed: %s)" % [str(step["glyph"]), ", ".join(BattleFx.GLYPHS)])
		if step.has("on") and not String(step["on"]) in ["user", "target"]:
			_err(sw, "'on' must be \"user\" or \"target\"")
		if step.has("color"):
			var c := String(step["color"])
			if c != "type" and not Color.html_is_valid(c):
				_err(sw, "'color' must be \"type\" or a hex color like \"#ff8800\", not '%s'" % c)


func _validate_move(m: Dictionary, where: String) -> void:
	_string(m, "name", where)
	_string(m, "description", where)
	_one_of(m, "type", where, types.keys() + ["none"])  # "none" = typeless (Force Quit)
	var category_ok := _one_of(m, "category", where, CATEGORIES)
	if _int(m, "power", where, 0, 250) and category_ok:
		var is_status: bool = m["category"] == "status"
		if is_status and m["power"] != 0:
			_err(where, "status moves must have power 0")
		elif not is_status and m["power"] == 0:
			_err(where, "damaging moves need power above 0")
	_int(m, "accuracy", where, 0, 100)  # 0 = never misses
	_int(m, "max_pp", where, 1, 64)
	_int(m, "priority", where, -7, 7)
	_validate_fx(m, where)
	var params := _effect(m, where, MOVE_EFFECTS)
	if params.is_empty():
		return
	var ew := where + " › effect"
	match m["effect"]["id"]:
		"status_chance":
			_one_of(params, "status", ew, STATUSES)
			_int(params, "chance", ew, 1, 100)
		"stat_change":
			_one_of(params, "target", ew, ["self", "foe"])
			_int(params, "chance", ew, 1, 100)
			var changes: Variant = params.get("changes")
			if typeof(changes) != TYPE_DICTIONARY or changes.is_empty():
				_err(ew, "'changes' must be an object like {\"throughput\": 1}")
			else:
				for stat: String in changes:
					if not stat in STAGE_STATS:
						_err(ew, "can't change stat '%s' (allowed: %s)" % [stat, ", ".join(STAGE_STATS)])
					elif not _is_int(changes[stat]) or int(changes[stat]) == 0 or absi(int(changes[stat])) > 6:
						_err(ew, "'%s' change must be a whole number from -6 to 6, not 0" % stat)
		"drain", "recoil", "heal":
			_fraction(params, "fraction", ew)
		"multi_hit":
			if _int(params, "min", ew, 1, 10) and _int(params, "max", ew, 1, 10) and params["min"] > params["max"]:
				_err(ew, "'min' can't be greater than 'max'")


# --- items -------------------------------------------------------------------

func _validate_item(it: Dictionary, where: String) -> void:
	_string(it, "name", where)
	_string(it, "description", where)
	_one_of(it, "pocket", where, POCKETS)
	_int(it, "price", where, 0, 999999)
	var params := _effect(it, where, ITEM_EFFECTS)
	if params.is_empty():
		return
	var ew := where + " › effect"
	match it["effect"]["id"]:
		"heal_uptime":
			_int(params, "amount", ew, 1, 999)
		"revive":
			_fraction(params, "fraction", ew)
		"repel":
			_int(params, "steps", ew, 1, 9999)
		"capture":
			if not _is_number(params.get("bonus")) or float(params["bonus"]) <= 0.0:
				_err(ew, "'bonus' must be a number above 0")


# --- species -----------------------------------------------------------------

## Optional "corrupted" block (2026-11-15): how this species looks and fights while corrupted. Malware lines are
## Ransom's own builds and can never be corrupted.
func _validate_corrupted(s: Dictionary, where: String) -> void:
	var c: Variant = s["corrupted"]
	if typeof(c) != TYPE_DICTIONARY:
		_err(where, "must be an object")
		return
	if "malware" in s.get("types", []):
		_err(where, "Malware lines can't be corrupted (Ransom built them)")
	_string(c, "name_prefix", where)
	var add := String(c.get("add_type", "")).to_lower()
	if not types.has(add):
		_err(where, "'add_type' must be a type (e.g. Malware)")
	if c.has("sprite_front") and typeof(c["sprite_front"]) != TYPE_STRING:
		_err(where, "'sprite_front' must be a path")
	var mods: Variant = c.get("stat_mods", {})
	if typeof(mods) != TYPE_DICTIONARY:
		_err(where, "'stat_mods' must be an object of stat -> multiplier")
	else:
		for stat: Variant in mods:
			var v: Variant = mods[stat]
			if not stat in STATS or stat == "uptime":
				_err(where, "can't modify stat '%s'" % str(stat))
			elif not (typeof(v) == TYPE_FLOAT or typeof(v) == TYPE_INT) or float(v) < 0.5 or float(v) > 2.0:
				_err(where, "'%s' multiplier must be 0.5 to 2.0" % str(stat))


func _validate_species(s: Dictionary, where: String) -> void:
	_string(s, "name", where)
	if typeof(s.get("demo")) != TYPE_BOOL:
		_err(where, "'demo' must be true or false (in the Acts 1-2 demo?)")
	if s.has("corrupted"):
		_validate_corrupted(s, where + " › corrupted")
	_one_of(s, "growth_rate", where, GROWTH_RATES)
	_int(s, "catch_rate", where, 1, 255)
	_int(s, "base_exp", where, 1, 400)

	var t: Variant = s.get("types")
	if typeof(t) != TYPE_ARRAY or t.size() < 1 or t.size() > 2:
		_err(where, "'types' must be a list of 1 or 2 types")
	else:
		for type_id: Variant in t:
			if not types.has(type_id):
				_err(where, "unknown type '%s'" % str(type_id))
		if t.size() == 2 and t[0] == t[1]:
			_err(where, "'types' lists the same type twice")

	var stats: Variant = s.get("base_stats")
	if typeof(stats) != TYPE_DICTIONARY:
		_err(where, "'base_stats' must be an object with %s" % ", ".join(STATS))
	else:
		for stat in STATS:
			_int(stats, stat, where + " › base_stats", 1, 255)
		for stat: String in stats:
			if not stat in STATS:
				_err(where + " › base_stats", "unknown stat '%s'" % stat)

	var logs: Variant = s.get("log_yield")
	if typeof(logs) != TYPE_DICTIONARY or logs.is_empty():
		_err(where, "'log_yield' must be an object like {\"compute\": 1}")
	else:
		var total := 0
		for stat: String in logs:
			if not stat in STATS:
				_err(where + " › log_yield", "unknown stat '%s'" % stat)
			elif _int(logs, stat, where + " › log_yield", 1, 3):
				total += int(logs[stat])
		if total > 3:
			_err(where + " › log_yield", "total is %d, max is 3" % total)

	if s.has("art_pending") and typeof(s["art_pending"]) != TYPE_BOOL:
		_err(where, "'art_pending' must be true or false (true = no sprite sheet yet; a placeholder is drawn)")
	if s.has("legendary") and typeof(s["legendary"]) != TYPE_BOOL:
		_err(where, "'legendary' must be true or false")
	if s.has("art"):
		var art: Variant = s["art"]
		if typeof(art) != TYPE_DICTIONARY:
			_err(where, "'art' must be an object like {\"flip_back\": true}")
		elif art.has("flip_back") and typeof(art["flip_back"]) != TYPE_BOOL:
			_err(where + " › art", "'flip_back' must be true or false")
	var learnset: Variant = s.get("learnset")
	if typeof(learnset) != TYPE_ARRAY or learnset.is_empty():
		_err(where, "'learnset' must be a non-empty list")
	else:
		for i in learnset.size():
			var lw := "%s › learnset[%d]" % [where, i]
			var entry: Variant = learnset[i]
			if typeof(entry) != TYPE_DICTIONARY:
				_err(lw, "must be an object like {\"level\": 1, \"move\": \"bump\"}")
				continue
			_int(entry, "level", lw, 1, 100)
			if not moves.has(entry.get("move")):
				_err(lw, "unknown move '%s'" % str(entry.get("move")))

	var evolutions: Variant = s.get("evolutions")
	if typeof(evolutions) != TYPE_ARRAY:
		_err(where, "'evolutions' must be a list (use [] for none)")
		return
	for i in evolutions.size():
		var ew := "%s › evolutions[%d]" % [where, i]
		var evo: Variant = evolutions[i]
		if typeof(evo) != TYPE_DICTIONARY:
			_err(ew, "must be an object")
			continue
		var target: Variant = evo.get("to")
		if not species.has(target):
			_err(ew, "unknown target species '%s'" % str(target))
		elif target == s.get("id"):
			_err(ew, "a Forgeling can't upgrade into itself")
		if not _one_of(evo, "trigger", ew, EVOLUTION_TRIGGERS.keys()):
			continue
		match evo["trigger"]:
			"level":
				_int(evo, "level", ew, 2, 100)
			"item":
				var item_id: Variant = evo.get("item")
				if not items.has(item_id):
					_err(ew, "unknown item '%s'" % str(item_id))
				elif items[item_id].get("effect", {}).get("id") != "evolve":
					_err(ew, "item '%s' doesn't have the 'evolve' effect" % item_id)
			"flag":
				_string(evo, "flag", ew)
			"cert":
				_int(evo, "certs", ew, 1, 8)

	var cmdb: Variant = s.get("cmdb")
	if typeof(cmdb) != TYPE_DICTIONARY:
		_err(where, "'cmdb' must be an object with 'category' and 'entry'")
	else:
		_string(cmdb, "category", where + " › cmdb")
		_string(cmdb, "entry", where + " › cmdb")


# --- helpers -----------------------------------------------------------------

## Turns a list of records into {id: record}, flagging bad or duplicate ids.
func _index(list: Variant, file: String) -> Dictionary:
	var out := {}
	if typeof(list) != TYPE_ARRAY:
		_err(file, "%s.json is missing or isn't a list" % file)
		return out
	var id_pattern := RegEx.create_from_string("^[a-z0-9_]+$")
	for i in list.size():
		var rec: Variant = list[i]
		var where := "%s[%d]" % [file, i]
		if typeof(rec) != TYPE_DICTIONARY:
			_err(where, "must be an object")
			continue
		var id: Variant = rec.get("id")
		if typeof(id) != TYPE_STRING or id_pattern.search(id) == null:
			_err(where, "'id' must be lower_snake_case")
		elif out.has(id):
			_err(where, "duplicate id '%s'" % id)
		else:
			out[id] = rec
	return out


## Checks {"effect": {"id": ..., "params": {...}}}. Returns params, or {} if unusable.
func _effect(rec: Dictionary, where: String, allowed: Dictionary) -> Dictionary:
	var effect: Variant = rec.get("effect")
	if typeof(effect) != TYPE_DICTIONARY:
		_err(where, "'effect' must be an object with 'id' and 'params'")
		return {}
	if not _one_of(effect, "id", where + " › effect", allowed.keys()):
		return {}
	var params: Variant = effect.get("params")
	if typeof(params) != TYPE_DICTIONARY:
		_err(where + " › effect", "'params' must be an object (use {} for none)")
		return {}
	var ok := true
	for key: String in allowed[effect["id"]]:
		if not params.has(key):
			_err(where + " › effect", "'%s' needs param '%s'" % [effect["id"], key])
			ok = false
	if not ok:
		return {}
	# Non-empty marker so effects with no params still count as valid.
	return params if not params.is_empty() else {"_": true}


func _string(rec: Dictionary, field: String, where: String) -> bool:
	var v: Variant = rec.get(field)
	if typeof(v) != TYPE_STRING or (v as String).strip_edges().is_empty():
		_err(where, "'%s' must be non-empty text" % field)
		return false
	return true


func _int(rec: Dictionary, field: String, where: String, lo: int, hi: int) -> bool:
	var v: Variant = rec.get(field)
	if not _is_int(v):
		_err(where, "'%s' must be a whole number" % field)
		return false
	if v < lo or v > hi:
		_err(where, "'%s' is %d, must be %d to %d" % [field, int(v), lo, hi])
		return false
	return true


func _fraction(rec: Dictionary, field: String, where: String) -> bool:
	var v: Variant = rec.get(field)
	if not _is_number(v) or float(v) <= 0.0 or float(v) > 1.0:
		_err(where, "'%s' must be a number above 0 and at most 1" % field)
		return false
	return true


func _one_of(rec: Dictionary, field: String, where: String, allowed: Variant) -> bool:
	var v: Variant = rec.get(field)
	if typeof(v) != TYPE_STRING or not v in allowed:
		_err(where, "'%s' is %s, must be one of: %s" % [field, JSON.stringify(v), ", ".join(PackedStringArray(allowed))])
		return false
	return true


static func _is_number(v: Variant) -> bool:
	return typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT


static func _is_int(v: Variant) -> bool:
	return typeof(v) == TYPE_INT or (typeof(v) == TYPE_FLOAT and is_equal_approx(v, roundf(v)))


func _err(where: String, msg: String) -> void:
	errors.append("%s: %s" % [where, msg])


# --- feedback ----------------------------------------------------------------

## data/feedback.json: the relay endpoint ("" = not set up yet; otherwise https://...), message limits, categories.
func _validate_feedback(raw: Variant) -> void:
	if typeof(raw) != TYPE_DICTIONARY:
		_err("feedback", "must be an object")
		return
	feedback = raw
	var endpoint: Variant = raw.get("endpoint")
	if typeof(endpoint) != TYPE_STRING or not (String(endpoint).is_empty() or String(endpoint).begins_with("https://")):
		_err("feedback", "'endpoint' must be \"\" (not set up) or an https:// URL")
	if _int(raw, "min_message", "feedback", 1, 100) and _int(raw, "max_message", "feedback", 100, 5000):
		if int(raw["min_message"]) >= int(raw["max_message"]):
			_err("feedback", "'min_message' must be less than 'max_message'")
	var categories: Variant = raw.get("categories")
	if typeof(categories) != TYPE_ARRAY or categories.is_empty():
		_err("feedback", "'categories' must be a non-empty list")


# --- demo roster -----------------------------------------------------------------

## GDD demo = Acts 1-2. Every species has "demo": true/false; encounter tables in the Acts 1-2 areas may only use
## demo species, plus the expansion creatures listed as pending_candidates (waiting for Brandon's approval).
func _validate_demo_roster(raw: Variant) -> void:
	demo_roster = {}
	if typeof(raw) != TYPE_DICTIONARY or typeof(raw.get("act_1_2_areas")) != TYPE_ARRAY:
		_err("demo_roster", "must list 'act_1_2_areas'")
		return
	demo_roster = raw
	var pending := {}
	for c: Variant in raw.get("pending_candidates", []):
		var id := String(c.get("species", "")) if typeof(c) == TYPE_DICTIONARY else ""
		if not species.has(id):
			_err("demo_roster › pending_candidates", "unknown species '%s'" % id)
		elif species[id].get("demo", false):
			_err("demo_roster › pending_candidates", "'%s' is already demo: true; take it off the list" % id)
		pending[id] = true
	for area: Variant in raw["act_1_2_areas"]:
		for zone: Variant in encounters.get(area, {}).get("zones", {}).values():
			for slot: Variant in zone:
				var id := String(slot.get("species", ""))
				if species.has(id) and not species[id].get("demo", false) and not pending.has(id):
					_err("encounters › %s" % area, "'%s' isn't in the demo roster (demo: false) and isn't a pending candidate" % id)


# --- tickets and Kudos ---------------------------------------------------------

## data/tickets.json: a list of tickets {id, number (0-9999, unique), title, from, priority (urgent/high/medium/low),
## category, text (the ticket body), how (optional tip), goal (a Progress condition), goal_text, resolved
## (optional line when it closes), reward {credits, items: {id: count}}, opens_when (optional condition: the ticket
## opens by itself; otherwise dialogue "open_ticket" opens it)}.
func _validate_tickets(raw: Variant) -> void:
	tickets = _index(raw, "tickets")
	var numbers := {}
	for id: String in tickets:
		var t: Dictionary = tickets[id]
		var where := "tickets › " + id
		for field in ["title", "from", "category", "text", "goal_text"]:
			_string(t, field, where)
		for field in ["how", "resolved"]:
			if t.has(field):
				_string(t, field, where)
		_one_of(t, "priority", where, Progress.PRIORITIES)
		if String(t.get("title", "")).length() > 28:
			_err(where, "'title' is longer than 28 letters (the TICKETS list cuts it off)")
		if _int(t, "number", where, 0, 9999):
			if numbers.has(int(t["number"])):
				_err(where, "ticket number %d is already used by '%s'" % [int(t["number"]), numbers[int(t["number"])]])
			numbers[int(t["number"])] = id
		_validate_condition(t.get("goal"), where + " › goal")
		if t.has("opens_when"):
			_validate_condition(t["opens_when"], where + " › opens_when")
		var reward: Variant = t.get("reward", {})
		if typeof(reward) != TYPE_DICTIONARY:
			_err(where, "'reward' must be an object")
			continue
		if reward.has("credits"):
			_int(reward, "credits", where + " › reward", 0, 99999)
		var reward_items: Variant = reward.get("items", {})
		if typeof(reward_items) != TYPE_DICTIONARY:
			_err(where, "'reward.items' must be an object of item id -> count")
			continue
		for item_id: String in reward_items:
			if not items.has(item_id):
				_err(where + " › reward", "unknown item '%s'" % item_id)
			else:
				_int(reward_items, item_id, where + " › reward", 1, 99)


## data/kudos.json: a list of {id, name, tier (a rewards.json tier), text, from (optional), goal (a Progress condition)}.
func _validate_kudos(raw: Variant) -> void:
	kudos = _index(raw, "kudos")
	for id: String in kudos:
		var where := "kudos › " + id
		_string(kudos[id], "name", where)
		_string(kudos[id], "text", where)
		_one_of(kudos[id], "tier", where, rewards.get("tiers", {}).keys())
		if kudos[id].has("from"):
			_string(kudos[id], "from", where)
		_validate_condition(kudos[id].get("goal"), where + " › goal")


## data/rewards.json: {default_from, tiers {id: {name, points, color, dark}}, ranks [{id, name, kp}] in rising kp
## order from 0, store [{id, tab, name, text, cost, rank, item+qty (items tab) | color (lanyards)}]}.
const STORE_TABS: PackedStringArray = ["swag", "perks", "items"]

func _validate_rewards(raw: Variant) -> void:
	rewards = {}
	if typeof(raw) != TYPE_DICTIONARY:
		_err("rewards", "rewards.json is missing or isn't an object")
		return
	rewards = raw.duplicate(true)
	_string(rewards, "default_from", "rewards")
	var tiers: Variant = rewards.get("tiers")
	if typeof(tiers) != TYPE_DICTIONARY or tiers.is_empty():
		_err("rewards", "'tiers' must be an object of tiers")
		rewards["tiers"] = {}
	else:
		for t: String in tiers:
			var where := "rewards › tiers › " + t
			_string(tiers[t], "name", where)
			_int(tiers[t], "points", where, 1, 100)
			for c in ["color", "dark"]:
				if not Color.html_is_valid(String(tiers[t].get(c, ""))):
					_err(where, "'%s' must be a hex color" % c)
	var ranks: Variant = rewards.get("ranks")
	var rank_ids := []
	if typeof(ranks) != TYPE_ARRAY or ranks.is_empty():
		_err("rewards", "'ranks' must be a list")
		rewards["ranks"] = []
	else:
		var last := -1
		for i in ranks.size():
			var where := "rewards › ranks[%d]" % i
			_string(ranks[i], "id", where)
			_string(ranks[i], "name", where)
			if _int(ranks[i], "kp", where, 0, 9999):
				if int(ranks[i]["kp"]) <= last or (i == 0 and int(ranks[i]["kp"]) != 0):
					_err(where, "ranks start at 0 KP and go up")
				last = int(ranks[i]["kp"])
			rank_ids.append(String(ranks[i].get("id", "")))
	var store := _index(rewards.get("store"), "rewards › store")
	for id: String in store:
		var e: Dictionary = store[id]
		var where := "rewards › store › " + id
		_one_of(e, "tab", where, STORE_TABS)
		_string(e, "name", where)
		_string(e, "text", where)
		_int(e, "cost", where, 1, 999)
		_one_of(e, "rank", where, rank_ids)
		if e.get("tab") == "items":
			if not items.has(String(e.get("item", ""))):
				_err(where, "unknown item '%s'" % e.get("item"))
			_int(e, "qty", where, 1, 99)
		if e.has("color") and not Color.html_is_valid(String(e["color"])):
			_err(where, "'color' must be a hex color")
	rewards["store"] = store


func _validate_condition(cond: Variant, where: String) -> void:
	if typeof(cond) != TYPE_DICTIONARY or cond.is_empty():
		_err(where, "must be a condition like {\"flag\": \"x\"} or {\"stat\": \"caught\", \"at_least\": 1}")
		return
	for key: String in cond:
		if not key in Progress.CONDITION_KEYS:
			_err(where, "unknown condition '%s' (use: %s)" % [key, ", ".join(Progress.CONDITION_KEYS)])
	if cond.has("flag"):
		_string(cond, "flag", where)
	for key in ["any_flags", "all_flags"]:
		if cond.has(key) and (typeof(cond[key]) != TYPE_ARRAY or cond[key].is_empty()):
			_err(where, "'%s' must be a list of flags" % key)
	if cond.has("stat"):
		_one_of(cond, "stat", where, Progress.STATS)
		_int(cond, "at_least", where, 1, 99999)
	elif cond.has("at_least"):
		_err(where, "'at_least' goes with 'stat'")
	for key in ["certs", "stack_size", "cmdb_caught"]:
		if cond.has(key):
			_int(cond, key, where, 1, 999)
	if cond.has("tickets_closed"):
		if typeof(cond["tickets_closed"]) != TYPE_ARRAY or cond["tickets_closed"].is_empty():
			_err(where, "'tickets_closed' must be a list of ticket ids")
		else:
			for id: Variant in cond["tickets_closed"]:
				if not tickets.has(String(id)):
					_err(where, "unknown ticket '%s'" % id)


# --- goals ---------------------------------------------------------------------

## data/goals.json: {"goals": [{id, text, done_when, starts_when?, start?, wait_in?, maps, nudges?}]} (see Goals).
## Dialogue ids must exist; map ids are checked by tests (maps load lazily).
func _validate_goals(raw: Variant) -> void:
	goals = []
	if typeof(raw) != TYPE_DICTIONARY or typeof(raw.get("goals")) != TYPE_ARRAY:
		_err("goals", "must be {\"goals\": [...]}")
		return
	var seen := {}
	for g: Variant in raw["goals"]:
		if typeof(g) != TYPE_DICTIONARY:
			_err("goals", "each goal must be an object")
			continue
		var where := "goals › " + String(g.get("id", "?"))
		if not _string(g, "id", where) or not _string(g, "text", where):
			continue
		if seen.has(g["id"]):
			_err(where, "duplicate goal id")
		seen[g["id"]] = true
		_validate_condition(g.get("done_when"), where + " › done_when")
		if g.has("starts_when"):
			_validate_condition(g["starts_when"], where + " › starts_when")
		var refs: Array = g.get("nudges", []).duplicate()
		if g.has("start"):
			refs.append(g["start"])
		if g.get("nudges", []).size() > Goals.NUDGE_AT.size():
			_err(where, "at most %d nudges" % Goals.NUDGE_AT.size())
		for id: Variant in refs:
			if not dialogues.has(String(id)):
				_err(where, "unknown dialogue '%s'" % id)
		for key in ["maps", "wait_in"]:
			if g.has(key) and typeof(g[key]) != TYPE_ARRAY:
				_err(where, "'%s' must be a list of map ids" % key)
		goals.append(g)


# --- level caps ----------------------------------------------------------------

## data/level_caps.json: "caps" = 9 levels (0..8 Certifications held), each 1..100 and never going down.
func _validate_level_caps(raw: Variant) -> void:
	level_caps = []
	if typeof(raw) != TYPE_DICTIONARY or typeof(raw.get("caps")) != TYPE_ARRAY or raw["caps"].size() != 9:
		_err("level_caps", "'caps' must list 9 levels: 0 through 8 Certifications")
		return
	var last := 0
	for i in 9:
		var v: Variant = raw["caps"][i]
		if not _is_int(v) or int(v) < 1 or int(v) > 100:
			_err("level_caps", "caps[%d] must be a level 1-100" % i)
			return
		if int(v) < last:
			_err("level_caps", "caps[%d] is lower than the one before it" % i)
		last = int(v)
		level_caps.append(int(v))


# --- demo end ------------------------------------------------------------------

## data/whats_new.json: "updates", newest first, each {id (unique), label, entries: [{tag, text, credit?}]}.
## An unknown tag is only a warning: the screen draws it gray (WhatsNew.tag_color).
func _validate_whats_new(raw: Variant) -> void:
	whats_new = {"updates": []}
	if typeof(raw) != TYPE_DICTIONARY or typeof(raw.get("updates")) != TYPE_ARRAY:
		_err("whats_new", "must be an object with an 'updates' list")
		return
	whats_new = raw
	var ids := {}
	for u: Variant in raw["updates"]:
		if typeof(u) != TYPE_DICTIONARY:
			_err("whats_new", "each update must be an object")
			continue
		var id := str(u.get("id", ""))
		if id.is_empty() or ids.has(id):
			_err("whats_new", "update id '%s' is missing or used twice" % id)
		ids[id] = true
		var where := "whats_new › " + id
		_string(u, "label", where)
		var entries: Variant = u.get("entries")
		if typeof(entries) != TYPE_ARRAY or entries.is_empty() or entries.size() > WhatsNew.MAX_ENTRIES:
			_err(where, "'entries' must list 1 to %d changes" % WhatsNew.MAX_ENTRIES)
			continue
		for e: Variant in entries:
			if typeof(e) != TYPE_DICTIONARY:
				_err(where, "each entry must be {tag, text, credit?}")
				continue
			var text: Variant = e.get("text")
			if typeof(text) != TYPE_STRING or String(text).is_empty() or String(text).length() > WhatsNew.MAX_TEXT:
				_err(where, "entry text must be one sentence up to %d characters" % WhatsNew.MAX_TEXT)
			if typeof(e.get("tag")) != TYPE_STRING:
				_err(where, "entry tag must be text (NEW, UI, BALANCE, MOVES, AI)")
			elif not WhatsNew.TAG_COLORS.has(String(e["tag"]).to_upper()):
				push_warning("%s: unknown tag '%s' shows gray" % [where, e["tag"]])
			if e.has("credit") and (typeof(e["credit"]) != TYPE_STRING or String(e["credit"]).length() > WhatsNew.MAX_TEXT):
				_err(where, "entry credit must be a short line of text")


## data/demo_end.json: "card" (lines shown big, in order), "credits" ([role, name] pairs), "thanks" (last line).
func _validate_demo_end(raw: Variant) -> void:
	demo_end = {}
	if typeof(raw) != TYPE_DICTIONARY:
		_err("demo_end", "must be an object")
		return
	demo_end = raw
	if typeof(raw.get("card")) != TYPE_ARRAY or raw["card"].is_empty():
		_err("demo_end", "'card' must list at least one line")
	var credits: Variant = raw.get("credits")
	if typeof(credits) != TYPE_ARRAY:
		_err("demo_end", "'credits' must be a list of [role, name]")
	else:
		for c: Variant in credits:
			if typeof(c) != TYPE_ARRAY or c.size() != 2:
				_err("demo_end › credits", "%s must be [role, name]" % str(c))
	_string(raw, "thanks", "demo_end")


# --- region map ----------------------------------------------------------------

const REGION_KINDS: PackedStringArray = ["town", "route", "wild", "dungeon", "locked"]

## data/region_map.json: places on the phone's map (x 0-288, y 0-136), the roads between them, and which maps
## belong to each place. A map may belong to only one place.
func _validate_region_map(raw: Variant) -> void:
	region_map = {}
	if typeof(raw) != TYPE_DICTIONARY or typeof(raw.get("locations")) != TYPE_ARRAY:
		_err("region_map", "must be an object with a 'locations' list")
		return
	region_map = raw
	var ids := {}
	var owner := {}
	for i in raw["locations"].size():
		var loc: Variant = raw["locations"][i]
		var where := "region_map › locations[%d]" % i
		if typeof(loc) != TYPE_DICTIONARY:
			_err(where, "must be an object")
			continue
		_string(loc, "id", where)
		_string(loc, "name", where)
		_string(loc, "blurb", where)
		_one_of(loc, "kind", where, REGION_KINDS)
		_int(loc, "x", where, 0, 288)
		_int(loc, "y", where, 0, 136)
		if loc.has("label_at"):
			_one_of(loc, "label_at", where, PackedStringArray(["above", "below", "left", "right"]))
		var id := String(loc.get("id", ""))
		if ids.has(id):
			_err(where, "id '%s' is used twice" % id)
		ids[id] = true
		if typeof(loc.get("maps")) != TYPE_ARRAY:
			_err(where, "'maps' must be a list of map ids")
			continue
		for m: Variant in loc["maps"]:
			if owner.has(m):
				_err(where, "map '%s' already belongs to '%s'" % [m, owner[m]])
			owner[m] = id
	for key: String in ["links", "exits"]:
		if typeof(raw.get(key, [])) != TYPE_ARRAY:
			_err("region_map", "'%s' must be a list" % key)
			return
	for link: Variant in raw.get("links", []):
		if typeof(link) != TYPE_ARRAY or link.size() != 2 or not ids.has(link[0]) or not ids.has(link[1]):
			_err("region_map › links", "%s must be [place id, place id]" % str(link))
	for exit: Variant in raw.get("exits", []):
		if typeof(exit) != TYPE_DICTIONARY or not ids.has(exit.get("from", "")):
			_err("region_map › exits", "%s needs a 'from' place id" % str(exit))


# --- balance -----------------------------------------------------------------

## data/balance.json: EXP = base_exp * foe level / exp_divisor (x trainer_exp_bonus vs trainers);
## blacking out loses percent% of your credits, at most cap_base + cap_per_cert * certs earned.
func _validate_balance(raw: Variant) -> void:
	if typeof(raw) != TYPE_DICTIONARY:
		_err("balance", "must be an object")
		return
	balance = raw
	_int(raw, "starting_credits", "balance", 0, 999999)
	for field: String in ["exp_divisor", "trainer_exp_bonus"]:
		var v: Variant = raw.get(field)
		if not (typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT) or float(v) < 1.0 or float(v) > 20.0:
			_err("balance", "'%s' must be a number from 1 to 20" % field)
	_int(raw, "uptime_bonus", "balance", 0, 100)
	var rarity: Variant = raw.get("encounter_rarity")
	if typeof(rarity) != TYPE_DICTIONARY:
		_err("balance", "'encounter_rarity' must be an object of tier → weight")
	else:
		for tier: String in RARITY_TIERS:
			_int(rarity, tier, "balance › encounter_rarity", 1, 1000)
	var scaling: Variant = raw.get("exp_scaling")
	if typeof(scaling) != TYPE_DICTIONARY:
		_err("balance", "'exp_scaling' must be an object with power (0 = off) and offset")
	else:
		var power: Variant = scaling.get("power")
		if not (typeof(power) == TYPE_INT or typeof(power) == TYPE_FLOAT) or float(power) < 0.0 or float(power) > 5.0:
			_err("balance › exp_scaling", "'power' must be a number from 0 to 5")
		_int(scaling, "offset", "balance › exp_scaling", 0, 100)
	var curve: Variant = raw.get("damage")
	if typeof(curve) != TYPE_DICTIONARY:
		_err("balance", "'damage' must be an object with level_offset and divisor")
	else:
		_int(curve, "level_offset", "balance › damage", 0, 50)
		_int(curve, "divisor", "balance › damage", 20, 500)
	var loss: Variant = raw.get("loss_penalty")
	if typeof(loss) != TYPE_DICTIONARY:
		_err("balance", "'loss_penalty' must be an object")
		return
	_int(loss, "percent", "balance › loss_penalty", 0, 50)
	_int(loss, "cap_base", "balance › loss_penalty", 0, 100000)
	_int(loss, "cap_per_cert", "balance › loss_penalty", 0, 100000)
