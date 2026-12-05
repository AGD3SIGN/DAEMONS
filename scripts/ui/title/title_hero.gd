class_name TitleHero
extends Node2D
## Title layer 4, the 400x330 hero stage: rising embers and the featured legendary (bobbing, flame flicker /
## core pulse / eye blink in a shader) with a faint flame glow. It stands on the backdrop's socket pad.
## The sprite comes from data/title_screen.json, in one of two forms:
##   pixel map: "half" (the LEFT half, mirrored), "palette", "anim" (palette char -> animation)
##   image:     "image" (a PNG), "kinds" (its animation map, see tools/art_import/import_title_art.py),
##              "pixel" (screen px per sprite pixel) and "lid" (the eyelid color shown when it blinks)

const S := preload("res://scripts/ui/title/title_style.gd")
const SHADER := preload("res://scripts/ui/title/legendary_sprite.gdshader")
const KINDS := {"flicker": 1, "core_accent": 2, "core": 3, "eye": 4}

var time := 0.0          # always running (flicker, pulse, blink, embers)
var motion := 0.0        # stops when reduced motion is on (bob)
var accent := S.ACCENT_DEFAULT:
	set(value):
		accent = value
		if _material:
			_material.set_shader_parameter("accent", value)

var sprite: Sprite2D
var sprite_size := Vector2i.ZERO
var pixel_scale := S.SPRITE_PIXEL
var _material: ShaderMaterial
var _silhouette: Texture2D


## Full sprite rows from the stored left half: each row padded to 16 with "." and mirrored.
static func mirror_rows(half: Array) -> PackedStringArray:
	var rows := PackedStringArray()
	for row: String in half:
		var h := row.rpad(16, ".")
		rows.append(h + h.reverse())
	return rows


## {"image", "kinds", "silhouette"} Images for a sprite record (see data/title_screen.json).
static func build_images(sprite_data: Dictionary, accent_color: Color) -> Dictionary:
	if sprite_data.has("image"):
		return _images_from_files(sprite_data)
	var rows := mirror_rows(sprite_data["half"])
	var palette: Dictionary = sprite_data.get("palette", {})
	var anim: Dictionary = sprite_data.get("anim", {})
	var w := rows[0].length()
	var h := rows.size()
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var kinds := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var sil := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var ch := rows[y][x]
			if ch == "." or not palette.has(ch):
				continue
			var spec := str(palette[ch])
			img.set_pixel(x, y, accent_color if spec == "accent" else Color(spec))
			var kind: int = KINDS.get(anim.get(ch, ""), 0)
			kinds.set_pixel(x, y, Color8(kind * 40, 0, 0, 255))
			sil.set_pixel(x, y, S.FLAME)
	return {"image": img, "kinds": kinds, "silhouette": sil}


static func _images_from_files(sprite_data: Dictionary) -> Dictionary:
	var img: Image = (load(str(sprite_data["image"])) as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	var kinds: Image = (load(str(sprite_data["kinds"])) as Texture2D).get_image()
	kinds.convert(Image.FORMAT_RGBA8)
	var sil := Image.create(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				sil.set_pixel(x, y, S.FLAME)
	return {"image": img, "kinds": kinds, "silhouette": sil}


func setup(sprite_data: Dictionary) -> void:
	var images := build_images(sprite_data, accent)
	var img: Image = images["image"]
	sprite_size = img.get_size()
	pixel_scale = float(sprite_data.get("pixel", S.SPRITE_PIXEL))
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("kinds", ImageTexture.create_from_image(images["kinds"]))
	_material.set_shader_parameter("sprite_size", Vector2(sprite_size))
	_material.set_shader_parameter("accent", accent)
	_material.set_shader_parameter("lid", Color(str(sprite_data["lid"])) if sprite_data.has("lid") else Color(0, 0, 0, 0))
	_silhouette = ImageTexture.create_from_image(images["silhouette"])
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(sprite)
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.material = _material
	sprite.scale = Vector2.ONE * pixel_scale
	_update()


func ring_center() -> Vector2:
	return S.HERO_CENTER


func sprite_rect() -> Rect2:
	var size := Vector2(sprite_size) * pixel_scale
	return Rect2(ring_center() - size / 2.0 + Vector2(0, bob()), size)


## 0 at rest, 1 at the top of the bob (3.2 s ease-in-out up and back).
func bob_amount() -> float:
	var p := fposmod(motion / S.T_BOB, 1.0)
	return S.ease_in_out(p * 2.0) if p < 0.5 else S.ease_in_out(2.0 - p * 2.0)


func bob() -> float:
	return -14.0 * bob_amount()


func _process(_delta: float) -> void:
	_update()


func _update() -> void:
	if sprite == null:
		return
	sprite.position = sprite_rect().position
	_material.set_shader_parameter("time", time)
	queue_redraw()


func _draw() -> void:
	if sprite == null:
		return
	_draw_embers()
	_draw_glow()


func _draw_embers() -> void:
	for i in S.EMBER_COUNT:
		var dur := lerpf(S.T_EMBER_MIN, S.T_EMBER_MAX, S.hash01(i, 11.0))
		var p := fposmod((time - i * S.T_EMBER_STAGGER) / dur, 1.0)
		var e := S.ease_out(p)
		var start := S.EMBER_ORIGIN + Vector2(lerpf(-100, 100, S.hash01(i, 12.0)), 0)
		var drift := lerpf(-60, 60, S.hash01(i, 13.0))
		var pos := start + Vector2(drift * e, -260.0 * e)
		var alpha := p / 0.15 if p < 0.15 else 1.0 - (p - 0.15) / 0.85
		var color: Color = S.FLAME if i % 2 == 0 else S.FLAME_HOT
		draw_rect(Rect2(pos - Vector2.ONE * S.EMBER_SIZE / 2.0, Vector2.ONE * S.EMBER_SIZE), Color(color, clampf(alpha, 0, 1)))


## A faint flame glow (40%): the silhouette stamped around the sprite.
func _draw_glow() -> void:
	var r := sprite_rect()
	for ring in 3:
		var radius := S.SPRITE_GLOW * (ring + 1) / 3.0
		for a in 8:
			var off := Vector2.from_angle(TAU * a / 8.0 + ring * 0.4) * radius
			draw_texture_rect(_silhouette, Rect2(r.position + off, r.size), false, Color(1, 1, 1, 0.4 * 0.09 * (1.0 - ring * 0.25)))
