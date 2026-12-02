extends TileMapLayer

# Tile coords in the Tiny Town sheet. tree: sheet column of a 3-tall tree (4 green, 3 autumn).
# tree/rock/mush are chances per tile, accent is the share of flower-style ground.
const BIOMES := {
	"village":  {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(2, 0), "accent_p": 0.03, "tree": 4, "tree_p": 0.02, "rock_p": 0.015, "mush_p": 0.0},
	"forest":   {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(2, 0), "accent_p": 0.01, "tree": 4, "tree_p": 0.12, "rock_p": 0.01, "mush_p": 0.01},
	"farmland": {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(2, 0), "accent_p": 0.06, "tree": 4, "tree_p": 0.005, "rock_p": 0.005, "mush_p": 0.0},
	"autumn":   {"base": Vector2i(0, 0), "alt": Vector2i(1, 0), "accent": Vector2i(2, 0), "accent_p": 0.02, "tree": 3, "tree_p": 0.10, "rock_p": 0.01, "mush_p": 0.01},
	"swamp":    {"base": Vector2i(4, 3), "alt": Vector2i(0, 0), "accent": Vector2i(4, 3), "accent_p": 0.0, "tree": 4, "tree_p": 0.05, "rock_p": 0.03, "mush_p": 0.05},
	"mountain": {"base": Vector2i(1, 9), "alt": Vector2i(4, 3), "accent": Vector2i(1, 9), "accent_p": 0.0, "tree": 4, "tree_p": 0.01, "rock_p": 0.10, "mush_p": 0.0},
}
const SIZE := Zones.SIZE
const MID := SIZE / 2

func _ready() -> void:
	var zone: Dictionary = Zones.LIST[Zones.current]
	var b: Dictionary = BIOMES[zone.biome]
	var objects: TileMapLayer = get_node("../Objects")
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
				ground = Vector2i(4, 3)
			elif r > 1.0 - b.accent_p:
				ground = b.accent
			set_cell(p, 0, ground)
			if not inside:
				if not _near_exit(x, y, zone.exits, 1):
					objects.set_cell(p, 0, Vector2i(5, 0)) # bush border, open at exits
			elif on_path or (absi(x - MID) < 4 and absi(y - MID) < 4) or _near_exit(x, y, zone.exits, 8):
				continue # keep paths, spawn and exits clear
			elif r < b.tree_p:
				if y >= 3:
					for i in 3: # tree: 3 tiles tall, collision on the base
						objects.set_cell(p + Vector2i(0, i - 2), 0, Vector2i(b.tree, i))
			elif r < b.tree_p + b.rock_p:
				objects.set_cell(p, 0, Vector2i(7, 3)) # rock
			elif r < b.tree_p + b.rock_p + b.mush_p:
				objects.set_cell(p, 0, Vector2i(5, 2)) # mushrooms

# True if (x, y) is within d tiles of an exit gap.
func _near_exit(x: int, y: int, exits: Dictionary, d: int) -> bool:
	return (exits.has("n") and y < d and Zones.in_gap(x)) 		or (exits.has("s") and y >= SIZE - d and Zones.in_gap(x)) 		or (exits.has("w") and x < d and Zones.in_gap(y)) 		or (exits.has("e") and x >= SIZE - d and Zones.in_gap(y))
