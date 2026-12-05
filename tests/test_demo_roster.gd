extends GutTest
## GDD demo roster: Nos. 001-025 are demo: true, plus the five expansion creatures Brandon approved on 2026-12-05
## (they're already on demo trainers). Pyrewall (000), Hallucinaut (026), Uptimus (027) and every other expansion
## creature are false. Acts 1-2 encounter tables may only use demo species, plus pending candidates (Brandon decides).

const APPROVED := ["pixelsier", "tieweaver", "spinode", "calfiber", "proxkit"]
const MAX_DEMO_AREA := 7
const MAX_AREA := 12
const MAX_AREAS_PER_SPECIES := 3


func test_demo_flags_follow_the_gdd() -> void:
	for id: String in DataRegistry.species:
		var n := DataRegistry.cmdb_number(id)
		var expected := (n >= 1 and n <= 25) or id in APPROVED
		assert_eq(bool(DataRegistry.species[id]["demo"]), expected, "%s (#%03d)" % [id, n])
	assert_false(DataRegistry.species["pyrewall"]["demo"])


func test_act_1_2_tables_use_only_demo_species_or_pending_candidates() -> void:
	assert_true(DataRegistry.errors.is_empty(), "data loads: %s" % [DataRegistry.errors])
	var pending := {}
	for c: Dictionary in DataRegistry.demo_roster["pending_candidates"]:
		pending[c["species"]] = true
	for area: String in DataRegistry.demo_roster["act_1_2_areas"]:
		for zone: Array in DataRegistry.encounters.get(area, {}).get("zones", {}).values():
			for slot: Dictionary in zone:
				var id: String = slot["species"]
				assert_true(DataRegistry.species[id]["demo"] or pending.has(id), "%s in %s" % [id, area])


func test_validation_catches_a_non_demo_species() -> void:
	var raw := DataRegistry.read_raw(PackedStringArray())
	raw["encounters"]["route_1"]["zones"]["cable_tangle"].append({"species": "orcable", "min": 3, "max": 4, "weight": 5})
	raw["encounters"]["route_2"]["zones"]["cable_tangle"].append({"species": "antsistor", "rarity": "rare", "min": 10, "max": 11})
	var errors := "\n".join(DataValidator.new().validate(raw))
	assert_string_contains(errors, "'orcable' isn't in the demo roster")
	assert_string_contains(errors, "'antsistor' isn't in the demo roster")
	raw["demo_roster"]["pending_candidates"] = [{"species": "antsistor"}]
	errors = "\n".join(DataValidator.new().validate(raw))
	assert_false(errors.contains("'antsistor' isn't in the demo roster"), "a pending candidate is allowed while Brandon decides")


func test_the_demo_has_thirty_forgelings() -> void:
	var count := 0
	for id: String in DataRegistry.species:
		if DataRegistry.species[id]["demo"]:
			count += 1
	assert_eq(count, 30)


func _species_in(area: String) -> Array:
	var out := []
	for zone: Array in DataRegistry.encounters.get(area, {}).get("zones", {}).values():
		for slot: Dictionary in zone:
			if not out.has(slot["species"]):
				out.append(slot["species"])
	return out


## Item 12 (2026-12-05): each route shows only part of the roster. Demo areas keep a short list, later areas a
## longer one, and no Forgeling turns up everywhere.
func test_each_area_shows_only_part_of_the_roster() -> void:
	var demo_areas: Array = DataRegistry.demo_roster["act_1_2_areas"]
	var areas_of := {}
	for area: String in DataRegistry.encounters:
		var here := _species_in(area)
		assert_lte(here.size(), MAX_DEMO_AREA if area in demo_areas else MAX_AREA, "%s: %s" % [area, here])
		for id: String in here:
			areas_of[id] = areas_of.get(id, []) + [area]
	for id: String in areas_of:
		assert_lte(areas_of[id].size(), MAX_AREAS_PER_SPECIES, "%s is wild in %s" % [id, areas_of[id]])


## Every area introduces at least two Forgelings you can't find anywhere earlier.
func test_each_later_area_has_new_forgelings() -> void:
	var order := ["route_1", "route_2", "wifi_dead_zone", "port_city", "the_basement", "devops_heights",
		"abandoned_data_center", "power_plant", "cloud_summit", "secops_fortress"]
	var seen := {}
	for area: String in order:
		var fresh := 0
		for id: String in _species_in(area):
			if not seen.has(id):
				fresh += 1
			seen[id] = true
		assert_gte(fresh, 2, "%s adds new Forgelings" % area)
