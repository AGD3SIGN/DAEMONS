extends RefCounted
## Plays the road to the first Certification with the real battle sim, the way a player who doesn't grind would:
## starter Lv5, the Kevin fight, a Cablesnake caught on Route 1 at Lv4, W wild Route 1 fights (the lead alternates),
## then every trainer in map order with a Help Desk heal before each. A lost fight is retried (EXP kept).
## Prints, per trainer: the starter's average level on arrival and how often the FIRST try wins.

const RIVAL := {"chipmunk": "pingo", "pingo": "glowbit", "glowbit": "chipmunk"}
const ROAD := ["intern_ian", "sysadmin_sam", "jogger_jo", "tech_theo", "tech_tina", "dana"]
const RUNS := 30
var player_ai := "basic"
var lead_partner := false
var third := ""
var catch_lv := 4


func run(args: PackedStringArray) -> void:
	var walks: Array[int] = []
	lead_partner = "lead" in args
	catch_lv = 5 if "c5" in args else 4
	for a in args:
		if a.begins_with("+"):
			third = a.substr(1)
	if "smart" in args:
		player_ai = "smart"
	for a in args:
		if a.is_valid_int():
			walks.append(int(a))
	if walks.is_empty():
		walks = [0, 15, 30]
	for w in walks:
		print("--- %d wild fights on Route 1 ---" % w)
		for starter: String in RIVAL:
			var arrive := {}
			var first := {}
			var partner := {}
			for seed_value in RUNS:
				var rng := RandomNumberGenerator.new()
				rng.seed = seed_value * 7919 + w
				var me := DaemonInstance.create(starter, 5, rng, 1)
				var snake := DaemonInstance.create("cablesnake", catch_lv, rng, 1)
				var team := [me, snake]
				if third != "":
					team.append(DaemonInstance.create(third, catch_lv, rng, 1))
				_fight([me], [[RIVAL[starter], 4]], false, "basic", rng)
				for i in w:
					var lead: DaemonInstance = team[i % team.size()]
					var order := [lead]
					for d in team:
						if d != lead:
							order.append(d)
					_fight(order, [_wild(rng)], true, "basic", rng)
				for t: String in ROAD:
					arrive[t] = arrive.get(t, 0.0) + me.level
					partner[t] = partner.get(t, 0.0) + snake.level
					var tr: Dictionary = DataRegistry.trainers[t]
					var order := team.duplicate()
					if lead_partner and t in ["tech_theo", "tech_tina", "dana"]:
						order.reverse()
					if _fight(order, tr["team"], false, tr["ai"], rng) == 0:
						first[t] = first.get(t, 0) + 1
			var line := "%-9s" % starter
			for t: String in ROAD:
				var a: float = arrive[t] / RUNS
				line += "  %s Lv%.1f+%.1f %2d/%d" % [t.substr(0, 6), a, partner[t] / RUNS, first.get(t, 0), RUNS]
			print(line)


func _wild(rng: RandomNumberGenerator) -> Array:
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
	return ["dustbunny", 3]


## 0 if the first try wins, else the number of losses (retries up to 5 more times, keeping EXP).
func _fight(list: Array, foe_list: Array, wild: bool, tier: String, rng: RandomNumberGenerator) -> int:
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
					BattleSim.forced_switch(state, side, BattleAI.choose_replacement(state, side, player_ai if side == 0 else tier))
			var ev := BattleSim.run_turn(state, BattleAI.choose_action(state, 0, player_ai), BattleAI.choose_action(state, 1, tier))
			if ev.size() == 1 and ev[0]["type"] == "invalid_action":
				break
		if state.outcome == "player_won":
			return losses
		losses += 1
	return losses
