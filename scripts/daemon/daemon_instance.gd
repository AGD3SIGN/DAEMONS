class_name DaemonInstance
extends RefCounted
## One individual Daemon (caught, wild, or a trainer's): which species it is, how it was built,
## how trained it is, and its current condition. Pure data + rules, no nodes, so the battle sim
## and tests can use it directly. Species/move/profile data is read from DataRegistry.
##
## Methods that change level return a list of event dictionaries for the UI to play back:
##   {"type": "level_up", "level": 7, "stat_gains": {"uptime": 2, ...}}
##   {"type": "move_learned", "move": "heatsink_slam"}
##   {"type": "move_learn_pending", "move": "double_click"}   # 4 moves already; ask the player

const MAX_LEVEL := GrowthRate.MAX_LEVEL
const MAX_MOVES := 4
const MAX_BUILD_QUALITY := 15
const MAX_LOGS_PER_STAT := 64
const MAX_LOGS_TOTAL := 192
const STATS := DataValidator.STATS

var species_id: String = ""
var nickname: String = ""                 # "" = show the species name
var level: int = 1
var total_exp: int = 0                    # total exp earned, not exp into the current level
var current_uptime: int = 0
var status: String = ""                   # "" = healthy, else a status id (e.g. "infected")
var status_turns: int = 0                 # Standby: turns left before it wakes
var moves: Array[Dictionary] = []         # up to 4 of {"id": "ping", "pp": 35}
var build_quality: Dictionary = {}        # stat -> 0..15, hidden per-Daemon variance
var experience_logs: Dictionary = {}      # stat -> 0..64, total <= 192
var config_profile: String = "balanced"   # id from data/config_profiles.json
var original_trainer_id: int = 0
## Corrupted (2026-11-15): the same species in a glitched, hostile state, from Ransom's code pushed through the
## broken Hexforge. Only species with a "corrupted" block in species.json can be; never Malware lines. While
## corrupted it gains Malware as its second type, its stats shift by the block's stat_mods, and it's named
## "ERR::NAME". A Help Desk cleans it (GameState.clean).
var is_corrupted: bool = false


## Makes a fresh Daemon at a level: random Build Quality and Config Profile from rng,
## the last 4 moves it would know by that level, full Uptime.
static func create(p_species_id: String, p_level: int, rng: RandomNumberGenerator, p_ot_id: int = 0) -> DaemonInstance:
	var d := DaemonInstance.new()
	d.species_id = p_species_id
	d.level = clampi(p_level, 1, MAX_LEVEL)
	d.total_exp = GrowthRate.exp_for_level(d.growth_rate(), d.level)
	for stat in STATS:
		d.build_quality[stat] = rng.randi_range(0, MAX_BUILD_QUALITY)
		d.experience_logs[stat] = 0
	var profile_ids: Array = DataRegistry.config_profiles.keys()
	profile_ids.sort()  # independent of file order
	d.config_profile = profile_ids[rng.randi_range(0, profile_ids.size() - 1)]
	d.original_trainer_id = p_ot_id
	for move_id in d.default_moves():
		d.moves.append({"id": move_id, "pp": _max_pp(move_id)})
	d.current_uptime = d.max_uptime()
	return d


# --- identity ----------------------------------------------------------------

func species_data() -> Dictionary:
	return DataRegistry.get_species(species_id)


func display_name() -> String:
	if is_corrupted:
		return clean_name().to_upper().insert(0, String(corrupted_data().get("name_prefix", "ERR::")))
	return clean_name()


## The name without the ERR:: prefix (nickname, else species name).
func clean_name() -> String:
	return nickname if not nickname.is_empty() else String(species_data().get("name", species_id))


## The species' corrupted block ({} if this species can't be corrupted).
func corrupted_data() -> Dictionary:
	return species_data().get("corrupted", {})


static func can_be_corrupted(p_species_id: String) -> bool:
	var sp := DataRegistry.get_species(p_species_id)
	return sp.has("corrupted") and not "malware" in sp.get("types", [])


func growth_rate() -> String:
	return species_data().get("growth_rate", "medium_fast")


func types() -> Array:
	var base: Array = species_data().get("types", [])
	if not is_corrupted:
		return base
	var added := String(corrupted_data().get("add_type", "malware")).to_lower()
	return [base[0], added] if base[0] != added else [added]  # Malware becomes its second type


# --- stats -------------------------------------------------------------------

## DAEMONS stat formula (our own):
##   core   = floor((2*Base + 2*BQ + Logs/2) * L / 100)        BQ 0..15, Logs 0..64
##   Uptime = core + L + 12
##   Others = floor((core + 6) * profile / 100)                  profile = 110 / 100 / 95
@warning_ignore("integer_division")
func get_stat(stat: String) -> int:
	var base := int(species_data()["base_stats"][stat])
	var bq := int(build_quality.get(stat, 0))
	var logs := int(experience_logs.get(stat, 0))
	var core := (2 * base + 2 * bq + logs / 2) * level / 100
	if stat == "uptime":  # flat bonus from balance.json: big share of early Uptime, small share late
		return core + level + int(DataRegistry.balance.get("uptime_bonus", 12))
	var value := (core + 6) * profile_percent(stat) / 100
	if is_corrupted:
		value = floori(value * float(corrupted_data().get("stat_mods", {}).get(stat, 1.0)))
	return value


## 110 if the Config Profile boosts this stat, 95 if it lowers it, else 100.
func profile_percent(stat: String) -> int:
	var profile: Dictionary = DataRegistry.config_profiles.get(config_profile, {})
	if profile.get("up") == stat:
		return 110
	if profile.get("down") == stat:
		return 95
	return 100


func max_uptime() -> int:
	return get_stat("uptime")


func stats() -> Dictionary:
	var out := {}
	for stat in STATS:
		out[stat] = get_stat(stat)
	return out


func is_fainted() -> bool:
	return current_uptime <= 0


## Help Desk: full Uptime, no status, full PP.
func heal_full() -> void:
	current_uptime = max_uptime()
	status = ""
	status_turns = 0
	for slot in moves:
		slot["pp"] = _max_pp(slot["id"])


# --- exp & levels ------------------------------------------------------------

func exp_to_next_level() -> int:
	if level >= MAX_LEVEL:
		return 0
	return GrowthRate.exp_for_level(growth_rate(), level + 1) - total_exp


## Adds exp, levelling up as many times as it earns. Returns events (see top of file).
## `cap` is the level cap from your Certifications (GDD): EXP stops there and the overflow is thrown away.
func gain_exp(amount: int, cap: int = MAX_LEVEL) -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	cap = mini(cap, MAX_LEVEL)
	if level >= cap or amount <= 0:
		return events
	var rate := growth_rate()
	total_exp = mini(total_exp + amount, GrowthRate.exp_for_level(rate, cap))
	while level < cap and total_exp >= GrowthRate.exp_for_level(rate, level + 1):
		events.append_array(_level_up_once())
	return events


## Overclock Chip: exactly one level.
func level_up() -> Array[Dictionary]:
	return gain_exp(exp_to_next_level())


func _level_up_once() -> Array[Dictionary]:
	var before := stats()
	level += 1
	var after := stats()
	var gains := {}
	for stat in STATS:
		gains[stat] = after[stat] - before[stat]
	if not is_fainted():
		current_uptime = mini(current_uptime + gains["uptime"], after["uptime"])
	var events: Array[Dictionary] = [{"type": "level_up", "level": level, "stat_gains": gains}]
	for move_id in moves_learned_at(level):
		var learn := _try_learn(move_id)
		if not learn.is_empty():
			events.append(learn)
	return events


## Experience Logs from a defeated foe's log_yield. Caps: 64 per stat, 192 total.
func add_experience_logs(log_yield: Dictionary) -> void:
	for stat: String in log_yield:
		if not stat in STATS:
			continue
		var total := 0
		for v: Variant in experience_logs.values():
			total += int(v)
		var current := int(experience_logs.get(stat, 0))
		var add := mini(int(log_yield[stat]), mini(MAX_LOGS_PER_STAT - current, MAX_LOGS_TOTAL - total))
		if add > 0:
			experience_logs[stat] = current + add


# --- moves -------------------------------------------------------------------

func knows_move(move_id: String) -> bool:
	for slot in moves:
		if slot["id"] == move_id:
			return true
	return false


func moves_learned_at(at_level: int) -> PackedStringArray:
	var out := PackedStringArray()
	for entry: Dictionary in species_data().get("learnset", []):
		if int(entry["level"]) == at_level:
			out.append(entry["move"])
	return out


## The last 4 distinct moves learnable at or below the current level, in learn order. If that drops every
## own-type attack (2026-12-04: a coverage move could push Chipmunk's Heatsink Slam out), the newest own-type
## attack takes the place of the oldest move in the set, so trainer and wild Forgelings keep their typed hit.
func default_moves() -> PackedStringArray:
	var known := PackedStringArray()
	for entry: Dictionary in species_data().get("learnset", []):
		if int(entry["level"]) <= level and not entry["move"] in known:
			known.append(entry["move"])
	var picked := known.slice(maxi(0, known.size() - MAX_MOVES))
	if picked.size() < known.size() and not _has_typed_attack(picked):
		for i in range(known.size() - picked.size() - 1, -1, -1):
			if _has_typed_attack(PackedStringArray([known[i]])):
				picked.remove_at(0)
				picked.insert(0, known[i])
				break
	return picked


func _has_typed_attack(ids: PackedStringArray) -> bool:
	var my_types := types()
	for id in ids:
		var move := DataRegistry.get_move(id)
		if move.get("category", "status") != "status" and move.get("type", "") in my_types:
			return true
	return false


## Teaches a move. slot -1 = add to an empty slot; 0..3 = replace that slot.
## Returns false if the move is unknown, already known, or there's no room.
func learn_move(move_id: String, slot: int = -1) -> bool:
	if DataRegistry.get_move(move_id).is_empty() or knows_move(move_id):
		return false
	var entry := {"id": move_id, "pp": _max_pp(move_id)}
	if slot == -1:
		if moves.size() >= MAX_MOVES:
			return false
		moves.append(entry)
		return true
	if slot < 0 or slot >= moves.size():
		return false
	moves[slot] = entry
	return true


## Swaps two move slots (the order moves show in battle). Cycles stay with their move.
func swap_moves(a: int, b: int) -> bool:
	if a < 0 or b < 0 or a >= moves.size() or b >= moves.size() or a == b:
		return false
	var temp: Dictionary = moves[a]
	moves[a] = moves[b]
	moves[b] = temp
	return true


## Moves this Daemon has learned by its level (from its learnset) but doesn't have installed right
## now. Nothing is ever lost: a move you replace can be re-installed later from STACK > MOVES.
func relearnable_moves() -> PackedStringArray:
	var out := PackedStringArray()
	for entry: Dictionary in species_data().get("learnset", []):
		var id: String = entry["move"]
		if int(entry["level"]) <= level and not knows_move(id) and not id in out:
			out.append(id)
	return out


func _try_learn(move_id: String) -> Dictionary:
	if knows_move(move_id):
		return {}
	if learn_move(move_id):
		return {"type": "move_learned", "move": move_id}
	return {"type": "move_learn_pending", "move": move_id}


static func _max_pp(move_id: String) -> int:
	return int(DataRegistry.get_move(move_id).get("max_pp", 0))


# --- upgrading (evolution) ---------------------------------------------------

## Returns the species this Daemon would upgrade into for a trigger, or "" if none.
## trigger: "level" (after battle), "item" (pass item_id), "sync".
## The species this Forgeling upgrades into for `trigger` right now, or "". "flag" and "cert" read the story state
## (GameState flags / Certifications) unless `context` gives {"flags": {...}, "certs": n} (tests, the sim).
func check_evolution(trigger: String, item_id: String = "", context: Dictionary = {}) -> String:
	for evo: Dictionary in species_data().get("evolutions", []):
		if evo["trigger"] != trigger:
			continue
		match trigger:
			"level":
				if level >= int(evo["level"]):
					return evo["to"]
			"item":
				if evo["item"] == item_id:
					return evo["to"]
			"flag":
				var flags: Dictionary = context.get("flags", GameState.flags)
				if flags.get(evo["flag"], false):
					return evo["to"]
			"cert":
				var certs := int(context.get("certs", GameState.certifications.size()))
				if certs >= int(evo["certs"]):
					return evo["to"]
			"sync":
				return evo["to"]
	return ""


## Switches species. Damage taken carries over (a Daemon missing 10 Uptime is still missing 10).
func evolve(target_species: String) -> void:
	var old_max := max_uptime()
	species_id = target_species
	var new_max := max_uptime()
	if not is_fainted():
		current_uptime = clampi(current_uptime + new_max - old_max, 1, new_max)


# --- saving ------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {
		"species": species_id,
		"nickname": nickname,
		"level": level,
		"exp": total_exp,
		"uptime": current_uptime,
		"status": status,
		"status_turns": status_turns,
		"moves": moves.duplicate(true),
		"build_quality": build_quality.duplicate(),
		"experience_logs": experience_logs.duplicate(),
		"config_profile": config_profile,
		"ot_id": original_trainer_id,
		"corrupted": is_corrupted,
	}


## Rebuilds from to_dict() output (also after a JSON round trip, where numbers become floats).
## Returns null if the species no longer exists in the data.
static func from_dict(d: Dictionary) -> DaemonInstance:
	var species_id_value := String(d.get("species", ""))
	if DataRegistry.get_species(species_id_value).is_empty():
		return null
	var out := DaemonInstance.new()
	out.species_id = species_id_value
	out.nickname = String(d.get("nickname", ""))
	out.level = clampi(int(d.get("level", 1)), 1, MAX_LEVEL)
	out.total_exp = maxi(int(d.get("exp", 0)), GrowthRate.exp_for_level(out.growth_rate(), out.level))
	out.status = String(d.get("status", ""))
	out.status_turns = maxi(0, int(d.get("status_turns", 0)))
	var saved_bq: Dictionary = d.get("build_quality", {})
	var saved_logs: Dictionary = d.get("experience_logs", {})
	for stat in STATS:
		out.build_quality[stat] = clampi(int(saved_bq.get(stat, 0)), 0, MAX_BUILD_QUALITY)
		out.experience_logs[stat] = clampi(int(saved_logs.get(stat, 0)), 0, MAX_LOGS_PER_STAT)
	var profile := String(d.get("config_profile", "balanced"))
	out.config_profile = profile if DataRegistry.config_profiles.has(profile) else "balanced"
	out.original_trainer_id = int(d.get("ot_id", 0))
	out.is_corrupted = bool(d.get("corrupted", false)) and can_be_corrupted(species_id_value)
	for slot: Dictionary in d.get("moves", []):
		var move_id := String(slot.get("id", ""))
		if not DataRegistry.get_move(move_id).is_empty() and out.moves.size() < MAX_MOVES:
			out.moves.append({"id": move_id, "pp": clampi(int(slot.get("pp", 0)), 0, _max_pp(move_id))})
	out.current_uptime = clampi(int(d.get("uptime", 0)), 0, out.max_uptime())
	return out
