extends SceneTree
## Balance probes that use the real battle sim. Pick one with SIM (default road_sim):
##   godot --headless -s tools/balance/run.gd -- 0 10 20             road to Dana after 0/10/20 wild fights
##   godot --headless -s tools/balance/run.gd -- 10 smart lead +ramster c5
##       smart = the player uses the smart AI, lead = Cablesnake leads in the Department,
##       +<species> = a third Forgeling caught on Route 1, c5 = catches are Lv5 instead of Lv4
##   SIM=fixed godot --headless -s tools/balance/run.gd -- dana basic glowbit:12 cablesnake:9   wins out of 40
##   SIM=one_fight godot --headless -s tools/balance/run.gd -- dana glowbit:12 cablesnake:9     one battle, turn by turn
## The scripts are loaded after the autoloads exist (a -s script itself compiles before DataRegistry does).


func _process(_delta: float) -> bool:
	var sim := OS.get_environment("SIM")
	load("res://tools/balance/%s.gd" % (sim if sim != "" else "road_sim")).new().run(OS.get_cmdline_user_args())
	return true
