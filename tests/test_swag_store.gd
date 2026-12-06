extends GutTest
## The Help Desk Swag Store (2026-12-06): Kudos Points buy swag, perks and supplies; rank gates, one-time swag,
## the Staff Discount, Remote Support and the store screen with every kind of input.


func before_each() -> void:
	GameState.reset()


func after_each() -> void:
	SceneRouter.params = {}
	GameState.reset()


func _kp(ids: Array) -> void:
	for id: String in ids:
		GameState.kudos[id] = true


func test_catalog_is_valid_and_has_every_tab() -> void:
	for tab in SwagStore.TABS:
		assert_gt(Kudos.entries(tab).size(), 0, "%s has entries" % tab)
	for e: Dictionary in Kudos.entries("items"):
		assert_true(DataRegistry.items.has(e["item"]), "%s gives a real item" % e["id"])


func test_redeeming_items_spends_kp_and_fills_the_bag() -> void:
	_kp(["first_day", "hello_world"])  # 2 KP
	assert_eq(Kudos.redeem("swag_thumb_drives"), "")
	assert_eq(int(GameState.bag.get("thumb_drive", 0)), 5)
	assert_eq(Kudos.balance(), 0)
	assert_eq(Kudos.redeem("swag_coffee"), "Not enough KP.")
	assert_eq(int(GameState.bag.get("coffee", 0)), 0, "nothing handed over")


func test_rank_gates_and_one_time_swag() -> void:
	_kp(["certified"])  # 10 KP: Help Desk Tech
	assert_eq(Kudos.can_redeem("swag_pizza"), "Needs rank Tier 2.")
	assert_eq(Kudos.redeem("lanyard_green"), "")
	assert_eq(GameState.lanyard, "lanyard_green", "worn right away")
	assert_eq(Kudos.redeem("lanyard_green"), "You already have that.")
	assert_eq(Kudos.balance(), 5)
	assert_eq(Kudos.lanyard_color(), Color("3ddc8c"))


func test_items_stop_at_the_carry_limit() -> void:
	_kp(["certified"])
	GameState.bag["thumb_drive"] = Shop.MAX_STACK - 2
	assert_eq(Kudos.can_redeem("swag_thumb_drives"), "You can't carry any more.")


func test_staff_discount_lowers_buying_not_selling() -> void:
	var listed := Shop.base_price("energy_drink")
	assert_eq(Shop.price("energy_drink"), listed)
	GameState.swag["supply_discount"] = true
	assert_eq(Shop.price("energy_drink"), listed - listed / 10)
	assert_eq(Shop.sell_price("energy_drink"), listed / 2, "selling still pays half the listed price")


func test_store_screen_keys_tabs_and_confirm() -> void:
	_kp(["certified"])
	var host := Control.new()
	host.size = Vector2(320, 180)
	add_child_autofree(host)
	var store := SwagStore.new()
	host.add_child(store)
	await wait_process_frames(2)
	assert_eq(store.current()["id"], "lanyard_blue")
	store.accept()
	assert_true(store.confirming, "asks first")
	store.back()
	assert_false(store.confirming)
	assert_eq(Kudos.balance(), 10, "NO spends nothing")
	store.switch_tab(1)
	assert_eq(store.current()["id"], "remote_support")
	store.accept()
	store.accept()
	assert_true(GameState.swag.has("remote_support"))
	assert_eq(Kudos.balance(), 0)
	store.switch_tab(-1)
	store.switch_tab(-1)
	assert_eq(SwagStore.TABS[store.tab], "items", "tabs wrap around")
	store.move(1)
	store.accept()
	assert_false(store.confirming, "can't afford it: no YES/NO")
	assert_eq(store.status, "Not enough KP.")
	watch_signals(store)
	store.back()
	assert_signal_emitted(store, "closed")


func test_store_screen_taps() -> void:
	_kp(["certified"])
	var host := Control.new()
	host.size = Vector2(320, 180)
	add_child_autofree(host)
	var store := SwagStore.new()
	host.add_child(store)
	await wait_process_frames(2)
	var o := store.origin()
	store.tap(o + Vector2(140, 40))  # the ITEMS tab
	assert_eq(SwagStore.TABS[store.tab], "items")
	store.tap(o + SwagStore.LIST.position + Vector2(40, 3 + 13 + 4))  # second row picks it
	assert_eq(store.cursor, 1)
	store.tap(o + SwagStore.LIST.position + Vector2(40, 3 + 13 + 4))  # again: redeem?
	assert_true(store.confirming)
	await wait_process_frames(1)
	store.tap(o + SwagStore.DETAIL.position + Vector2(10, SwagStore.DETAIL.size.y - 16))  # YES
	assert_eq(int(GameState.bag.get("coffee", 0)), 3)
	watch_signals(store)
	store.tap(o + Vector2(280, 165))  # BACK
	assert_signal_emitted(store, "closed")


func test_kiosk_is_at_every_help_desk() -> void:
	for map_id in ["help_desk", "help_desk_patch", "help_desk_power", "help_desk_secops", "help_desk_devops"]:
		var m := DataRegistry.get_map(map_id)
		var kiosks := (m["events"] as Array).filter(func(e: Dictionary) -> bool: return e.get("dialogue", "") == "swag_store")
		assert_eq(kiosks.size(), 1, "%s has the Swag Store kiosk" % map_id)
	var cmds := (DataRegistry.dialogues["swag_store"] as Array).map(func(s: Dictionary) -> String: return s.get("cmd", ""))
	assert_has(cmds, "open_swag_store")


func test_remote_support_adds_rack_to_the_stack_menu() -> void:
	var src := FileAccess.get_file_as_string("res://scripts/ui/field_menus.gd")
	assert_string_contains(src, "GameState.swag.has(\"remote_support\")")
	GameState.swag["remote_support"] = true
	var card := TrainerCardPanel.new()
	add_child_autofree(card)
	await wait_process_frames(1)
	GameState.lanyard = "lanyard_gold"
	assert_eq(Kudos.lanyard_color(), Color("ffc840"))
