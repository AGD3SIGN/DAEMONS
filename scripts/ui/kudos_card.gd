class_name KudosCard
extends Control
## The "KUDOS!" card that pops up over the world when you unlock one (2026-12-06, Brandon picked the silver card
## mockup). Tier-colored header band, a medal, the Kudos' name and joke, who sent it, the KP it earned and how far
## you are to the next rank (or PROMOTED!), with confetti. Closes on accept, cancel, a click or a tap.
##   await KudosCard.present(parent, "peer_review")

signal closed

const W := 320
const H := 180
const CARD := Rect2i(52, 34, 216, 112)
const INK := Color("282830")
const PAPER := Color("f4f4ec")
const EDGE := Color("384058")
const MUTED := Color("9898a8")
const RULE := Color("d2cec4")
const HOST := Color("3ee6ff")
const BAR := Color("3ddc8c")
const CONFETTI: Array[Color] = [Color("3ee6ff"), Color("ffc840"), Color("3dff9a"), Color("ff7a3d"), Color("c878ff")]
const ICONS := {  # tiny INK drawings on the medal, one per tier
	"bronze": ["....#", "...#.", "#.#..", ".#...", "....."],
	"silver": ["#.#.#", "#####", ".###.", "..#..", ".###."],
	"gold":   ["..#..", ".###.", "#####", ".###.", ".#.#."],
}
const MIN_SHOW := 0.45  # seconds before a press closes it, so a held button doesn't skip it

var kudos_id := ""
var promoted := false
var _tier: Dictionary = {}
var _tier_id := "bronze"
var _lines: PackedStringArray = []
var _bits: Array = []  # confetti: [pos, velocity, color, shape]
var _age := 0.0
var _done := false
var _prompt: ButtonPrompt


## Shows the card for a Kudos you've just unlocked (already in GameState.kudos) and waits until it's closed.
## `auto` (tests, auto-advancing text) skips the card entirely.
static func present(parent: Node, id: String, auto: bool = false) -> void:
	if auto or parent == null:
		return
	var card := KudosCard.new()
	card.kudos_id = id
	parent.add_child(card)
	await card.closed
	card.queue_free()


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE  # input comes through _unhandled_input; menus keep their focus


func _ready() -> void:
	_tier_id = String(DataRegistry.kudos.get(kudos_id, {}).get("tier", "bronze"))
	_tier = Kudos.tier(kudos_id)
	var now := Kudos.earned()
	promoted = String(Kudos.rank(now - Kudos.points(kudos_id))["id"]) != String(Kudos.rank(now)["id"])
	_lines = _wrap(BattleStyle.vt323(), String(DataRegistry.kudos.get(kudos_id, {}).get("text", "")), 12, 160)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = hash(kudos_id)
	for i in 44:
		_bits.append([Vector2(rnd.randf_range(30, 290), rnd.randf_range(-60, 40)), Vector2(rnd.randf_range(-6, 6),
			rnd.randf_range(14, 30)), CONFETTI[rnd.randi() % CONFETTI.size()], rnd.randi() % 2])
	_prompt = ButtonPrompt.new([["ui_accept", "NICE!"]], INK)
	_prompt.on_touch = true
	add_child(_prompt)
	AudioManager.play_jingle("promoted" if promoted else "kudos")
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)


func origin() -> Vector2:
	return ((size - Vector2(W, H)) / 2.0).floor()


func _process(delta: float) -> void:
	_age += delta
	for b: Array in _bits:
		b[0] += b[1] * delta
		if b[0].y > H + 4:
			b[0].y -= H + 40
	var o := origin()
	_prompt.position = o + Vector2(CARD.end.x - 8 - _prompt.get_combined_minimum_size().x, 127)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		_try_close()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_try_close()
		get_viewport().set_input_as_handled()


func _try_close() -> void:
	if _age >= MIN_SHOW:
		_close()


func _close() -> void:
	if _done:
		return
	_done = true
	AudioManager.play_sfx("confirm")
	closed.emit()


func _draw() -> void:
	var o := origin()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.08, 0.45))
	for b: Array in _bits:  # behind the card
		var p: Vector2 = (o + b[0]).floor()
		if b[3] == 0:
			draw_rect(Rect2(p, Vector2(2, 2)), b[2])
		else:
			draw_rect(Rect2(p, Vector2(3, 1)), b[2])
			draw_rect(Rect2(p + Vector2(1, 1), Vector2(1, 1)), b[2])
	var c := Rect2(o + Vector2(CARD.position), Vector2(CARD.size))
	draw_rect(Rect2(c.position + Vector2(3, 3), c.size), Color(0, 0, 0, 0.55))
	draw_rect(c, INK)
	draw_rect(c.grow(-1), PAPER)
	var tier_c := Color(String(_tier.get("color", "c4d0e0")))
	var tier_d := Color(String(_tier.get("dark", "68748c")))
	draw_rect(Rect2(c.position + Vector2(1, 1), Vector2(c.size.x - 2, 13)), tier_c)
	draw_rect(Rect2(c.position + Vector2(1, 14), Vector2(c.size.x - 2, 1)), tier_d)
	var ps := BattleStyle.press_start()
	var sk := BattleStyle.silkscreen()
	var vt := BattleStyle.vt323()
	_text(ps, o + Vector2(60, 46), "KUDOS!", 8, INK)
	var tier_name := String(_tier.get("name", "")).to_upper()
	_text(ps, o + Vector2(CARD.end.x - 8 - ps.get_string_size(tier_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x, 46), tier_name, 8, tier_d)
	_medal(o + Vector2(80, 72), tier_c, tier_d)
	var title := String(DataRegistry.kudos.get(kudos_id, {}).get("name", "")).to_upper()
	_text(ps, o + Vector2(100, 64), title, BattleStyle.fit_size(ps, title, 160, 8, 6), INK)
	for i in mini(_lines.size(), 3):
		_text(vt, o + Vector2(100, 75 + i * 8), _lines[i], 12, EDGE)
	_text(vt, o + Vector2(100, 101), "from: " + Kudos.sender(kudos_id), 12, MUTED)
	draw_rect(Rect2(o + Vector2(60, 104), Vector2(200, 1)), RULE)
	# rank strip: +KP pill, rank, progress to the next one
	var kp := "+%d KP" % Kudos.points(kudos_id)
	var pill_w := ps.get_string_size(kp, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 6
	draw_rect(Rect2(o + Vector2(60, 109), Vector2(pill_w, 12)), HOST)
	_text(ps, o + Vector2(63, 119), kp, 8, INK)
	var rk := Kudos.rank()
	var nxt := Kudos.next_rank()
	var x := 60 + pill_w + 6
	if promoted:
		_text(sk, o + Vector2(x, 115), "PROMOTED!", 8, Color("1a9fb8"))
		_text(sk, o + Vector2(x, 124), String(rk["name"]).to_upper(), 8, INK)
	else:
		_text(sk, o + Vector2(x, 115), String(rk["name"]).to_upper(), 8, INK)
		var sub := "top rank" if nxt.is_empty() else "%d/%d to next rank" % [Kudos.earned(), int(nxt["kp"])]
		_text(vt, o + Vector2(x, 125), sub, 12, EDGE)
	var bar := Rect2(o + Vector2(206, 112), Vector2(54, 7))
	draw_rect(bar, INK)
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2(floorf((bar.size.x - 2) * Kudos.progress()), 5)), BAR)
	_text(sk, o + Vector2(60, 140), "Kudos %d/%d" % [GameState.kudos.size(), DataRegistry.kudos.size()], 8, MUTED)


func _text(f: Font, pos: Vector2, t: String, s: int, col: Color) -> void:
	draw_string(f, pos.floor(), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, col)


## The tier medal: ribbon tails, a rim, a highlight and the tier's little icon.
func _medal(center: Vector2, col: Color, dark: Color) -> void:
	var cx := center.floor()
	for tail: Array in [[-6, Color("d23c3c")], [2, Color("3c6edc")]]:
		var x0 := cx.x + float(tail[0])
		draw_rect(Rect2(x0, cx.y + 6, 5, 11), INK)
		draw_rect(Rect2(x0 + 1, cx.y + 7, 3, 9), tail[1])
		draw_rect(Rect2(x0 + 2, cx.y + 15, 1, 2), PAPER)  # the notch in the tail
	draw_circle(cx, 11.5, INK)
	draw_circle(cx, 10.5, dark)
	draw_circle(cx - Vector2(0.5, 0.5), 9.0, col)
	draw_arc(cx - Vector2(0.5, 0.5), 6.5, deg_to_rad(200), deg_to_rad(290), 6, Color.WHITE, 1.0)
	var rows: Array = ICONS.get(_tier_id, ICONS["bronze"])
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			if row[x] == "#":
				draw_rect(Rect2(cx.x - row.length() / 2 + x, cx.y - rows.size() / 2 + y, 1, 1), INK)


static func _wrap(font: Font, text: String, fsize: int, width: float) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in text.split(" ", false):
		var trial := word if line.is_empty() else line + " " + word
		if line.is_empty() or font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, fsize).x <= width:
			line = trial
		else:
			out.append(line)
			line = word
	if not line.is_empty():
		out.append(line)
	return out
