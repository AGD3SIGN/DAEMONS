class_name LegendaryEvent
extends MapEvent
## A legendary Forgeling waiting on the map (2026-12-04: Pyrewall back at Port 443 after the game). Solid.
## It idles on the first two frames of its art; press A facing it and it opens its wings (the rest of the
## frames), says its "dialogue" if it has one, and a wild battle starts. Catching or beating it sets
## "flag", which keeps it off the map for good; running or losing leaves it waiting. "requires_flag"
## keeps it away until the story gets there.
## Story options (2026-12-05, the Pyrewall arc): "battle": false makes it watch-only (wings and dialogue, no fight;
## "flag" is then the story flag that sends it away). "uncatchable" and "flees_after" (turns) make the fight a story
## fight: no Quarantine Keys, it breaks away on its own, and the flag is set on any ending but running.
## A corrupted legendary is drawn with a glitch tint (GLITCH_TINT).
## Art: assets/sprites/overworld/<sprite>.png, one row of FRAME_SIZE poses standing on the bottom edge
## (tools/art_import/import_legendary_art.py overworld). "sprite" defaults to "<species>_overworld".

const FRAME_SIZE := Vector2i(40, 32)
const IDLE_FRAME_TIME := 0.6
const SPREAD_FRAME_TIME := 0.18
const SPREAD_HOLD := 0.5
const GLITCH_TINT := Color(1.0, 0.55, 0.75)

@export var species_id: String = ""
@export var level: int = 50
@export var corrupted: bool = false
@export var dialogue_id: String = ""
@export var flag: String = ""
@export var requires_flag: String = ""
@export var sprite_id: String = ""
@export var battle: bool = true
@export var uncatchable: bool = false
@export var flees_after: int = 0

var spreading := false
var sprite: Sprite2D
var _clock := 0.0


static func sprite_path(id: String) -> String:
	return "res://assets/sprites/overworld/%s.png" % id


func configure(data: Dictionary) -> void:
	super.configure(data)
	species_id = data["species"]
	level = int(data["level"])
	corrupted = data.get("corrupted", false)
	dialogue_id = data.get("dialogue", "")
	flag = data["flag"]
	requires_flag = data.get("requires_flag", "")
	sprite_id = data.get("sprite", species_id + "_overworld")
	battle = data.get("battle", true)
	uncatchable = data.get("uncatchable", false)
	flees_after = int(data.get("flees_after", 0))


## Extra battle config for the fight: the done flag, plus the story-fight keys.
func battle_config() -> Dictionary:
	var extra := {"done_flag": flag}
	if uncatchable or flees_after > 0:
		extra.merge({"uncatchable": uncatchable, "foe_flees_after": flees_after, "story": true})
	return extra


## On the map right now: the story has reached it and it hasn't been caught or beaten.
func present() -> bool:
	if not requires_flag.is_empty() and not GameState.flags.get(requires_flag, false):
		return false
	return not GameState.flags.get(flag, false)


func _ready() -> void:
	z_index = CharacterSprites.depth(cell.y)
	sprite = Sprite2D.new()
	sprite.texture = load(sprite_path(sprite_id))
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if corrupted:
		sprite.modulate = GLITCH_TINT
	sprite.hframes = maxi(1, sprite.texture.get_width() / FRAME_SIZE.x)
	var tile := OverworldTiles.TILE_SIZE
	sprite.offset = Vector2((tile - FRAME_SIZE.x) / 2, tile - FRAME_SIZE.y)  # centered, feet on its tile
	add_child(sprite)
	visible = present()
	if world != null and visible:
		world.map.occupied[cell] = self


func _process(delta: float) -> void:
	if spreading or not visible:
		return
	_clock += delta
	sprite.frame = int(_clock / IDLE_FRAME_TIME) % mini(2, sprite.hframes)


func can_interact() -> bool:
	return visible and not spreading


func interact() -> void:
	spreading = true
	var scale := world.time_scale if world != null else 1.0
	for f in range(2, sprite.hframes):
		sprite.frame = f
		await get_tree().create_timer(SPREAD_FRAME_TIME * scale).timeout
	AudioManager.play_sfx("confirm")
	await get_tree().create_timer(SPREAD_HOLD * scale).timeout
	if world != null:
		if not dialogue_id.is_empty():
			await world.run_dialogue(dialogue_id)
		if battle:
			await world.start_wild_battle(species_id, level, corrupted, battle_config())
	spreading = false
	sprite.frame = 0
