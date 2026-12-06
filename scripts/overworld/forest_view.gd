class_name ForestView
extends Node2D
## Draws a forest as separate trees (2026-12-05: Brandon wanted tree borders to "look like the trees that are
## actually separated", not a carpet of canopy tiles). The tree art is assets/tiles/<theme>_tree.png (the painted
## front-row tree cut off its ground, then mirrored), made by tools/tiles/nature.py; MapView picks the spots.

var _tex: Texture2D
var _spots: Array[Vector3] = []


func setup(tex: Texture2D, spots: Array[Vector3]) -> void:
	_tex = tex
	_spots = spots
	queue_redraw()


func tree_count() -> int:
	return _spots.size()


func _draw() -> void:
	var art := float(OverworldTiles.ART_SIZE)
	var size := Vector2.ONE * OverworldTiles.TILE_SIZE
	for s in _spots:
		draw_texture_rect_region(_tex, Rect2(Vector2(s.x, s.y), size), Rect2(s.z * art, 0, art, art))
