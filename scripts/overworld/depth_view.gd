class_name DepthView
extends Node2D
## Shading drawn over the ground so buildings and water have depth instead of reading as flat squares
## (2026-12-05, Brandon: "Everything needs to have depth and looks blended in with the environment").
## Light comes from the top left. Works in art pixels (a cell is OverworldTiles.ART_SIZE across; MapView scales this
## node like the tile layer) and only from tile names, so every theme gets it:
## - houses: a ridge and outline on the roof, slope shading, an eave that shades the top of the wall, shaded wall
##   ends and a shadow on the ground to the right of and below the building.
## - water: a bank face and its shadow along the top shore, outlines and a foam line on the other shores, and
##   rounded corners so ponds aren't hard rectangles.
## - cable tangles: grass growing ragged over the pile's edges (copied from the grass tile, so it matches) and the
##   pile's shadow on the grass below it. The tangle's "over" cells are drawn above characters, so MapView also
##   adds a copy of each row's lower edges (`edges_for_row`) above them.

const ROOFS := ["roof_red", "roof_blue"]
const WALLS := ["wall", "window", "door"]
const HARD := ["path", "wall", "window", "door", "floor"]   # square shores (docks, quays): no rounded grass corner
const A := OverworldTiles.ART_SIZE
const SHADE := Color(0.03, 0.05, 0.12)
const LINE := Color(0.06, 0.06, 0.1, 0.6)
const BANK := Color(0.33, 0.24, 0.15)
const BANK_TOP := Color(0.45, 0.34, 0.2)

## In draw order: [Rect2 (art pixels), Color] for shading, [Rect2, Rect2 (atlas region)] for grass from the tile set.
var rects: Array = []
var _names: Array = []   # rows of tile names
var _size := Vector2i.ZERO
var _grass := Color(0.4, 0.62, 0.28)
var _tex: Texture2D
var _grass_cell := Vector2i.ZERO


## names: rows of tile names. tex: the tile set's atlas; grass_cell: the grass tile's atlas cell.
func setup(names: Array, tex: Texture2D, grass_cell: Vector2i) -> void:
	_names = names
	_size = Vector2i(names[0].size(), names.size()) if names.size() > 0 else Vector2i.ZERO
	_tex = tex
	_grass_cell = grass_cell
	if tex != null:
		_grass = _main_color(tex.get_image(), grass_cell)
	rects = []
	for y in _size.y:
		for x in _size.x:
			var c := Vector2i(x, y)
			var n := _name(c)
			if n == "water":
				_water(c)
			elif n in ROOFS:
				_roof(c)
			elif n in WALLS:
				_wall(c)
			elif n == "cable_tangle":
				_tangle(c)
			else:
				_ground(c)
	queue_redraw()


## How many shading rects touch this cell (tests).
func shading_at(cell: Vector2i) -> int:
	var box := Rect2(Vector2(cell * A), Vector2(A, A))
	var n := 0
	for r: Array in rects:
		if (r[0] as Rect2).intersects(box):
			n += 1
	return n


## The grass drawn over the lower part of row `row`'s tangle edges, for a node above characters in that row.
func edges_for_row(row: int) -> Array:
	var out: Array = []
	var top := row * A + 14   # where the tangle's over cells start covering
	for r: Array in rects:
		var d: Rect2 = r[0]
		if r[1] is Rect2 and int(d.position.y) / A == row and d.end.y > top:
			var cut := maxf(0.0, top - d.position.y)
			var src: Rect2 = r[1]
			out.append([Rect2(d.position + Vector2(0, cut), d.size - Vector2(0, cut)), Rect2(src.position + Vector2(0, cut), src.size - Vector2(0, cut))])
	return out


func set_rects(list: Array, tex: Texture2D) -> void:
	rects = list
	_tex = tex
	queue_redraw()


func _draw() -> void:
	for r: Array in rects:
		if r[1] is Rect2:
			if _tex != null:
				draw_texture_rect_region(_tex, r[0], r[1])
		else:
			draw_rect(r[0], r[1])


static func _main_color(img: Image, cell: Vector2i) -> Color:
	var counts := {}
	for y in A:
		for x in A:
			var p := img.get_pixel(cell.x * A + x, cell.y * A + y)
			var key := Color(snappedf(p.r, 0.04), snappedf(p.g, 0.04), snappedf(p.b, 0.04))
			counts[key] = int(counts.get(key, 0)) + 1
	var best := Color(0.4, 0.62, 0.28)
	var most := 0
	for k: Color in counts:
		if counts[k] > most:
			most = counts[k]
			best = k
	return best


func _name(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.x >= _size.x or c.y >= _size.y:
		return ""
	return String(_names[c.y][c.x])


func _add(c: Vector2i, x: float, y: float, w: float, h: float, col: Color) -> void:
	rects.append([Rect2(c.x * A + x, c.y * A + y, w, h), col])


func _shade(a: float) -> Color:
	return Color(SHADE, a)


func _is_building(c: Vector2i) -> bool:
	var n := _name(c)
	return n in ROOFS or n in WALLS


func _water(c: Vector2i) -> void:
	var land := func(d: Vector2i) -> bool:
		var n := _name(c + d)
		return n != "" and n != "water"   # past the map's edge the water carries on
	var up: bool = land.call(Vector2i.UP)
	var down: bool = land.call(Vector2i.DOWN)
	var left: bool = land.call(Vector2i.LEFT)
	var right: bool = land.call(Vector2i.RIGHT)
	if up:  # the bank's face, then the shadow it throws on the water
		_add(c, 0, 0, A, 2, BANK_TOP)
		_add(c, 0, 2, A, 3, BANK)
		_add(c, 0, 5, A, 4, _shade(0.3))
		_add(c, 0, 9, A, 4, _shade(0.14))
	if left:
		_add(c, 0, 0, 2, A, LINE)
		_add(c, 2, 0, 4, A, _shade(0.2))
	if right:
		_add(c, A - 2, 0, 2, A, LINE)
		_add(c, A - 4, 0, 2, A, Color(1, 1, 1, 0.18))
	if down:
		_add(c, 0, A - 2, A, 2, LINE)
		for x in range(2, A - 2, 8):  # broken foam line along the near shore
			_add(c, x, A - 4, 5, 1, Color(1, 1, 1, 0.45))
	# Rounded corners where two shores meet; a dark pixel where shores meet inside a bend.
	var steps := [7, 5, 3, 2, 1, 1]
	for corner: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
		var side_x: bool = left if corner.x < 0 else right
		var side_y: bool = up if corner.y < 0 else down
		var soft := not _name(c + Vector2i(corner.x, 0)) in HARD and not _name(c + Vector2i(0, corner.y)) in HARD
		if side_x and side_y and soft:
			for i in steps.size():
				var w: int = steps[i]
				var x := 0 if corner.x < 0 else A - w
				var y := i if corner.y < 0 else A - 1 - i
				_add(c, x, y, w, 1, _grass)
				_add(c, w if corner.x < 0 else A - w - 2, y, 2, 1, LINE)
		elif not side_x and not side_y and land.call(corner):
			_add(c, 0 if corner.x < 0 else A - 2, 0 if corner.y < 0 else A - 3, 2, 3, LINE)


## Grass over the tangle's edges, a ragged line of 1-pixel strips copied from the grass tile at the same spot.
func _tangle(c: Vector2i) -> void:
	var g := Vector2(_grass_cell * A)
	var open := func(d: Vector2i) -> bool:
		var n := _name(c + d)
		return n != "" and n != "cable_tangle"
	for i in A:
		var h := _lip(c, i)
		if open.call(Vector2i.UP):
			_grass_strip(c, i, 0, 1, h, g)
			_add(c, i, h, 1, 1, _shade(0.35))
		if open.call(Vector2i.DOWN):
			_add(c, i, A - h - 1, 1, 1, _shade(0.35))
			_grass_strip(c, i, A - h, 1, h, g)
		if open.call(Vector2i.LEFT):
			_grass_strip(c, 0, i, h, 1, g)
			_add(c, h, i, 1, 1, _shade(0.35))
		if open.call(Vector2i.RIGHT):
			_add(c, A - h - 1, i, 1, 1, _shade(0.35))
			_grass_strip(c, A - h, i, h, 1, g)


## How far the grass reaches over the pile at position i along a side (2-8 pixels), smooth and the same every time.
func _lip(c: Vector2i, i: int) -> int:
	var t := float((c.x + c.y) * A + i)
	return 2 + int(round(3.5 * (0.5 + 0.5 * sin(t * 0.21)) + 2.0 * (0.5 + 0.5 * sin(t * 0.57 + 1.7))))


func _grass_strip(c: Vector2i, x: int, y: int, w: int, h: int, g: Vector2) -> void:
	rects.append([Rect2(c.x * A + x, c.y * A + y, w, h), Rect2(g.x + x, g.y + y, w, h)])


func _roof(c: Vector2i) -> void:
	var top := c.y
	while _name(Vector2i(c.x, top - 1)) in ROOFS:
		top -= 1
	var bottom := c.y
	while _name(Vector2i(c.x, bottom + 1)) in ROOFS:
		bottom += 1
	var height := float((bottom - top + 1) * A)
	for band in range(0, A, 4):  # lit near the ridge, darker toward the eave, in 4-pixel steps
		var t := ((c.y - top) * A + band + 2) / height
		var col := Color(1, 1, 1, 0.14 * (1.0 - t * 2.0)) if t < 0.5 else _shade(0.22 * (t * 2.0 - 1.0))
		_add(c, 0, band, A, 4, col)
	if not _name(c + Vector2i.UP) in ROOFS:  # ridge cap
		_add(c, 0, 0, A, 2, LINE)
		_add(c, 0, 2, A, 2, Color(1, 1, 1, 0.25))
	if not _name(c + Vector2i.LEFT) in ROOFS:
		_add(c, 0, 0, 2, A, LINE)
		_add(c, 2, 0, 2, A, Color(1, 1, 1, 0.12))
	if not _name(c + Vector2i.RIGHT) in ROOFS:
		_add(c, A - 6, 0, 4, A, _shade(0.18))
		_add(c, A - 2, 0, 2, A, LINE)
	if not _name(c + Vector2i.DOWN) in ROOFS:  # the eave: a fascia board with a lit lower edge
		_add(c, 0, A - 5, A, 4, LINE)
		_add(c, 0, A - 1, A, 1, Color(1, 1, 1, 0.2))


func _wall(c: Vector2i) -> void:
	if _name(c + Vector2i.UP) in ROOFS:  # under the eave
		_add(c, 0, 0, A, 5, _shade(0.38))
		_add(c, 0, 5, A, 3, _shade(0.16))
	if not _is_building(c + Vector2i.LEFT):
		_add(c, 0, 0, 2, A, LINE)
		_add(c, 2, 0, 2, A, _shade(0.1))
	if not _is_building(c + Vector2i.RIGHT):
		_add(c, A - 6, 0, 4, A, _shade(0.22))
		_add(c, A - 2, 0, 2, A, LINE)
	if not _is_building(c + Vector2i.DOWN) and _name(c) != "door":
		_add(c, 0, A - 3, A, 3, _shade(0.22))


func _ground(c: Vector2i) -> void:
	var n := _name(c)
	if n == "" or n == "tree":
		return
	if _name(c + Vector2i.UP) == "cable_tangle":  # the pile stands a little proud of the grass
		_add(c, 0, 0, A, 3, _shade(0.28))
		_add(c, 0, 3, A, 3, _shade(0.12))
	var above := _is_building(c + Vector2i.UP)
	var left := _is_building(c + Vector2i.LEFT)
	if above:  # shadow below the building, starting a little right of its left wall
		var x0 := 6 if not _is_building(c + Vector2i(-1, -1)) else 0
		_add(c, x0, 0, A - x0, 4, _shade(0.3))
		_add(c, x0, 4, A - x0, 4, _shade(0.14))
	if left:  # shadow to the right of the building, starting a little below its ridge
		var y0 := 10 if not _is_building(c + Vector2i(-1, -1)) else 0
		var y1 := 8 if above else 0
		_add(c, 0, maxf(y0, y1), 6, A - maxf(y0, y1), _shade(0.3))
		_add(c, 6, maxf(y0, y1), 4, A - maxf(y0, y1), _shade(0.14))
	elif not above and _is_building(c + Vector2i(-1, -1)):  # the corner where the two shadows meet
		_add(c, 0, 0, 6, 4, _shade(0.3))
		_add(c, 6, 0, 4, 8, _shade(0.14))
		_add(c, 0, 4, 6, 4, _shade(0.14))
