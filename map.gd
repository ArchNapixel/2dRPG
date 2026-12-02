extends TileMapLayer

# Generated world. Same seed = same world every run.
const SIZE := 100
const MID := SIZE / 2
const SEED := 1

func _ready() -> void:
	var objects: TileMapLayer = get_node("../Objects")
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	for y in SIZE:
		for x in SIZE:
			var p := Vector2i(x, y)
			var on_path: bool = (y == MID or y == MID - 1 or x == MID or x == MID - 1) and x > 0 and y > 0 and x < SIZE - 1 and y < SIZE - 1
			var ground := Vector2i(1 if (x * 7 + y * 3) % 5 == 0 else 0, 0)
			var r := rng.randf()
			if on_path:
				ground = Vector2i(4, 3)
			elif r > 0.97:
				ground = Vector2i(2, 0) # flowers
			set_cell(p, 0, ground)
			if x == 0 or y == 0 or x == SIZE - 1 or y == SIZE - 1:
				objects.set_cell(p, 0, Vector2i(5, 0)) # bush border
			elif on_path or (absi(x - MID) < 4 and absi(y - MID) < 4):
				continue # keep paths and spawn clear
			elif r < 0.02 and y >= 3:
				for i in 3: # tree: 3 tiles tall, collision on the base
					objects.set_cell(p + Vector2i(0, i - 2), 0, Vector2i(4, i))
			elif r < 0.035:
				objects.set_cell(p, 0, Vector2i(7, 3)) # rock
