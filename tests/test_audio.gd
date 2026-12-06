extends GutTest
## Every sound the game asks for has a real file (2026-12-06: the Ninja Adventure audio, copied in by
## tools/audio/import_pack_audio.py). Reads the literal ids out of the scripts and the music ids out of the maps.

const SCRIPT_DIRS := ["res://scripts", "res://autoload"]


func _scripts(dir: String, out: Array) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir + "/" + f)
	for d in DirAccess.get_directories_at(dir):
		_scripts(dir + "/" + d, out)


func _ids(call: String) -> Dictionary:
	var re := RegEx.create_from_string(call + "\\(\"([a-z_0-9]+)\"\\)")
	var found := {}
	var files: Array = []
	for dir in SCRIPT_DIRS:
		_scripts(dir, files)
	for path: String in files:
		var text := FileAccess.get_file_as_string(path)
		for m in re.search_all(text):
			found[m.get_string(1)] = path
		# ids picked by a ternary or a lookup: "a" if x else "b", {"weak": "hit_weak", ...}
		if call == "play_sfx":
			for m in RegEx.create_from_string("play_sfx\\(([^\\n]*)\\)").search_all(text):
				for q in RegEx.create_from_string("\"([a-z_0-9]+)\"").search_all(m.get_string(1)):
					if not q.get_string(1) in ["weak", "super", "crit", "new_ticket", "physical", "kind", "delta", "id"]:
						found[q.get_string(1)] = path
	return found


func _exists(dir: String, id: String) -> bool:
	for ext in [".ogg", ".wav", ".mp3"]:
		if ResourceLoader.exists(dir + id + ext):
			return true
	return false


func test_every_sound_effect_in_the_code_has_a_file() -> void:
	var ids := _ids("play_sfx")
	assert_gt(ids.size(), 20, "found the play_sfx calls")
	for id: String in ids:
		assert_true(_exists(AudioManager.SFX_DIR, id), "sfx '%s' (%s) has a file" % [id, ids[id]])


func test_every_jingle_in_the_code_has_a_file() -> void:
	var ids := _ids("play_jingle")
	for id in ["heal", "level_up", "captured", "upgrade", "item_get", "cert", "blackout", "new_forgeling"]:
		assert_true(ids.has(id), "the game plays the '%s' jingle somewhere" % id)
	for id: String in ids:
		assert_true(_exists(AudioManager.JINGLE_DIR, id), "jingle '%s' has a file" % id)


func test_every_map_and_battle_track_has_a_file() -> void:
	var tracks := {"title": true, "victory": true, "battle_wild": true, "battle_trainer": true, "battle_rival": true,
		"battle_boss": true}
	for f in DirAccess.get_files_at("res://data/maps"):
		if f.ends_with(".json"):
			var m: Dictionary = DataRegistry.get_map(f.get_basename())
			if String(m.get("music", "")) != "":
				tracks[String(m["music"])] = true
	for id: String in tracks:
		assert_true(_exists(AudioManager.MUSIC_DIR, id), "music '%s' has a file" % id)
