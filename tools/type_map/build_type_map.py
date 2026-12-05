#!/usr/bin/env python3
"""Builds docs/type-map.html, the visual type matchup map, from data/types.json and data/certifications.json.

    python3 tools/type_map/build_type_map.py

Re-run it whenever the type chart changes; the page has no data of its own.
"""
import html
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
types = json.loads((ROOT / "data/types.json").read_text())
certs = sorted(json.loads((ROOT / "data/certifications.json").read_text()), key=lambda c: c["order"])

# Ring order: neighbours tend to share arrows, which keeps the drawing readable.
RING = ["hardware", "software", "network", "mobile", "power", "peripheral",
        "legacy", "cloud", "data", "ai", "security", "malware"]
info = {t["id"]: {"name": t["name"], "color": t["color"]} for t in types["types"]}
assert sorted(RING) == sorted(info), "RING must list every type in data/types.json exactly once"

payload = {
    "ring": RING,
    "types": info,
    "chart": types["chart"],
    "status": {t["id"]: " or ".join(x.capitalize() for x in t["status_immunities"])
               for t in types["types"] if t.get("status_immunities")},
    "depts": [{"order": c["order"], "dept": c["department"], "type": c["type"]} for c in certs],
}
data_js = json.dumps(payload, separators=(",", ":")).replace("</", "<\\/")

template = (Path(__file__).parent / "type_map_template.html").read_text()
out = template.replace("/*DATA*/null", data_js)
(ROOT / "docs/type-map.html").write_text(out)
print("wrote docs/type-map.html (%d types, %d departments)" % (len(RING), len(certs)))
