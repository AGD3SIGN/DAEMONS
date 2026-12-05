class_name TitleBackdrop
extends Node2D
## Title layers 2-3 (2026-12-04, restyled to match the game): the battle's "Server Floor" arena (BattleArena),
## laid out for the 1280x720 title frame. The rack wall with blinking LEDs stands behind the logo, then the
## horizon trim, the grid floor and one wild-orange socket pad under the featured legendary. Wider or taller
## screens see more racks and floor (`view`), like the battle screen.

const S := preload("res://scripts/ui/title/title_style.gd")

var arena: BattleArena
var view := Rect2(Vector2.ZERO, S.FRAME):
	set(value):
		view = value
		arena.view_rect = value


static func arena_layout() -> BattleLayout:
	var l := BattleLayout.new()
	l.frame = S.FRAME
	l.horizon = S.HORIZON
	l.wild_pad = S.PAD
	l.show_zone_tag = false
	return l


func _init() -> void:
	arena = BattleArena.new()
	arena.layout = arena_layout()
	arena.show_host_pad = false
	arena.show_unknown_host = false
	arena.size = S.FRAME
	arena.view_rect = view
	add_child(arena)
