extends GutTest
## Player feedback (2026-11-14): early fights forced ~10 minutes of grinding. 2026-11-15: "don't make it easier,
## just don't lose to one hit". Every trainer before Dana must be winnable on all three starter paths at the
## level a player reaches without grinding (no items, a basic-AI player that always uses its strongest attack,
## plus the partners you'd have caught by then), but the later ones must not be pushovers either.

const RIVAL := {"chipmunk": "pingo", "pingo": "glowbit", "glowbit": "chipmunk"}
## [trainer, starter level, partners [[species, level]...], min wins out of 40 on every path,
##  max average wins out of 40 across the three paths (40 = no ceiling)]
const FIGHTS := [
	["kevin_rival_1_%s", 5, [], 20, 40],  # the tutorial fight
	# 2026-12-04: levels below are what a player actually has on arrival without grinding (test_the_road_to_dana
	# measures them): the starter plus a Cablesnake caught on Route 1 that only fights when it leads.
	["intern_ian", 6, [], 0, 40],
	["sysadmin_sam", 7, [["cablesnake", 5]], 0, 40],
	["jogger_jo", 8, [["cablesnake", 5]], 0, 40],
	["tech_theo", 9, [["cablesnake", 6]], 0, 40],
	["tech_tina", 10, [["cablesnake", 7]], 0, 40],
	["dana", 11, [["cablesnake", 8]], 0, 40],
	# GDD order (2026-11-15): the Wi-Fi Dead Zone comes after Route 2, so Hal and Pete are met after Cert 1.
	["signal_hunter_hal", 14, [["cablesnake", 12], ["ramster", 11]], 10, 36],
	["phisher_pete", 14, [["cablesnake", 12], ["ramster", 11]], 16, 40],
	# Cert 2 (2026-11-16): Ping has smart AI and an all-Network team; starters have upgraded by Lv16. Pengwan learns
	# Tether (Mobile) and Munkboard learns Hotkey Macro (Software) at Lv17, so every path has a super-effective answer
	# without depending on a catch. Partners are plain Route 1/2 catches (no Pixelsier) on purpose.
	["ping_okoro", 18, [["cablesnake", 16], ["ramster", 15]], 12, 36],
]

## Forgelings that have upgraded by the fight's level (the Lv16 starter upgrades).
const UPGRADED := {"chipmunk": "munkboard", "pingo": "pengwan", "glowbit": "scriptfly"}


func _d(species: String, lvl: int, seed_value: int) -> DaemonInstance:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return DaemonInstance.create(species, lvl, rng, 1)


func _sim(player: Array[DaemonInstance], foe: Array[DaemonInstance], seed_value: int, tier: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var state := BattleState.new(BattleSide.new("You", player), BattleSide.new("Foe", foe), rng, false)
	while not state.is_over() and state.turn < 200:
		for side in 2:
			if state.needs_switch[side]:
				BattleSim.forced_switch(state, side, BattleAI.choose_replacement(state, side, "basic" if side == 0 else tier))
		var events := BattleSim.run_turn(state, BattleAI.choose_action(state, 0, "basic"), BattleAI.choose_action(state, 1, tier))
		if events.size() == 1 and events[0]["type"] == "invalid_action":
			break
	return state.outcome


func _wins(trainer: String, starter: String, lvl: int, partners: Array) -> int:
	var wins := 0
	for i in 40:
		var team: Array[DaemonInstance] = [_d(starter, lvl, i)]
		for j in partners.size():
			team.append(_d(partners[j][0], int(partners[j][1]), i + 100 * (j + 1)))
		var foe: Array[DaemonInstance] = []
		for entry: Array in DataRegistry.trainers[trainer]["team"]:
			foe.append(_d(entry[0], int(entry[1]), i + 300))
		if _sim(team, foe, i, DataRegistry.trainers[trainer]["ai"]) == "player_won":
			wins += 1
	return wins


func test_every_early_trainer_is_winnable_on_every_starter_path() -> void:
	var report := PackedStringArray()
	for fight: Array in FIGHTS:
		var line := "%-18s Lv%-3d" % [String(fight[0]).replace("_%s", ""), fight[1]]
		var total := 0
		for starter: String in ["chipmunk", "pingo", "glowbit"]:
			var trainer: String = fight[0] % RIVAL[starter] if "%s" in fight[0] else fight[0]
			var species: String = UPGRADED[starter] if int(fight[1]) >= 16 else starter
			var wins := _wins(trainer, species, int(fight[1]), fight[2])
			line += "  %-8s %2d/40" % [starter, wins]
			total += wins
			assert_gte(wins, int(fight[3]), "%s vs %s at Lv%d" % [starter, trainer, fight[1]])
		assert_lte(total / 3.0, float(fight[4]), "%s is a pushover (average %.1f/40)" % [fight[0], total / 3.0])
		report.append(line)
	gut.p("Early-game win rates (no items):\n" + "\n".join(report))


## "You shouldn't lose to one hit early on" (2026-11-15). The worst normal hit (no crit, top damage roll) from
## any wild Daemon or trainer before Dana must leave a full-Uptime starter standing at the level you meet it.
## Crits can still do it now and then; that's the risk that keeps fights tense.
const ONE_HIT_AREAS := [["onboarding_town", 5], ["route_1", 5], ["route_2", 12], ["wifi_dead_zone", 13]]


func _worst_hit(attacker: DaemonInstance, target: DaemonInstance) -> int:
	var a: Array[DaemonInstance] = [target]
	var b: Array[DaemonInstance] = [attacker]
	var state := BattleState.new(BattleSide.new("You", a), BattleSide.new("Foe", b), RandomNumberGenerator.new(), false)
	var worst := 0
	for slot: Dictionary in attacker.moves:
		var move := DataRegistry.get_move(slot["id"])
		if int(move.get("power", 0)) > 0:
			worst = maxi(worst, BattleSim.calc_damage(state, 1, move, false, BattleSim.ROLL_MAX))
	return worst


func test_nothing_early_one_shots_a_starter_without_a_crit() -> void:
	var foes := []  # [label, species, level, player level]
	for area: Array in ONE_HIT_AREAS:
		for zone: Array in DataRegistry.encounters[area[0]]["zones"].values():
			for e: Dictionary in zone:
				foes.append(["wild in " + area[0], e["species"], int(e["max"]), int(area[1])])
	for fight: Array in FIGHTS:
		for starter: String in RIVAL:
			var trainer: String = fight[0] % RIVAL[starter] if "%s" in fight[0] else fight[0]
			for entry: Array in DataRegistry.trainers[trainer]["team"]:
				foes.append([trainer, entry[0], int(entry[1]), int(fight[1])])
	for f: Array in foes:
		for starter: String in RIVAL:
			var me := _d(starter, int(f[3]), 1)
			var hit := _worst_hit(_d(f[1], int(f[2]), 2), me)
			assert_lt(hit, me.max_uptime(), "%s's Lv%d %s one-shots a Lv%d %s (%d >= %d)" % [f[0], f[2], f[1], f[3], starter, hit, me.max_uptime()])


## Ping's team is all Network (2026-11-16). Every upgraded starter must learn a move that hits Network
## super-effectively by Lv17, so no starter path depends on catching one particular counter.
func test_every_starter_line_can_hit_network_hard_before_ping() -> void:
	for species: String in ["munkboard", "pengwan", "scriptfly"]:
		var d := _d(species, 17, 1)
		var best := 0.0
		for slot: Dictionary in d.moves:
			var move := DataRegistry.get_move(slot["id"])
			if move["category"] != "status":
				best = maxf(best, DataRegistry.type_multiplier(move["type"], ["network"]))
		assert_eq(best, 2.0, "%s at Lv17 has no super-effective move against Network" % species)


## Dana's Department is all Hardware (2026-12-04). Every starter must learn a move that hits Hardware
## super-effectively by Lv8, before Patch Town, so no path needs a lucky catch to get past Desktop Support.
func test_every_starter_can_hit_hardware_hard_before_patch_town() -> void:
	for species: String in ["chipmunk", "pingo", "glowbit"]:
		var d := _d(species, 8, 1)
		var best := 0.0
		for slot: Dictionary in d.moves:
			var move := DataRegistry.get_move(slot["id"])
			if move["category"] != "status":
				best = maxf(best, DataRegistry.type_multiplier(move["type"], ["hardware"]))
		assert_eq(best, 2.0, "%s at Lv8 has no super-effective move against Hardware" % species)


## A Department ace may raise its defenses, but only one way (2026-12-04): Dana's Servurtle used to stack Shell
## Rack and Hot Swap, which walled every physical and special answer the player had at that level.
func test_department_aces_have_at_most_one_defense_setup_move() -> void:
	for trainer: String in ["dana", "ping_okoro"]:
		var team: Array = DataRegistry.trainers[trainer]["team"]
		var ace: Array = team[team.size() - 1]
		var d := _d(ace[0], int(ace[1]), 1)
		var setups := 0
		for slot: Dictionary in d.moves:
			var effect: Dictionary = DataRegistry.get_move(slot["id"])["effect"]
			if effect["id"] == "stat_change" and effect["params"]["target"] == "self":
				var changes: Dictionary = effect["params"]["changes"]
				if changes.has("hardening") or changes.has("encryption"):
					setups += 1
		assert_lte(setups, 1, "%s's Lv%d %s has %d defense setup moves" % [trainer, ace[1], ace[0], setups])


## "The first department is still quite hard unless you grind" (2026-12-04). Plays the real road: starter Lv5, the
## Kevin fight, a Cablesnake caught at Lv4, ROAD_WILD wild Route 1 fights (the lead alternates), then every trainer
## in order with a Help Desk heal before each, retrying a loss with the EXP kept. A button-masher with no items
## must win each fight on the first try at least ROAD_FLOOR times in ROAD_RUNS on every starter path, and the
## Department fights must not be pushovers on average.
const ROAD := ["intern_ian", "sysadmin_sam", "jogger_jo", "tech_theo", "tech_tina", "dana"]
const ROAD_WILD := 10
const ROAD_RUNS := 30
const ROAD_FLOOR := 6
const ROAD_CEILING := 26  # average first-try wins for tech_theo, tech_tina and dana


func test_the_road_to_dana_needs_no_grinding() -> void:
	var report := PackedStringArray()
	var totals := {}
	for starter: String in RIVAL:
		var first := {}
		var levels := {}
		for run in ROAD_RUNS:
			var rng := RandomNumberGenerator.new()
			rng.seed = run * 7919 + ROAD_WILD
			var me := DaemonInstance.create(starter, 5, rng, 1)
			var snake := DaemonInstance.create("cablesnake", 4, rng, 1)
			_road_fight([me], [[RIVAL[starter], 4]], false, "basic", rng)
			for i in ROAD_WILD:
				_road_fight([snake, me] if i % 2 == 1 else [me, snake], [_road_wild(rng)], true, "basic", rng)
			for t: String in ROAD:
				levels[t] = levels.get(t, 0) + me.level
				if _road_fight([me, snake], DataRegistry.trainers[t]["team"], false, DataRegistry.trainers[t]["ai"], rng) == 0:
					first[t] = first.get(t, 0) + 1
		var line := "%-9s" % starter
		for t: String in ROAD:
			var wins: int = first.get(t, 0)
			totals[t] = totals.get(t, 0) + wins
			line += "  %s Lv%.1f %2d/%d" % [t, levels[t] / float(ROAD_RUNS), wins, ROAD_RUNS]
			assert_gte(wins, ROAD_FLOOR, "%s path: %s won on the first try only %d/%d" % [starter, t, wins, ROAD_RUNS])
		report.append(line)
	for t: String in ["tech_theo", "tech_tina", "dana"]:
		assert_lte(totals[t] / 3.0, float(ROAD_CEILING), "%s is a pushover (average %.1f/%d)" % [t, totals[t] / 3.0, ROAD_RUNS])
	gut.p("Road to Dana, %d wild fights, first-try wins:\n%s" % [ROAD_WILD, "\n".join(report)])


func _road_wild(rng: RandomNumberGenerator) -> Array:
	var table: Array = DataRegistry.encounters["route_1"]["zones"]["cable_tangle"]
	var weights: Dictionary = DataRegistry.balance["encounter_rarity"]
	var total := 0
	for e: Dictionary in table:
		total += int(weights[e["rarity"]])
	var pick := rng.randi_range(1, total)
	for e: Dictionary in table:
		pick -= int(weights[e["rarity"]])
		if pick <= 0:
			return [e["species"], rng.randi_range(int(e["min"]), int(e["max"]))]
	return [table[0]["species"], int(table[0]["min"])]


## 0 if the first try wins, else how many tries were lost (up to 6, EXP kept between tries).
func _road_fight(list: Array, foe_list: Array, wild: bool, tier: String, rng: RandomNumberGenerator) -> int:
	var team: Array[DaemonInstance] = []
	team.assign(list)
	var losses := 0
	for attempt in 6:
		for d in team:
			d.heal_full()
		var foe: Array[DaemonInstance] = []
		for entry: Array in foe_list:
			foe.append(DaemonInstance.create(entry[0], int(entry[1]), rng, 2))
		var state := BattleState.new(BattleSide.new("You", team), BattleSide.new("Foe", foe), rng, wild)
		state.level_cap = int(DataRegistry.level_caps[0])
		while not state.is_over() and state.turn < 200:
			for side in 2:
				if state.needs_switch[side]:
					BattleSim.forced_switch(state, side, BattleAI.choose_replacement(state, side, "basic" if side == 0 else tier))
			var events := BattleSim.run_turn(state, BattleAI.choose_action(state, 0, "basic"), BattleAI.choose_action(state, 1, tier))
			if events.size() == 1 and events[0]["type"] == "invalid_action":
				break
		if state.outcome == "player_won":
			return losses
		losses += 1
	return losses
