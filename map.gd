extends TileMapLayer

# Ground: '-' path, ',' flowers, anything else grass.
# Objects: '#' bush, 'T' tree (3 tiles tall, put it on row 2 or lower), 'o' rock.
const MAP := [
	"##############################",
	"#............................#",
	"#....T.......,...........T...#",
	"#............................#",
	"#......o.........,...........#",
	"#.....................o......#",
	"#.....,.........T............#",
	"#----------------------------#",
	"#----------------------------#",
	"#............................#",
	"#..T..........,..............#",
	"#.........o..................#",
	"#..........................T.#",
	"#...,........................#",
	"#............................#",
	"##############################",
]

func _ready() -> void:
	for y in MAP.size():
		for x in MAP[y].length():
			var c: String = MAP[y][x]
			var p := Vector2i(x, y)
			var ground := Vector2i(1 if (x * 7 + y * 3) % 5 == 0 else 0, 0)
			if c == "-": ground = Vector2i(4, 3)
			elif c == ",": ground = Vector2i(2, 0)
			set_cell(p, 0, ground)
			match c:
				"#": get_node("../Objects").set_cell(p, 0, Vector2i(5, 0))
				"o": get_node("../Objects").set_cell(p, 0, Vector2i(7, 3))
				"T":
					for i in 3:
						get_node("../Objects").set_cell(p + Vector2i(0, i - 2), 0, Vector2i(4, i))
