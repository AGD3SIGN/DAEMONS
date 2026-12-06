extends GutTest
## Button art for prompts (2026-12-06, "UI Pixel Buttons" pack via tools/art_import/import_button_glyphs.py):
## every scheme shows its own buttons, touch shows none, and the prompts still read as words.

var _saved := ""


func before_each() -> void:
	_saved = InputPrompts.scheme


func after_each() -> void:
	InputPrompts.scheme = _saved


func test_every_glyph_in_the_table_has_a_file() -> void:
	for s: String in InputPrompts.GLYPHS:
		for action: String in InputPrompts.GLYPHS[s]:
			var tex := InputPrompts.glyph(action, s)
			assert_not_null(tex, "%s %s has art" % [s, action])
			if tex != null:
				assert_eq(tex.get_size(), Vector2(20, 16), "%s %s is a 20x16 glyph" % [s, action])


func test_each_scheme_shows_its_own_buttons() -> void:
	assert_eq(InputPrompts.glyph("ui_accept", "keyboard").resource_path.get_file(), "key_z.png")
	assert_eq(InputPrompts.glyph("ui_accept", "xbox").resource_path.get_file(), "xbox_a.png")
	assert_eq(InputPrompts.glyph("ui_accept", "playstation").resource_path.get_file(), "ps_cross.png")
	assert_eq(InputPrompts.glyph("ui_accept", "nintendo").resource_path.get_file(), "nin_b.png",
		"Nintendo's confirm is B")
	assert_null(InputPrompts.glyph("ui_accept", "touch"), "touch has real buttons on screen")
	assert_null(InputPrompts.glyph("menu", "nintendo"), "no art for +: the word is shown")


func test_button_prompt_uses_art_and_falls_back_to_words() -> void:
	InputPrompts.scheme = "xbox"
	var p := ButtonPrompt.new([["ui_accept", "OK"], ["ui_cancel", "BACK"]])
	add_child_autofree(p)
	assert_eq(p.text(), "A OK  B BACK")
	assert_eq(p.get_children().filter(func(c: Node) -> bool: return c is TextureRect).size(), 2, "two glyphs")
	InputPrompts.scheme = "nintendo"
	p.set_pairs([["menu", "PHONE"]])
	assert_eq(p.get_children().filter(func(c: Node) -> bool: return c is TextureRect).size(), 0)
	assert_eq(p.text(), "+ PHONE", "no art for +, so the word")
	InputPrompts.scheme = "touch"
	p.refresh()
	assert_eq(p.modulate.a, 0.0, "hidden on touch by default")
	p.on_touch = true
	p.refresh()
	assert_eq(p.modulate.a, 1.0)


func test_battle_hint_buttons_draw_the_pad_button() -> void:
	var back := TermButton.new("BACK")
	back.hint_action = "ui_cancel"
	add_child_autofree(back)
	InputPrompts.scheme = "playstation"
	assert_eq(back.hint_glyph().resource_path.get_file(), "ps_circle.png")
	InputPrompts.scheme = "touch"
	assert_null(back.hint_glyph())
