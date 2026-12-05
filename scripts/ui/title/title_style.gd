class_name TitleStyle
extends RefCounted
## Every title-screen value in one place. Built to the "DAEMONS Start Screen — Style Guide" (2026-11-11), then
## restyled 2026-12-04 to match the game's battle screen ("Server Floor", docs/battle-scene-spec.md): rack wall,
## grid floor, socket pad, hard-edged panels with solid 6 px drop shadows, Silkscreen labels, VT323 terminal.
## Panel colors come from BattleStyle. Positions and sizes are in a 1280x720 frame; TitleScreen scales it to fit.

const FRAME := Vector2(1280, 720)

# --- color tokens ------------------------------------------------------------
const BG_VOID := Color("#05070f")
const ACCENT_DEFAULT := Color("#2fd8ff")
const ACCENT_PRESETS := [Color("#2fd8ff"), Color("#b6ff3b"), Color("#ff3fa4"), Color("#ffc53d")]
const LIME := Color("#b6ff3b")
const MAGENTA := Color("#ff3fa4")
const AMBER := Color("#ffc53d")
const TEXT_HI := Color("#ffffff")
const TEXT_BASE := Color("#e8fbff")
const TEXT_DIM := Color("#8fa3c8")
const FLAME := Color("#ff7a1a")
const FLAME_HOT := Color("#ffd23f")
const FLAME_SOFT := Color("#ffb27a")

# --- fonts -------------------------------------------------------------------
const DISPLAY_FONT := "res://assets/fonts/PressStart2P-Regular.ttf"
const BODY_FONT := "res://assets/fonts/VT323-Regular.ttf"

# --- layout (1280x720 frame) -------------------------------------------------
const TITLE_TOP := 54.0
const LOGO_SIZE := 92
const LOGO_LINE := 104.0
const LOGO_SPACING := 6
const LOGO_SHADOW_DROP := 6.0             # solid black, like the battle panels
const TAGLINE_PAD := Vector2(14, 8)
const TAGLINE_GAP := 14.0
const TAGLINE_SIZE := 16                  # Silkscreen, in a zone-tag panel
const TAGLINE_SPACING := 6

const HERO_POS := Vector2(440, 232)       # 400x330 stage, centered
const HERO_SIZE := Vector2(400, 330)
const HERO_CENTER := Vector2(200, 150)    # stage-local center of the sprite at rest
const SPRITE_PIXEL := 11.0
const SPRITE_GLOW := 18.0
const EMBER_COUNT := 10
const EMBER_SIZE := 6.0
const EMBER_ORIGIN := Vector2(200, 200)

const CARD_RIGHT := 64.0
const CARD_TOP := 300.0
const CARD_WIDTH := 230.0
const CARD_PAD := Vector2(18, 16)         # x = left/right, y = top/bottom
const CARD_BORDER := 3.0
const CARD_LINE_GAP := 6.0
const CARD_LABEL_SIZE := 12              # Silkscreen tag
const CARD_NAME_SIZE := 18
const CARD_SUB_SIZE := 22
const CARD_NUM_SIZE := 20

const PROMPT_TOP := 566.0
const PROMPT_SIZE := 20
const MENU_GAP := 10.0                    # between PRESS START and the menu row
const MENU_SIZE := 16
const MENU_ITEM_GAP := 28.0
const MENU_ITEM_H := 44.0
## Phones held upright (2026-11-18, Brandon: the menu is too small to read on mobile). The 1280x720 frame is
## shown at ~0.3x there, so the stacked touch menu and PRESS START get their own, bigger sizes.
const MENU_SIZE_PORTRAIT := 40
const MENU_ITEM_H_PORTRAIT := 76.0
const PROMPT_SIZE_PORTRAIT := 30
const MENU_PAD_X := 12.0
const MENU_BORDER := 2.0
const MENU_CARET := ">"                   # selected button, like the battle commands
const BOOT_RECT := Rect2(28, 640, 340, 66)   # terminal window, bottom-left
const BOOT_TITLE_H := 20.0
const BOOT_SIZE := 20
const BOOT_LINE := 19.0
const VERSION_RIGHT := 28.0
const VERSION_BOTTOM := 22.0
const VERSION_SIZE := 12                  # Silkscreen

# --- Server Floor backdrop (BattleArena) ---------------------------------------
const HORIZON := 440.0                    # rack wall above, grid floor below
const PAD := Rect2(470, 494, 340, 58)     # the legendary's socket pad (wild orange), under its feet

# --- timings (seconds) -------------------------------------------------------
const T_GLITCH := 4.5
const T_GLITCH_LIME := -0.15
const T_BOB := 3.2
const T_EMBER_MIN := 2.2
const T_EMBER_MAX := 3.7
const T_EMBER_STAGGER := 0.37
const T_BLINK_PROMPT := 1.1
const T_BOOT_LINE := 1.6
const BOOT_STEPS := 28
const T_SCAN_BAR := 6.0
const SCAN_BAR_H := 140.0


## Fixed "random" in [0, 1) from an index and a salt, so every launch looks the same.
static func hash01(i: float, salt: float = 0.0) -> float:
	var v := sin(i * 12.9898 + salt * 78.233) * 43758.5453
	return v - floorf(v)


## CSS ease-in-out (close enough: smoothstep).
static func ease_in_out(p: float) -> float:
	return p * p * (3.0 - 2.0 * p)


## CSS ease-out (close enough: quadratic).
static func ease_out(p: float) -> float:
	return 1.0 - (1.0 - p) * (1.0 - p)
