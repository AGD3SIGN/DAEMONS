class_name ButtonPrompt
extends HBoxContainer
## A row of "[button] WORD" prompts, e.g. [[ "ui_accept", "NICE!" ], [ "ui_cancel", "BACK" ]]. Each button is the
## pack's glyph for whatever the player is holding (InputPrompts.glyph), or its name when there's no art for it.
## Redraws itself when the player switches controllers. On touch it's see-through unless `on_touch` is set, which
## shows "TAP <word>" instead. Owners keep control of `visible`.

var pairs: Array = []
var color := Color("f4f4ec")
var font_size := 8
var glyph_scale := 1
var on_touch := false


func _init(p_pairs: Array = [], p_color: Color = Color("f4f4ec")) -> void:
	pairs = p_pairs
	color = p_color
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 3)


func _ready() -> void:
	InputPrompts.scheme_changed.connect(func(_s: String) -> void: refresh())
	refresh()


func set_pairs(p_pairs: Array) -> void:
	pairs = p_pairs
	refresh()


func refresh() -> void:
	for c in get_children():
		remove_child(c)
		c.free()
	var touch := InputPrompts.scheme == "touch"
	modulate.a = 0.0 if touch and not on_touch else 1.0
	for i in pairs.size():
		var action := String(pairs[i][0])
		var word := String(pairs[i][1])
		if i > 0:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(4, 0)
			add_child(gap)
		var tex := InputPrompts.glyph(action)
		if tex != null:
			var r := TextureRect.new()
			r.texture = tex
			r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r.custom_minimum_size = tex.get_size() * glyph_scale
			r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(r)
		else:
			add_child(_word("TAP" if touch else InputPrompts.label(action)))
		if not word.is_empty():
			add_child(_word(word))


func _word(t: String) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_size_override("font_size", font_size)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## The prompt in words, e.g. "Z NICE!  X BACK" (tests, screen readers).
func text() -> String:
	var parts: PackedStringArray = []
	for p: Array in pairs:
		parts.append(("%s %s" % [InputPrompts.label(String(p[0])), String(p[1])]).strip_edges())
	return "  ".join(parts)
