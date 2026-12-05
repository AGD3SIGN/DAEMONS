extends RefCounted
## Prints one battle turn by turn: args = trainer, then species:level for the player team.


func run(args: PackedStringArray) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var team: Array[DaemonInstance] = []
	for a in args.slice(1):
		var p := a.split(":")
		team.append(DaemonInstance.create(p[0], int(p[1]), rng, 1))
	var tr: Dictionary = DataRegistry.trainers[args[0]]
	var foe: Array[DaemonInstance] = []
	for entry: Array in tr["team"]:
		foe.append(DaemonInstance.create(entry[0], int(entry[1]), rng, 2))
	for d in team + foe:
		print("%s Lv%d %s moves=%s" % [d.species_id, d.level, d.stats(), d.moves.map(func(m): return m["id"])])
	var state := BattleState.new(BattleSide.new("You", team), BattleSide.new("Foe", foe), rng, false)
	while not state.is_over() and state.turn < 60:
		for side in 2:
			if state.needs_switch[side]:
				BattleSim.forced_switch(state, side, BattleAI.choose_replacement(state, side, "basic" if side == 0 else tr["ai"]))
		for e in BattleSim.run_turn(state, BattleAI.choose_action(state, 0, "basic"), BattleAI.choose_action(state, 1, tr["ai"])):
			if e["type"] in ["move_used", "damage", "stat_changed", "fainted", "status_applied", "battle_end", "missed"]:
				var keep := {}
				for k in ["side", "move", "amount", "effectiveness", "stat", "stages", "status", "outcome", "daemon", "hp"]:
					if e.has(k):
						keep[k] = e[k]
				print(state.turn, " ", e["type"], " ", keep)
