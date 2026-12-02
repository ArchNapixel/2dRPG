class_name Zones

# Fixed world: 6 zones, all SIZE x SIZE tiles. exits = neighbour zone per side (used once transitions exist).
const SIZE := 60
const LIST := {
	"hearthvale": {"name": "Hearthvale", "biome": "village", "danger": 1, "seed": 1,
		"exits": {"n": "stonepeak", "w": "whisperwood", "e": "mistmarsh", "s": "goldfields"}},
	"whisperwood": {"name": "Whisperwood", "biome": "forest", "danger": 2, "seed": 2,
		"exits": {"e": "hearthvale", "s": "amberfall"}},
	"goldfields": {"name": "Goldfields", "biome": "farmland", "danger": 1, "seed": 3,
		"exits": {"n": "hearthvale", "w": "amberfall"}},
	"amberfall": {"name": "Amberfall", "biome": "autumn", "danger": 2, "seed": 4,
		"exits": {"n": "whisperwood", "e": "goldfields"}},
	"mistmarsh": {"name": "Mistmarsh", "biome": "swamp", "danger": 3, "seed": 5,
		"exits": {"w": "hearthvale"}},
	"stonepeak": {"name": "Stonepeak", "biome": "mountain", "danger": 4, "seed": 6,
		"exits": {"s": "hearthvale"}},
}

static var current := "hearthvale"
static var zoom_step := 1 # index into Player.ZOOMS, kept across zone reloads

# Opening in the border is GAP_HALF*2 tiles wide, centred on the zone.
const GAP_HALF := 3
static var arrive := Vector2(SIZE * 8 + 8, SIZE * 8 + 8) # where the player appears (px)

static func in_gap(i: int) -> bool:
	return i >= SIZE / 2 - GAP_HALF and i < SIZE / 2 + GAP_HALF

# Leave the current zone through `side` ("n","s","e","w") from pixel position `pos`.
# Returns false if that side has no exit.
static func go(side: String, pos: Vector2) -> bool:
	var exits: Dictionary = LIST[current].exits
	if not exits.has(side):
		return false
	current = exits[side]
	var far := SIZE * 16 - 24.0
	match side:
		"n": arrive = Vector2(pos.x, far)
		"s": arrive = Vector2(pos.x, 24.0)
		"w": arrive = Vector2(far, pos.y)
		"e": arrive = Vector2(24.0, pos.y)
	return true
