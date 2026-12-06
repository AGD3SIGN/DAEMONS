class_name Kudos
extends RefCounted
## Kudos Points (KP) and ranks (data/rewards.json, 2026-12-06). Every unlocked Kudos is worth its tier's points
## (bronze 1, silver 3, gold 10). Your rank comes from the KP you've *earned*, so spending at the Swag Store
## never demotes you; the balance is earned minus GameState.kp_spent.


static func tier(kudos_id: String) -> Dictionary:
	var t := String(DataRegistry.kudos.get(kudos_id, {}).get("tier", "bronze"))
	return DataRegistry.rewards.get("tiers", {}).get(t, {"name": t.to_upper(), "points": 1, "color": "c4d0e0", "dark": "68748c"})


static func points(kudos_id: String) -> int:
	return int(tier(kudos_id).get("points", 1))


static func sender(kudos_id: String) -> String:
	return String(DataRegistry.kudos.get(kudos_id, {}).get("from", DataRegistry.rewards.get("default_from", "Marge")))


## All KP ever earned (from the unlocked Kudos).
static func earned() -> int:
	var total := 0
	for id: String in GameState.kudos:
		if DataRegistry.kudos.has(id):
			total += points(id)
	return total


## KP you can spend right now.
static func balance() -> int:
	return maxi(0, earned() - GameState.kp_spent)


static func ranks() -> Array:
	return DataRegistry.rewards.get("ranks", [])


## The rank for an amount of earned KP (default: yours).
static func rank(kp: int = -1) -> Dictionary:
	if kp < 0:
		kp = earned()
	var out: Dictionary = {"id": "intern", "name": "Intern", "kp": 0}
	for r: Dictionary in ranks():
		if kp >= int(r["kp"]):
			out = r
	return out


## The rank after yours, or {} at the top.
static func next_rank(kp: int = -1) -> Dictionary:
	if kp < 0:
		kp = earned()
	for r: Dictionary in ranks():
		if int(r["kp"]) > kp:
			return r
	return {}


static func rank_index(rank_id: String) -> int:
	var list := ranks()
	for i in list.size():
		if String(list[i]["id"]) == rank_id:
			return i
	return 0


static func has_rank(rank_id: String) -> bool:
	return rank_index(String(rank()["id"])) >= rank_index(rank_id)


## 0..1 of the way from your rank to the next one (1 at the top).
static func progress(kp: int = -1) -> float:
	if kp < 0:
		kp = earned()
	var nxt := next_rank(kp)
	if nxt.is_empty():
		return 1.0
	var from := int(rank(kp)["kp"])
	return clampf(float(kp - from) / float(int(nxt["kp"]) - from), 0.0, 1.0)


# --- Swag Store ----------------------------------------------------------------

static func store() -> Dictionary:
	return DataRegistry.rewards.get("store", {})


static func entries(tab: String) -> Array:
	var out: Array = []
	for id: String in store():
		if String(store()[id]["tab"]) == tab:
			out.append(store()[id])
	return out


## One-time entries (swag and perks) you already have.
static func owned(entry_id: String) -> bool:
	return GameState.swag.has(entry_id)


## "" if you can redeem it now, otherwise why not.
static func can_redeem(entry_id: String) -> String:
	var e: Dictionary = store().get(entry_id, {})
	if e.is_empty():
		return "That's not in the store."
	if e["tab"] != "items" and owned(entry_id):
		return "You already have that."
	if not has_rank(String(e["rank"])):
		return "Needs rank %s." % String(ranks()[rank_index(String(e["rank"]))]["name"])
	if balance() < int(e["cost"]):
		return "Not enough KP."
	if e["tab"] == "items" and int(GameState.bag.get(String(e["item"]), 0)) + int(e["qty"]) > Shop.MAX_STACK:
		return "You can't carry any more."
	return ""


## Spends the KP and hands it over. Returns "" on success or the reason it didn't happen.
static func redeem(entry_id: String) -> String:
	var why := can_redeem(entry_id)
	if not why.is_empty():
		return why
	var e: Dictionary = store()[entry_id]
	GameState.kp_spent += int(e["cost"])
	if e["tab"] == "items":
		var item := String(e["item"])
		GameState.bag[item] = int(GameState.bag.get(item, 0)) + int(e["qty"])
	else:
		GameState.swag[entry_id] = true
		if e.has("color") and entry_id.begins_with("lanyard_"):
			GameState.lanyard = entry_id  # wear it right away
	return ""


## The lanyard's color on the trainer card (gray until you redeem one).
static func lanyard_color() -> Color:
	var e: Dictionary = store().get(GameState.lanyard, {})
	return Color(String(e.get("color", "9898a8")))
