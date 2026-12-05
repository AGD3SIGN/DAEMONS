extends RefCounted
## Win rate out of 40 at fixed levels: args = trainer, ai tier for the player, then species:level...


func run(args: PackedStringArray) -> void:
	var wins := 0
	for i in 40:
		var rng := RandomNumberGenerator.new()
		rng.seed = i
		var team: Array[DaemonInstance] = []
		for a in args.slice(2):
			var p := a.split(":")
			team.append(DaemonInstance.create(p[0], int(p[1]), rng, 1))
		var tr: Dictionary = DataRegistry.trainers[args[0]]
		var foe: Array[DaemonInstance] = []
		for entry: Array in tr["team"]:
			foe.append(DaemonInstance.create(entry[0], int(entry[1]), rng, 2))
		var state := BattleState.new(BattleSide.new("You", team), BattleSide.new("Foe", foe), rng, false)
		while not state.is_over() and state.turn < 200:
			for side in 2:
				if state.needs_switch[side]:
					BattleSim.forced_switch(state, side, BattleAI.choose_replacement(state, side, args[1] if side == 0 else tr["ai"]))
			var ev := BattleSim.run_turn(state, BattleAI.choose_action(state, 0, args[1]), BattleAI.choose_action(state, 1, tr["ai"]))
			if ev.size() == 1 and ev[0]["type"] == "invalid_action":
				break
		if state.outcome == "player_won":
			wins += 1
	print("%s %s: %d/40" % [args[0], " ".join(args.slice(1)), wins])
