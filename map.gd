extends TileMapLayer

# Ground: tile coords in ground_tileset.png (row 0: grass 0-3, dirt 4-7, cobble 8-10, sand 11).
# trees/rocks: sprite names in starter_village/16x16/nature/, picked at random.
# tree_p/rock_p/mush_p are chances per tile, accent_p is the share of accent ground.
const PATH := Vector2i(8, 0)
const NATURE := "res://assets/starter_village/16x16/nature/%s.png"
# Blocking footprint (px) at the base of each sprite. Sprites not listed can be walked through.
const SOLID := {
	"bush_green": Vector2(16, 16),
	"tree_oak": Vector2(8, 6), "tree_oak_large": Vector2(10, 6), "tree_oak_small": Vector2(6, 6),
	"tree_apple": Vector2(8, 6), "tree_round_autumn": Vector2(8, 6),
	"tree_pine": Vector2(6, 6), "tree_pine_large": Vector2(8, 6), "tree_pine_small": Vector2(6, 6),
	"rock_small": Vector2(8, 6), "rock_medium": Vector2(12, 8), "rock_mossy": Vector2(16, 10), "rock_large": Vector2(20, 10),
}
const BIOMES := {
	"village":  {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(2, 0), "accent_p": 0.03, "trees": ["tree_oak", "tree_oak_small", "tree_pine"], "tree_p": 0.02, "rocks": ["rock_small", "rock_medium"], "rock_p": 0.015, "mush_p": 0.0},
	"forest":   {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(3, 0), "accent_p": 0.01, "trees": ["tree_oak", "tree_oak_large", "tree_pine", "tree_pine_large"], "tree_p": 0.12, "rocks": ["rock_small", "rock_mossy"], "rock_p": 0.01, "mush_p": 0.01},
	"farmland": {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(4, 0), "accent_p": 0.06, "trees": ["tree_apple", "tree_oak"], "tree_p": 0.005, "rocks": ["rock_small"], "rock_p": 0.005, "mush_p": 0.0},
	"autumn":   {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(2, 0), "accent_p": 0.02, "trees": ["tree_round_autumn"], "tree_p": 0.10, "rocks": ["rock_small", "rock_medium"], "rock_p": 0.01, "mush_p": 0.01},
	"swamp":    {"base": Vector2i(5, 0), "alt": Vector2i(0, 0), "accent": Vector2i(5, 0), "accent_p": 0.0, "trees": ["tree_oak_small", "tree_pine_small"], "tree_p": 0.05, "rocks": ["rock_mossy"], "rock_p": 0.03, "mush_p": 0.05},
	"mountain": {"base": Vector2i(9, 0), "alt": Vector2i(10, 0), "accent": Vector2i(9, 0), "accent_p": 0.0, "trees": ["tree_pine", "tree_pine_small"], "tree_p": 0.01, "rocks": ["rock_medium", "rock_large", "rock_mossy"], "rock_p": 0.10, "mush_p": 0.0},
}
const SIZE := Zones.SIZE
const MID := SIZE / 2

func _ready() -> void:
	var zone: Dictionary = Zones.LIST[Zones.current]
	var b: Dictionary = BIOMES[zone.biome]
	get_node("../HUD/ZoneName").text = "%s  (danger %d)" % [zone.name, zone.danger]
	get_node("../Player").position = Zones.arrive
	var rng := RandomNumberGenerator.new()
	rng.seed = zone.seed
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var inside := x > 0 and y > 0 and x < SIZE - 1 and y < SIZE - 1
			var on_path: bool = zone.biome == "village" and (y == MID or y == MID - 1 or x == MID or x == MID - 1)
			var r := rng.randf()
			var ground: Vector2i = b.alt if (x * 7 + y * 3) % 5 == 0 else b.base
			if on_path:
				ground = PATH
			elif r > 1.0 - b.accent_p:
				ground = b.accent
			set_cell(p, 0, ground)
			if not inside:
				if not _near_exit(x, y, zone.exits, 1):
					_put(p, "bush_green") # bush border, open at exits
			elif on_path or (absi(x - MID) < 4 and absi(y - MID) < 4) or _near_exit(x, y, zone.exits, 8):
				continue # keep paths, spawn and exits clear
			elif r < b.tree_p:
				if y >= 4: # trees are up to 4 tiles tall, keep them on the map
					_put(p, b.trees[rng.randi() % b.trees.size()])
			elif r < b.tree_p + b.rock_p:
				_put(p, b.rocks[rng.randi() % b.rocks.size()])
			elif r < b.tree_p + b.rock_p + b.mush_p:
				_put(p, "mushrooms_red")

# Place a nature sprite standing on the bottom edge of tile p. y-sorted by the Main node.
func _put(p: Vector2i, sprite_name: String) -> void:
	var s := Sprite2D.new()
	var tex: Texture2D = load(NATURE % sprite_name)
	s.texture = tex
	s.centered = false
	s.offset = Vector2(-(tex.get_width() >> 1), -tex.get_height())
	s.position = Vector2(p.x * 16 + 8, p.y * 16 + 16)
	if SOLID.has(sprite_name):
		var rect := RectangleShape2D.new()
		rect.size = SOLID[sprite_name]
		var shape := CollisionShape2D.new()
		shape.shape = rect
		shape.position.y = -rect.size.y / 2
		var body := StaticBody2D.new()
		body.add_child(shape)
		s.add_child(body)
	get_parent().add_child.call_deferred(s)

# True if (x, y) is within d tiles of an exit gap.
func _near_exit(x: int, y: int, exits: Dictionary, d: int) -> bool:
	return (exits.has("n") and y < d and Zones.in_gap(x)) 		or (exits.has("s") and y >= SIZE - d and Zones.in_gap(x)) 		or (exits.has("w") and x < d and Zones.in_gap(y)) 		or (exits.has("e") and x >= SIZE - d and Zones.in_gap(y))
