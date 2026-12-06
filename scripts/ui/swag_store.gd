class_name SwagStore
extends Control
## The Help Desk Swag Store (2026-12-06, from Brandon's pick of the mockups): spend Kudos Points on swag
## (lanyards for your trainer card), perks and supplies. Catalog in data/rewards.json, rules in Kudos.
## Dark terminal look like the battle UI. Left/right switch tabs, up/down pick, accept redeems (with a YES/NO),
## cancel backs out. Mouse and touch: tap a tab, tap a row to pick it and again to redeem, YES/NO and BACK are
## buttons.
##   await SwagStore.present(parent)

signal closed

const W := 320
const H := 180
const TABS: PackedStringArray = ["swag", "perks", "items"]
const LIST := Rect2(14, 50, 162, 105)
const DETAIL := Rect2(182, 50, 124, 105)
const ROW_H := 13
const VISIBLE_ROWS := 7
const HOST := Color("3ee6ff")
const PANEL := Color("0c1626")
const CONSOLE := Color("050a12")
const HEAD := Color("0b1424")
const EDGE := Color("2a3a58")
const TEXT := Color("e8f1ff")
const SOFT := Color("d9fbe6")
const MUTED := Color("8fa8cf")
const LOCKED := Color("465674")
const GOLD := Color("ffc840")
const GREEN := Color("3ddc8c")
const BAR_FILL := Color("3dff9a")
const ROW_SEL := Color("0e3440")
const INK := Color("282830")

var tab := 0
var cursor := 0
var top := 0
var confirming := false
var status := ""
var _status_bad := false
var _done := false
var _prompt: ButtonPrompt
var _hits: Array = []  # [Rect2, kind, value] for mouse and touch, rebuilt every draw


static func present(parent: Node) -> void:
	var store := SwagStore.new()
	parent.add_child(store)
	await store.closed
	store.queue_free()


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE


func _ready() -> void:
	_prompt = ButtonPrompt.new([], MUTED)
	add_child(_prompt)
	_update_prompt()
	AudioManager.play_sfx("confirm")


func origin() -> Vector2:
	return ((size - Vector2(W, H)) / 2.0).floor()


func rows() -> Array:
	return Kudos.entries(TABS[tab])


func current() -> Dictionary:
	var r := rows()
	return r[cursor] if cursor < r.size() else {}


func _process(_delta: float) -> void:
	_prompt.position = origin() + Vector2(14, 172 - _prompt.get_combined_minimum_size().y)
	queue_redraw()


# --- input ---------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	var handled := true
	if event.is_action_pressed("ui_cancel"):
		back()
	elif event.is_action_pressed("ui_accept"):
		accept()
	elif _pressed(event, ["ui_left", "move_left"]):
		switch_tab(-1)
	elif _pressed(event, ["ui_right", "move_right"]):
		switch_tab(1)
	elif _pressed(event, ["ui_up", "move_up"]):
		move(-1)
	elif _pressed(event, ["ui_down", "move_down"]):
		move(1)
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


static func _pressed(event: InputEvent, actions: Array) -> bool:
	for a: String in actions:
		if InputMap.has_action(a) and event.is_action_pressed(a, true):
			return true
	return false


func _gui_input(event: InputEvent) -> void:
	var at := Vector2.INF
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		at = event.position
	elif event is InputEventScreenTouch and event.pressed:
		at = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		move(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
		accept_event()
		return
	if at == Vector2.INF:
		return
	accept_event()
	tap(at)


## A click or tap at a point on this control.
func tap(at: Vector2) -> void:
	for h: Array in _hits:
		if (h[0] as Rect2).has_point(at):
			match String(h[1]):
				"tab":
					confirming = false
					_set_tab(int(h[2]))
				"row":
					if confirming:
						confirming = false
					if int(h[2]) == cursor:
						accept()
					else:
						cursor = int(h[2])
						status = ""
						AudioManager.play_sfx("select")
				"yes":
					accept()
				"no", "back":
					back()
			_update_prompt()
			return


func switch_tab(step: int) -> void:
	if confirming:
		return
	_set_tab(wrapi(tab + step, 0, TABS.size()))


func _set_tab(i: int) -> void:
	if i == tab:
		return
	tab = i
	cursor = 0
	top = 0
	status = ""
	AudioManager.play_sfx("select")
	_update_prompt()


func move(step: int) -> void:
	if confirming or rows().is_empty():
		return
	var n := clampi(cursor + step, 0, rows().size() - 1)
	if n != cursor:
		cursor = n
		status = ""
		AudioManager.play_sfx("select")
	if cursor < top:
		top = cursor
	elif cursor >= top + VISIBLE_ROWS:
		top = cursor - VISIBLE_ROWS + 1
	_update_prompt()


func accept() -> void:
	var e := current()
	if e.is_empty():
		return
	var id := String(e["id"])
	if confirming:
		confirming = false
		var why := Kudos.redeem(id)
		if why.is_empty():
			if e["tab"] == "items":
				AudioManager.play_jingle("item_get")
				_say("Added to your bag.")
			else:
				AudioManager.play_sfx("unlock")
				_say("Redeemed! Wearing it." if id.begins_with("lanyard_") else "Redeemed! It's yours.")
		else:
			_fail(why)
	elif id.begins_with("lanyard_") and Kudos.owned(id):
		GameState.lanyard = "" if GameState.lanyard == id else id
		AudioManager.play_sfx("confirm")
		_say("Wearing it." if GameState.lanyard == id else "Back to the gray one.")
	else:
		var why := Kudos.can_redeem(id)
		if why.is_empty():
			confirming = true
			status = ""
			AudioManager.play_sfx("confirm")
		else:
			_fail(why)
	_update_prompt()


func back() -> void:
	if confirming:
		confirming = false
		AudioManager.play_sfx("cancel")
		_update_prompt()
		return
	_done = true
	AudioManager.play_sfx("cancel")
	closed.emit()


func _say(text: String) -> void:
	status = text
	_status_bad = false


func _fail(text: String) -> void:
	status = text
	_status_bad = true
	AudioManager.play_sfx("error")


func _update_prompt() -> void:
	if _prompt == null:
		return
	if confirming:
		_prompt.set_pairs([["ui_accept", "YES"], ["ui_cancel", "NO"]])
	else:
		var e := current()
		var verb := "WEAR" if not e.is_empty() and String(e["id"]).begins_with("lanyard_") and Kudos.owned(String(e["id"])) else "REDEEM"
		_prompt.set_pairs([["ui_accept", verb], ["ui_cancel", "BACK"]])


# --- drawing -------------------------------------------------------------------

func _draw() -> void:
	_hits.clear()
	var o := origin()
	var ps := BattleStyle.press_start()
	var sk := BattleStyle.silkscreen()
	var vt := BattleStyle.vt323()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.08, 0.6))
	var win := Rect2(o + Vector2(8, 6), Vector2(304, 168))
	draw_rect(Rect2(win.position + Vector2(3, 3), win.size), Color(0, 0, 0, 0.55))
	draw_rect(win, HOST)
	draw_rect(win.grow(-1), CONSOLE)
	# header: title and your KP
	draw_rect(Rect2(o + Vector2(9, 7), Vector2(302, 12)), HEAD)
	_text(ps, o + Vector2(14, 17), "SWAG STORE", 8, HOST)
	_text(vt, o + Vector2(100, 16), "// help desk rewards", 12, MUTED)
	var kp := "KP %d" % Kudos.balance()
	var kp_w := ps.get_string_size(kp, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8
	draw_rect(Rect2(o + Vector2(310 - kp_w, 8), Vector2(kp_w, 10)), GOLD)
	_text(ps, o + Vector2(314 - kp_w, 17), kp, 8, INK)
	# rank and progress
	var rk := Kudos.rank()
	var nxt := Kudos.next_rank()
	_text(sk, o + Vector2(14, 29), "RANK: " + String(rk["name"]).to_upper(), 8, TEXT)
	var sub := "TOP RANK" if nxt.is_empty() else "%d/%d %s" % [Kudos.earned(), int(nxt["kp"]), String(nxt["name"]).to_upper()]
	var sub_w := vt.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	_text(vt, o + Vector2(306 - sub_w, 30), sub, 12, MUTED)
	var bar_x := 20.0 + sk.get_string_size("RANK: " + String(rk["name"]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var bar := Rect2(o + Vector2(bar_x, 24), Vector2(maxf(20.0, 300 - sub_w - bar_x - 6), 6))
	draw_rect(bar, EDGE)
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(floorf((bar.size.x - 2) * Kudos.progress()), 4)), BAR_FILL)
	# tabs
	var tx := 14.0
	for i in TABS.size():
		var name := TABS[i].to_upper()
		var w := ps.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 10
		var r := Rect2(o + Vector2(tx, 34), Vector2(w, 12))
		var on := i == tab
		draw_rect(r, HOST if on else EDGE)
		if not on:
			draw_rect(r.grow(-1), PANEL)
		_text(ps, r.position + Vector2(5, 10), name, 8, INK if on else MUTED)
		_hits.append([r, "tab", i])
		tx += w + 4
	if InputPrompts.scheme != "touch":
		_text(sk, o + Vector2(tx + 4, 43), "< >", 8, MUTED)
	_draw_list(o, sk)
	_draw_detail(o, ps, sk, vt)
	# BACK, a button for mouse and touch (the prompt beside it shows the pad / key)
	var back_r := Rect2(o + Vector2(266, 160), Vector2(40, 11))
	draw_rect(back_r, EDGE)
	draw_rect(back_r.grow(-1), PANEL)
	var bw := sk.get_string_size("BACK", HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	_text(sk, back_r.position + Vector2((back_r.size.x - bw) / 2.0, 9), "BACK", 8, TEXT)
	_hits.append([back_r.grow(2), "back", 0])


func _draw_list(o: Vector2, sk: Font) -> void:
	var box := Rect2(o + LIST.position, LIST.size)
	draw_rect(box, EDGE)
	draw_rect(box.grow(-1), PANEL)
	var list := rows()
	for i in range(top, mini(list.size(), top + VISIBLE_ROWS)):
		var e: Dictionary = list[i]
		var id := String(e["id"])
		var y := box.position.y + 3 + (i - top) * ROW_H
		var row_r := Rect2(box.position.x + 1, y - 1, box.size.x - 2, ROW_H - 1)
		_hits.append([row_r, "row", i])
		if i == cursor:
			draw_rect(row_r, ROW_SEL)
			_text(sk, Vector2(box.position.x + 4, y + 8), ">", 8, HOST)
		var locked := not Kudos.has_rank(String(e["rank"]))
		var one_time: bool = e["tab"] != "items"
		_text(sk, Vector2(box.position.x + 14, y + 8), String(e["name"]), 8, LOCKED if locked else TEXT)
		var right := box.end.x - 4
		if one_time and Kudos.owned(id):
			var t := "WEARING" if GameState.lanyard == id else "OWNED"
			_text(sk, Vector2(right - sk.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, y + 8), t, 8, GREEN)
		elif locked:
			var rank_name := String(Kudos.ranks()[Kudos.rank_index(String(e["rank"]))]["name"]).to_upper()
			var tw := sk.get_string_size(rank_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			_text(sk, Vector2(right - tw, y + 8), rank_name, 8, LOCKED)
			_padlock(Vector2(right - tw - 8, y + 2))
		else:
			var cost := "%d KP" % int(e["cost"])
			var can := Kudos.balance() >= int(e["cost"])
			_text(sk, Vector2(right - sk.get_string_size(cost, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, y + 8), cost, 8,
				GOLD if can else Color(GOLD, 0.45))
	if list.size() > VISIBLE_ROWS:  # a thin scroll bar
		var frac := float(top) / float(list.size() - VISIBLE_ROWS)
		draw_rect(Rect2(box.end.x - 3, box.position.y + 2 + frac * (box.size.y - 16), 2, 12), EDGE)


func _draw_detail(o: Vector2, ps: Font, sk: Font, vt: Font) -> void:
	var box := Rect2(o + DETAIL.position, DETAIL.size)
	draw_rect(box, EDGE)
	draw_rect(box.grow(-1), PANEL)
	var e := current()
	if e.is_empty():
		return
	var x := box.position.x + 6
	_icon(e, Vector2(box.get_center().x, box.position.y + 13))
	var name := String(e["name"]).to_upper()
	_text(sk, Vector2(x, box.position.y + 34), name, BattleStyle.fit_size(sk, name, box.size.x - 12, 8, 6), TEXT)
	var y := box.position.y + 45
	if confirming:
		_text(vt, Vector2(x, y), "Redeem for %d KP?" % int(e["cost"]), 12, SOFT)
		_text(vt, Vector2(x, y + 9), "You'll have %d KP left." % (Kudos.balance() - int(e["cost"])), 12, MUTED)
		for b: Array in [["YES", 0, "yes"], ["NO", 1, "no"]]:
			var r := Rect2(x + b[1] * 52, box.end.y - 22, 46, 14)
			draw_rect(r, HOST if b[1] == 0 else EDGE)
			if b[1] != 0:
				draw_rect(r.grow(-1), PANEL)
			var tw := ps.get_string_size(b[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
			_text(ps, r.position + Vector2((r.size.x - tw) / 2.0, 11), b[0], 8, INK if b[1] == 0 else TEXT)
			_hits.append([r.grow(2), b[2], 0])
		return
	var note := status
	var note_color := Color("ff8a6a") if _status_bad else GREEN
	if note.is_empty():
		note_color = MUTED
		if not Kudos.has_rank(String(e["rank"])):
			note = "Unlocks at %s." % String(Kudos.ranks()[Kudos.rank_index(String(e["rank"]))]["name"])
		elif e["tab"] == "items":
			note = "In your bag: %d" % int(GameState.bag.get(String(e["item"]), 0))
	var note_lines := KudosCard._wrap(vt, note, 12, box.size.x - 12)
	var lines := KudosCard._wrap(vt, String(e["text"]), 12, box.size.x - 12)
	for i in mini(lines.size(), 4 - maxi(1, note_lines.size())):  # the description gives way to the note
		_text(vt, Vector2(x, y + i * 9), lines[i], 12, SOFT)
	for i in mini(note_lines.size(), 2):
		_text(vt, Vector2(x, box.end.y - 27 + i * 9 - (9 if note_lines.size() > 1 else 0)), note_lines[i], 12, note_color)
	var cost := "%d KP" % int(e["cost"])
	var cw := ps.get_string_size(cost, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8
	draw_rect(Rect2(x, box.end.y - 15, cw, 11), GOLD)
	_text(ps, Vector2(x + 4, box.end.y - 6), cost, 8, INK)
	_text(sk, Vector2(x + cw + 6, box.end.y - 7), String(e["tab"]).trim_suffix("s").to_upper(), 8, MUTED)


## A small picture for the selected entry: a lanyard in its color, a phone (perks) or a box (supplies).
func _icon(e: Dictionary, c: Vector2) -> void:
	var cx := c.floor()
	draw_rect(Rect2(cx - Vector2(12, 9), Vector2(24, 19)), ROW_SEL)
	if e.has("color"):
		var col := Color(String(e["color"]))
		for i in 7:  # the strap: a V down to the badge
			draw_rect(Rect2(cx.x - 7 + i, cx.y - 7 + i, 2, 1), col)
			draw_rect(Rect2(cx.x + 5 - i, cx.y - 7 + i, 2, 1), col)
		draw_rect(Rect2(cx.x - 3, cx.y, 7, 7), TEXT)
		draw_rect(Rect2(cx.x - 2, cx.y + 1, 5, 2), col)
	elif e["tab"] == "perks":
		draw_rect(Rect2(cx.x - 4, cx.y - 7, 9, 15), HOST)
		draw_rect(Rect2(cx.x - 3, cx.y - 5, 7, 9), PANEL)
		draw_rect(Rect2(cx.x, cx.y + 5, 1, 1), PANEL)
		draw_rect(Rect2(cx.x + 7, cx.y - 5, 1, 4), GREEN)
		draw_rect(Rect2(cx.x + 9, cx.y - 6, 1, 6), GREEN)
	else:
		draw_rect(Rect2(cx.x - 7, cx.y - 4, 15, 11), GOLD.darkened(0.35))
		draw_rect(Rect2(cx.x - 6, cx.y - 3, 13, 9), GOLD)
		draw_rect(Rect2(cx.x - 7, cx.y - 6, 15, 3), GOLD.darkened(0.2))
		draw_rect(Rect2(cx.x - 1, cx.y - 6, 3, 13), Color("d23c3c"))


func _padlock(at: Vector2) -> void:
	var p := at.floor()
	draw_rect(Rect2(p.x + 1, p.y, 3, 1), LOCKED)
	draw_rect(Rect2(p.x, p.y + 1, 1, 2), LOCKED)
	draw_rect(Rect2(p.x + 4, p.y + 1, 1, 2), LOCKED)
	draw_rect(Rect2(p.x - 1, p.y + 3, 7, 4), LOCKED)


func _text(f: Font, pos: Vector2, t: String, s: int, col: Color) -> void:
	draw_string(f, pos.floor(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, col)
