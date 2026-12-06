extends Node
## Knows what the player is holding (keyboard, Xbox / PlayStation / Nintendo pad, or touch) from the
## last input, and names buttons to match: label("ui_accept") is "Z", "A", "Cross", "B" (Nintendo's
## confirm is on the right... its south button is labelled B) or "tap". UI listens to scheme_changed.

signal scheme_changed(scheme: String)

const SCHEMES: PackedStringArray = ["keyboard", "xbox", "playstation", "nintendo", "touch"]
const LABELS := {
	"keyboard":    {"ui_accept": "Z", "ui_cancel": "X", "menu": "Space", "map": "M", "run": "Shift"},
	"xbox":        {"ui_accept": "A", "ui_cancel": "B", "menu": "Start", "map": "View", "run": "X"},
	"playstation": {"ui_accept": "Cross", "ui_cancel": "Circle", "menu": "Options", "map": "Create", "run": "Square"},
	"nintendo":    {"ui_accept": "B", "ui_cancel": "A", "menu": "+", "map": "-", "run": "Y"},
	"touch":       {"ui_accept": "the check button", "ui_cancel": "the back button", "menu": "the menu button", "map": "Maps on your phone", "run": "push the d-pad far"},
}

## Button art per scheme (assets/ui/buttons/, from "UI Pixel Buttons" by dizeoakamatsu; see
## tools/art_import/import_button_glyphs.py). No entry means the word is shown instead (Nintendo + and -, touch).
const GLYPH_DIR := "res://assets/ui/buttons/"
const GLYPHS := {
	"keyboard":    {"ui_accept": "key_z", "ui_cancel": "key_x", "menu": "key_space", "map": "key_m", "run": "key_shift"},
	"xbox":        {"ui_accept": "xbox_a", "ui_cancel": "xbox_b", "menu": "xbox_start", "map": "xbox_select", "run": "xbox_x"},
	"playstation": {"ui_accept": "ps_cross", "ui_cancel": "ps_circle", "menu": "ps_start", "map": "ps_select", "run": "ps_square"},
	"nintendo":    {"ui_accept": "nin_b", "ui_cancel": "nin_a", "run": "nin_y"},
}

var scheme: String = "keyboard"
var _glyph_cache := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if DisplayServer.is_touchscreen_available() and Input.get_connected_joypads().is_empty():
		scheme = "touch"


func _input(event: InputEvent) -> void:
	var detected := detect(event)
	if not detected.is_empty() and detected != scheme:
		scheme = detected
		scheme_changed.emit(scheme)


## Which scheme an event belongs to ("" if it says nothing, e.g. a tiny stick wobble).
static func detect(event: InputEvent) -> String:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return "touch"
	if event is InputEventKey or (event is InputEventMouseButton and event.device != InputEvent.DEVICE_ID_EMULATION):
		return "keyboard"
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		return brand_from_name(Input.get_joy_name(event.device))
	return ""


## Controller brand from its reported name. Unknown pads use the Xbox layout (most common).
static func brand_from_name(joy_name: String) -> String:
	var n := joy_name.to_lower()
	for word in ["playstation", "dualshock", "dualsense", "ps3", "ps4", "ps5", "sony"]:
		if word in n:
			return "playstation"
	for word in ["nintendo", "switch", "joy-con", "joycon", "pro controller"]:
		if word in n:
			return "nintendo"
	return "xbox"


## Button name for an action in the current scheme (or a given one).
func label(action: String, for_scheme: String = "") -> String:
	var s := for_scheme if not for_scheme.is_empty() else scheme
	return LABELS.get(s, LABELS["keyboard"]).get(action, action)


## The button's picture for an action in the current scheme (or a given one); null when there isn't one
## (touch, or a Nintendo +/-), so callers fall back to label().
func glyph(action: String, for_scheme: String = "") -> Texture2D:
	var s := for_scheme if not for_scheme.is_empty() else scheme
	var id: String = GLYPHS.get(s, {}).get(action, "")
	if id.is_empty():
		return null
	if not _glyph_cache.has(id):
		var path := GLYPH_DIR + id + ".png"
		_glyph_cache[id] = load(path) if ResourceLoader.exists(path) else null
	return _glyph_cache[id]


## "press Z" / "press A" / "tap the check button" style verb + button.
func press(action: String) -> String:
	return ("tap " if scheme == "touch" else "press ") + label(action)


## Every control for a scheme, as [what it does, which buttons] rows (phone > CONTROLS).
func controls(for_scheme: String = "") -> Array:
	var s := for_scheme if not for_scheme.is_empty() else scheme
	match s:
		"keyboard":
			return [["MOVE", "Arrows / WASD"], ["RUN", "Hold Shift"], ["TALK / OK", "Z / Enter"],
				["BACK", "X / Esc"], ["PHONE", "Space / Tab"], ["MAP", "M"], ["BATTLE", "1-4 pick a command"]]
		"touch":
			return [["MOVE", "D-pad (left)"], ["RUN", "Push the d-pad far"], ["TALK / OK", "Check button"],
				["BACK", "Back button"], ["PHONE", "Menu button"], ["MAP", "Phone > Maps"]]
	return [["MOVE", "D-pad / Left stick"], ["RUN", "Hold " + label("run", s)], ["TALK / OK", label("ui_accept", s)],
		["BACK", label("ui_cancel", s)], ["PHONE", label("menu", s)], ["MAP", label("map", s)]]


## The title screen's "press start" line in words that match what you're holding.
func start_prompt(fallback: String) -> String:
	match scheme:
		"keyboard":
			return "PRESS ENTER"
		"touch":
			return "TAP TO START"
	return "PRESS " + label("menu").to_upper()
