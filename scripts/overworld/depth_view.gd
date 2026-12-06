class_name DepthView
extends Node2D
## Shading drawn over the ground so buildings and water have depth instead of reading as flat squares
## (2026-12-05, Brandon: "Everything needs to have depth and looks blended in with the environment").
## Light comes from the top left. Works in art pixels (a cell is OverworldTiles.ART_SIZE across; MapView scales this
## node like the tile layer) and only from tile names, so every theme gets it:
## - houses, closer to the handheld games' (2026-12-05, Brandon: "take a look at the houses"): the wall carries on
##   up through the lower half of the roof's bottom row (copied from the wall tile), so walls are 1.5 tiles tall
##   with no map changes; the roof overhangs the walls by 3 pixels with a fascia along its eave, a ridge, an outline
##   and slope shading; walls get shaded ends and a stone foundation; doors a step; the ground the building's
##   shadow to the right and below. Buildings draw in a second pass so overhangs sit over the ground shading.
## - paths: grass grows a little ragged over their edges (not docks).
## - water: a bank face and its shadow along the top shore, outlines and a foam line on the other shores, and
##   rounded corners so ponds aren't hard rectangles.
## - cable tangles (indoor themes; outdoors the hot zone is tall grass, tools/tiles/nature.py): grass growing ragged
##   over the pile's edges (copied from the grass tile, so it matches) and the
##   pile's shadow on the grass below it. The tangle's "over" cells are drawn above characters, so MapView also
##   adds a copy of each row's lower edges (`edges_for_row`) above them.

const ROOFS := ["roof_red", "roof_blue"]
const WALLS := ["wall", "window", "door"]
const HARD := ["path", "wall", "window", "door", "floor"]   # square shores (docks, quays): no rounded grass corner
## Themes drawn outdoors, where the hot zone is tall grass (keep in step with OUTDOOR in tools/tiles/nature.py).
const OUTDOOR := ["town", "harbor", "terraces", "construction", "cloud", "security", "turbine_hall", "dead_zone"]
const PLANK_PATHS := ["harbor"]   # paths that are docks: no grass over their edges
const SOFT := ["grass", "flowers", "decor_a", "decor_b", "prop_a", "prop_b", "prop_c", "prop_d", "sign"]
const STONE := Color(0.76, 0.73, 0.66)
const A := OverworldTiles.ART_SIZE
const SHADE := Color(0.03, 0.05, 0.12)
const LINE := Color(0.06, 0.06, 0.1, 0.6)
const BANK := Color(0.33, 0.24, 0.15)
const BANK_TOP := Color(0.45, 0.34, 0.2)

## In draw order: [Rect2 (art pixels), Color] for shading, [Rect2, Rect2 (atlas region)] for art from the tile set
## ([Rect2, Rect2, "tangle"] for grass over a cable tangle's edge).
var rects: Array = []
var _names: Array = []   # rows of tile names
var _size := Vector2i.ZERO
var _grass := Color(0.4, 0.62, 0.28)
var _tex: Texture2D
var _grass_cell := Vector2i.ZERO
var _cells: Dictionary = {}   # tile name -> its atlas cell
var _theme := ""


## names: rows of tile names. tex: the tile set's atlas; cells: atlas cell per tile name (grass, wall and the roofs
## at least). theme: the tile set's theme.
func setup(names: Array, tex: Texture2D, cells: Dictionary, theme: String = "") -> void:
	_names = names
	_size = Vector2i(names[0].size(), names.size()) if names.size() > 0 else Vector2i.ZERO
	_tex = tex
	_cells = cells
	_theme = theme
	_grass_cell = cells.get("grass", Vector2i.ZERO)
	if tex != null:
		_grass = _main_color(tex.get_image(), _grass_cell)
	rects = []
	for y in _size.y:
		for x in _size.x:
			var c := Vector2i(x, y)
			var n := _name(c)
			if n == "water":
				_water(c)
			elif n == "cable_tangle":
				if not theme in OUTDOOR:
					_tangle(c)
			elif n == "path":
				_path(c)
			if not _is_building(c):
				_ground(c)
	for y in _size.y:  # buildings last, so their overhangs cover the ground's shading
		for x in _size.x:
			var c := Vector2i(x, y)
			if _name(c) in ROOFS:
				_roof(c)
			elif _name(c) in WALLS:
				_wall(c)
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


func _grass_strip(c: Vector2i, x: int, y: int, w: int, h: int, g: Vector2, tag := "tangle") -> void:
	var r := [Rect2(c.x * A + x, c.y * A + y, w, h), Rect2(g.x + x, g.y + y, w, h)]
	if tag != "":
		r.append(tag)
	rects.append(r)


## Grass a little ragged over a path's edges (1-4 pixels), with a soft shadow line where it meets the path.
func _path(c: Vector2i) -> void:
	if _theme in PLANK_PATHS:
		return
	var g := Vector2(_grass_cell * A)
	var soft := func(d: Vector2i) -> bool:
		return _name(c + d) in SOFT
	for i in A:
		var h := 1 + (_lip(c, i) - 2) / 2
		if soft.call(Vector2i.UP):
			_grass_strip(c, i, 0, 1, h, g, "")
			_add(c, i, h, 1, 1, _shade(0.2))
		if soft.call(Vector2i.DOWN):
			_add(c, i, A - h - 1, 1, 1, _shade(0.2))
			_grass_strip(c, i, A - h, 1, h, g, "")
		if soft.call(Vector2i.LEFT):
			_grass_strip(c, 0, i, h, 1, g, "")
			_add(c, h, i, 1, 1, _shade(0.2))
		if soft.call(Vector2i.RIGHT):
			_add(c, A - h - 1, i, 1, 1, _shade(0.2))
			_grass_strip(c, A - h, i, h, 1, g, "")


func _art(c: Vector2i, dest: Rect2, tile_name: String, src: Rect2) -> void:
	var at: Vector2i = _cells.get(tile_name, Vector2i(-1, -1))
	if at.x < 0:
		return
	rects.append([Rect2(Vector2(c * A) + dest.position, dest.size), Rect2(Vector2(at * A) + src.position, src.size)])


func _roof(c: Vector2i) -> void:
	var n := _name(c)
	var top := c.y
	while _name(Vector2i(c.x, top - 1)) in ROOFS:
		top -= 1
	var bottom := c.y
	while _name(Vector2i(c.x, bottom + 1)) in ROOFS:
		bottom += 1
	var over_wall := _name(Vector2i(c.x, bottom + 1)) in WALLS
	var eave := A / 2 if c.y == bottom and over_wall else A   # where this cell's roof ends
	var height := float((bottom - top) * A + (A / 2 if over_wall else A))
	var open_l := not _is_building(c + Vector2i.LEFT)
	var open_r := not _is_building(c + Vector2i.RIGHT)
	for band in range(0, eave, 4):  # lit near the ridge, darker toward the eave, in 4-pixel steps
		var t := ((c.y - top) * A + band + 2) / height
		var col := Color(1, 1, 1, 0.14 * (1.0 - t * 2.0)) if t < 0.5 else _shade(0.24 * (t * 2.0 - 1.0))
		_add(c, 0, band, A, 4, col)
	if eave < A:  # the wall carries on up under the eave
		_art(c, Rect2(0, eave, A, A - eave), "wall", Rect2(0, eave, A, A - eave))
		_add(c, 0, eave, A, 4, _shade(0.4))
		_add(c, 0, eave + 4, A, 3, _shade(0.16))
		if open_l:
			_add(c, 0, eave, 2, A - eave, LINE)
			_add(c, 2, eave, 2, A - eave, _shade(0.1))
		if open_r:
			_add(c, A - 6, eave, 4, A - eave, _shade(0.22))
			_add(c, A - 2, eave, 2, A - eave, LINE)
	# The roof overhangs the walls by 3 pixels each side.
	var ov := 3
	if open_l:
		_art(c, Rect2(-ov, 0, ov, eave), n, Rect2(0, 0, ov, eave))
		_add(c, -ov, 0, ov, eave, Color(1, 1, 1, 0.1))
		_add(c, -ov - 1, 0, 1, eave, LINE)
	if open_r:
		_art(c, Rect2(A, 0, ov, eave), n, Rect2(A - ov, 0, ov, eave))
		_add(c, A, 0, ov, eave, _shade(0.2))
		_add(c, A + ov, 0, 1, eave, LINE)
	var x0 := -ov - 1 if open_l else 0
	var x1 := A + ov + 1 if open_r else A
	if not _name(c + Vector2i.UP) in ROOFS:  # ridge cap
		_add(c, x0, 0, x1 - x0, 2, LINE)
		_add(c, x0 + 1, 2, x1 - x0 - 2, 2, Color(1, 1, 1, 0.25))
	if eave < A or not _name(c + Vector2i.DOWN) in ROOFS:  # the eave: a fascia board with a lit lower edge
		_add(c, x0, eave - 4, x1 - x0, 3, LINE)
		_add(c, x0, eave - 1, x1 - x0, 1, Color(1, 1, 1, 0.22))


func _wall(c: Vector2i) -> void:
	if _name(c + Vector2i.UP) in ROOFS:  # the wall carries on from above: cover the tile's painted top edge
		_art(c, Rect2(0, 0, A, 4), "wall", Rect2(0, 20, A, 4))
		if not _is_building(c + Vector2i.LEFT):
			_add(c, 2, 0, 2, 4, _shade(0.1))
		if not _is_building(c + Vector2i.RIGHT):
			_add(c, A - 6, 0, 4, 4, _shade(0.22))
	if not _is_building(c + Vector2i.LEFT):
		_add(c, 0, 0, 2, A, LINE)
		_add(c, 2, 0, 2, A, _shade(0.1))
	if not _is_building(c + Vector2i.RIGHT):
		_add(c, A - 6, 0, 4, A, _shade(0.22))
		_add(c, A - 2, 0, 2, A, LINE)
	if not _is_building(c + Vector2i.DOWN) and _name(c) != "door":  # stone foundation
		_add(c, 0, A - 5, A, 1, Color(1, 1, 1, 0.18))
		_add(c, 0, A - 4, A, 4, Color(STONE.darkened(0.25), 0.9))
		for x in range(0, A, 8):
			_add(c, x + (4 if c.x % 2 else 0), A - 4, 1, 4, _shade(0.35))
		_add(c, 0, A - 1, A, 1, LINE)


func _ground(c: Vector2i) -> void:
	var n := _name(c)
	if n == "" or n == "tree":
		return
	if _name(c + Vector2i.UP) == "cable_tangle" and not _theme in OUTDOOR:  # the pile stands proud of the grass
		_add(c, 0, 0, A, 3, _shade(0.28))
		_add(c, 0, 3, A, 3, _shade(0.12))
	if _name(c + Vector2i.UP) == "door":  # a stone step
		_add(c, 5, 0, 22, 3, STONE)
		_add(c, 5, 0, 22, 1, Color(1, 1, 1, 0.3))
		_add(c, 5, 3, 22, 1, _shade(0.4))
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
