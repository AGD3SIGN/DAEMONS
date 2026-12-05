class_name Goals
extends RefCounted
## The story's current assignment, and the phone pings that keep you on it (2026-12-05, Brandon: "if I was to
## leave the building where I get my first Forgeling, a text comes across my phone or email that pings the
## player if they drift from the assignment").
##
## data/goals.json is an ordered list. The current goal is the first one whose `done_when` isn't met yet, once
## its `starts_when` holds (both Progress conditions; `starts_when` is optional). Goals only run in a story
## started from a new game (flag `intro_done`).
##   {"id": "a1_onboarding", "text": "Finish HR onboarding (3 tickets).",
##    "starts_when": {"flag": "kevin_left_help_desk"}, "done_when": {"tickets_closed": ["onb_battle", ...]},
##    "start": "goal_a1_onboarding",          dialogue played when it starts (usually a phone message)
##    "wait_in": ["help_desk"],               optional: don't start while you're on one of these maps
##    "maps": ["onboarding_town", "route_1"], where you're on track
##    "nudges": ["goal_a1_onboarding_nudge_1", ...]}   dialogues sent after NUDGE_AT steps off track
##
## Starting a goal sets the flag "goal_<id>" (dialogue can check it); finishing one sets "goal_<id>_done".

const NUDGE_AT: Array[int] = [45, 140, 280]  # steps off track before each nudge
const STORY_FLAG := "intro_done"


static func goal(id: String) -> Dictionary:
	for g: Dictionary in DataRegistry.goals:
		if g["id"] == id:
			return g
	return {}


## The goal you're on: started or ready to start. {} when the story hasn't begun or every goal is done.
static func current() -> Dictionary:
	if not GameState.flags.get(STORY_FLAG, false):
		return {}
	for g: Dictionary in DataRegistry.goals:
		if Progress.met(g["done_when"]):
			continue
		if g.has("starts_when") and not Progress.met(g["starts_when"]):
			return {}
		return g
	return {}


## Marks finished goals done and starts the current one if it's ready here. Returns the dialogue to play for a
## goal that just started ("" if none).
static func collect(map_id: String) -> String:
	if not GameState.flags.get(STORY_FLAG, false):
		return ""
	for g: Dictionary in DataRegistry.goals:
		if GameState.flags.get("goal_" + g["id"], false) and Progress.met(g["done_when"]):
			GameState.flags["goal_%s_done" % g["id"]] = true
	var g := current()
	if g.is_empty() or GameState.flags.get("goal_" + g["id"], false):
		return ""
	if map_id in g.get("wait_in", []):
		return ""
	GameState.flags["goal_" + g["id"]] = true
	return String(g.get("start", ""))


## One step on `map_id`. Returns a nudge dialogue to play when you've wandered off the assignment long enough.
static func on_step(map_id: String) -> String:
	var g := current()
	if g.is_empty() or not GameState.flags.get("goal_" + g["id"], false) or map_id in g.get("maps", []):
		return ""
	var nudges: Array = g.get("nudges", [])
	var drift_key: String = "goal_drift_" + g["id"]
	var sent_key: String = "goal_nudges_" + g["id"]
	var drift := int(GameState.counters.get(drift_key, 0)) + 1
	GameState.counters[drift_key] = drift
	var sent := int(GameState.counters.get(sent_key, 0))
	if sent < nudges.size() and sent < NUDGE_AT.size() and drift >= NUDGE_AT[sent]:
		GameState.counters[sent_key] = sent + 1
		return String(nudges[sent])
	return ""


## The phone's one-line reminder of what to do next ("" when there's no goal).
static func reminder() -> String:
	var g := current()
	if g.is_empty() or not GameState.flags.get("goal_" + g["id"], false):
		return ""
	return String(g["text"])
