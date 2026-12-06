extends GutTest
## Kudos Points, ranks and the unlock card (data/rewards.json, 2026-12-06). KP earned comes from the unlocked
## Kudos, the rank from KP earned (spending never demotes you), and the card shows over the world.


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	SceneRouter.params = {}
	GameState.reset()


func _unlock(ids: Array) -> void:
	for id: String in ids:
		GameState.kudos[id] = true


func test_every_kudos_has_a_tier_and_the_data_checks_out() -> void:
	for id: String in DataRegistry.kudos:
		assert_true(DataRegistry.rewards["tiers"].has(DataRegistry.kudos[id]["tier"]), "%s has a known tier" % id)
	assert_eq(Kudos.points("first_day"), 1, "bronze")
	assert_eq(Kudos.points("peer_review"), 3, "silver")
	assert_eq(Kudos.points("certified"), 10, "gold")
	assert_eq(Kudos.sender("reply_all"), "Kevin, cc: everyone")
	assert_eq(Kudos.sender("first_day"), "Marge, your manager", "Marge signs the rest")


func test_points_ranks_and_progress() -> void:
	assert_eq(Kudos.earned(), 0)
	assert_eq(Kudos.rank()["id"], "intern")
	_unlock(["first_day", "hello_world"])
	assert_eq(Kudos.earned(), 2)
	assert_almost_eq(Kudos.progress(), 2.0 / 5.0, 0.001, "2 of the 5 KP to Help Desk Tech")
	_unlock(["peer_review"])
	assert_eq(Kudos.rank()["id"], "help_desk_tech")
	assert_eq(Kudos.next_rank()["id"], "tier_2")
	assert_eq(Kudos.rank(9999)["id"], Kudos.ranks()[-1]["id"])
	assert_eq(Kudos.progress(9999), 1.0, "full at the top rank")


func test_spending_lowers_the_balance_not_the_rank() -> void:
	_unlock(["certified"])
	assert_eq(Kudos.balance(), 10)
	GameState.kp_spent = 8
	assert_eq(Kudos.balance(), 2)
	assert_eq(Kudos.rank()["id"], "help_desk_tech", "rank comes from KP earned")


func test_every_rank_in_the_demo_is_reachable() -> void:
	var total := 0
	for id: String in DataRegistry.kudos:
		total += Kudos.points(id)
	var top: Dictionary = Kudos.ranks()[-1]
	assert_gte(total, int(top["kp"]), "all the Kudos together reach %s" % top["name"])


func test_kp_and_swag_survive_a_save() -> void:
	_unlock(["certified"])
	GameState.kp_spent = 4
	GameState.swag["lanyard_blue"] = true
	GameState.lanyard = "lanyard_blue"
	var data := JSON.parse_string(JSON.stringify(GameState.to_dict())) as Dictionary
	GameState.reset()
	assert_eq(GameState.kp_spent, 0)
	GameState.from_dict(data)
	assert_eq(GameState.kp_spent, 4)
	assert_true(GameState.swag.has("lanyard_blue"))
	assert_eq(GameState.lanyard, "lanyard_blue")
	GameState.reset()
	GameState.from_dict({})
	assert_eq(GameState.kp_spent, 0, "older saves start with nothing spent")


func test_the_card_shows_and_closes() -> void:
	_unlock(["first_day", "hello_world", "peer_review"])
	var host := Control.new()
	host.size = Vector2(320, 180)
	add_child_autofree(host)
	var card := KudosCard.new()
	card.kudos_id = "peer_review"
	host.add_child(card)
	await wait_process_frames(2)
	assert_true(card.promoted, "3 KP took you from 2 to 5: Help Desk Tech")
	assert_eq(card.origin(), Vector2.ZERO)
	var ev := InputEventAction.new()
	ev.action = "ui_accept"
	ev.pressed = true
	card._unhandled_input(ev)
	assert_false(card._done, "a press right away doesn't skip it")
	card._age = 1.0
	watch_signals(card)
	card._unhandled_input(ev)
	assert_signal_emitted(card, "closed")


func test_unlocking_in_the_overworld_shows_the_card() -> void:
	SceneRouter.params = {"map": "onboarding_town", "spawn": "default"}
	var world: Overworld = load(Overworld.SCENE).instantiate()
	world.allow_scene_change = false
	world.auto_advance_text = true
	add_child_autofree(world)
	world.set_time_scale(0.0)
	await wait_process_frames(3)
	GameState.flags["got_starter"] = true
	await world.check_progress()
	assert_true(GameState.kudos.has("first_day"))
	assert_eq(world._ui_root.get_children().filter(func(c: Node) -> bool: return c is KudosCard).size(), 0,
		"auto mode skips the card")
	world.auto_advance_text = false
	GameState.flags["kevin_rival_1_done"] = true
	world.check_progress()
	await wait_process_frames(2)
	var cards := world._ui_root.get_children().filter(func(c: Node) -> bool: return c is KudosCard)
	assert_eq(cards.size(), 1, "the Reply All card is up")
	if cards.size() == 1:
		cards[0]._age = 1.0
		cards[0]._try_close()
	await wait_process_frames(2)
