#!/usr/bin/env python3
"""Writes docs/forgeling-moves.md: every Forgeling and the moves it learns, from data/species.json and
data/moves.json. Re-run after changing either file:  python3 tools/forgeling_moves.py"""
import json
import os
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STATS = {"throughput": "Throughput", "hardening": "Hardening", "compute": "Compute", "encryption": "Encryption",
         "bandwidth": "Bandwidth", "accuracy": "accuracy", "evasion": "evasion"}
STATUS = {"overheated": "Overheated", "throttled": "Throttled", "infected": "Infected", "standby": "Standby",
          "hung": "Hung", "looping": "Looping"}


def load(name):
    with open(os.path.join(ROOT, "data", name)) as f:
        return json.load(f)


def as_list(data, key):
    data = data if isinstance(data, list) else data.get(key, data)
    return list(data.values()) if isinstance(data, dict) else data


def effect_text(move):
    e, p = move["effect"]["id"], move["effect"]["params"]
    if e == "none":
        return "—"
    if e == "multi_hit":
        return "hits %d times" % p["min"] if p["min"] == p["max"] else "hits %d–%d times" % (p["min"], p["max"])
    if e == "status_chance":
        chance = "" if p["chance"] >= 100 else "%d%% " % p["chance"]
        return "%s%s" % (chance, STATUS.get(p["status"], p["status"]))
    if e == "stat_change":
        who = "user" if p.get("target") == "self" else "foe"
        parts = ["%s %+d" % (STATS.get(s, s), n) for s, n in p["changes"].items()]
        chance = "" if p.get("chance", 100) >= 100 else "%d%% " % p["chance"]
        return "%s%s %s" % (chance, who, ", ".join(parts))
    if e == "drain":
        return "heals %d%% of damage" % round(p["fraction"] * 100)
    if e == "recoil":
        return "recoil %d%%" % round(p["fraction"] * 100)
    if e == "heal":
        return "heals %d%%" % round(p["fraction"] * 100)
    return e


def main():
    species = sorted(as_list(load("species.json"), "species"), key=lambda s: s["number"])
    moves = {m["id"]: m for m in as_list(load("moves.json"), "moves")}
    pending = {c["species"] for c in load("demo_roster.json").get("pending_candidates", [])}
    learners = defaultdict(list)
    out = ["# Forgelings and their moves", "",
           "Generated from data/species.json and data/moves.json by `python3 tools/forgeling_moves.py`. "
           "Don't edit by hand; re-run the script after changing the data.", "",
           "**Effect** is what a move does on top of its damage. \"—\" means plain damage only. "
           "Every move has its own animation (data/moves.json `fx`).", "",
           "Demo column: **yes** = in the demo, **pending** = placed in a demo area but waiting for your OK, "
           "blank = after the demo.", "", "## Roster", "",
           "| No. | Forgeling | Types | Demo | Upgrades | Moves |", "|---|---|---|---|---|---|"]
    for s in species:
        demo = "yes" if s.get("demo") else ("pending" if s["id"] in pending else "")
        ups = ", ".join("%s at Lv%s" % (next((x["name"] for x in species if x["id"] == ev["to"]), ev["to"]),
                                        ev.get("level", "?")) if ev.get("trigger") == "level" else
                        "%s (%s)" % (ev["to"], ev.get("trigger")) for ev in s.get("evolutions", []))
        out.append("| %03d | [%s](#%s) | %s | %s | %s | %d |" % (
            s["number"], s["name"], s["name"].lower(), " / ".join(t.capitalize() for t in s["types"]), demo,
            ups or "—", len(s["learnset"])))
    out += ["", "## Moves by Forgeling", ""]
    for s in species:
        out += ["### %s" % s["name"], "",
                "No. %03d · %s" % (s["number"], " / ".join(t.capitalize() for t in s["types"])), "",
                "| Lv | Move | Type | Kind | Power | Acc | PP | Effect |", "|---|---|---|---|---|---|---|---|"]
        for entry in sorted(s["learnset"], key=lambda e: e["level"]):
            m = moves.get(entry["move"])
            if m is None:
                out.append("| %d | %s (missing!) | | | | | | |" % (entry["level"], entry["move"]))
                continue
            learners[m["id"]].append(s["name"])
            out.append("| %d | %s | %s | %s | %s | %s | %d | %s |" % (
                entry["level"], m["name"], m["type"].capitalize(), m["category"],
                m["power"] or "—", m["accuracy"] or "never misses", m["max_pp"], effect_text(m)))
        out.append("")
    out += ["## Every move and who learns it", "",
            "| Move | Type | Kind | Power | Effect | Learned by |", "|---|---|---|---|---|---|"]
    for m in sorted(moves.values(), key=lambda m: (-len(learners[m["id"]]), m["name"])):
        who = ", ".join(learners[m["id"]]) or "nobody (special case)"
        out.append("| %s | %s | %s | %s | %s | %s (%d) |" % (
            m["name"], m["type"].capitalize(), m["category"], m["power"] or "—", effect_text(m), who,
            len(learners[m["id"]])))
    plain = sorted(m["name"] for m in moves.values() if m["effect"]["id"] == "none")
    out += ["", "## Plain-damage moves (no extra effect)", "", ", ".join(plain), ""]
    with open(os.path.join(ROOT, "docs", "forgeling-moves.md"), "w") as f:
        f.write("\n".join(out))
    print("wrote docs/forgeling-moves.md: %d Forgelings, %d moves" % (len(species), len(moves)))


if __name__ == "__main__":
    main()
