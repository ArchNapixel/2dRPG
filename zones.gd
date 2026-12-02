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
