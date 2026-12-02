extends CanvasLayer

# Ark-style inventory screen, built in code. Tab/I opens, Tab/I/Esc closes. Pauses the game while open.
const COLS := 5
const SLOT := 26
const CYAN := Color(0.35, 0.85, 0.95)
const HERO := preload("res://assets/starter_village/16x16/characters/hero/hero_sheet.png")

var search: LineEdit
var info: Label
var buttons: Array[Button] = []
var counts: Array[Label] = []
var portrait: AtlasTexture
var selected := 0
var t := 0.0
var normal := _box(Color(0.02, 0.08, 0.11, 0.9), Color(0.2, 0.45, 0.52), 1, 0)
var chosen := _box(Color(0.05, 0.2, 0.26, 0.95), CYAN, 1, 0)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS # keep running while the tree is paused
	layer = 10
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.5)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.add_child(center)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	center.add_child(row)

	var inv := _panel(row, "INVENTORY")
	search = LineEdit.new()
	search.placeholder_text = "Search"
	search.text_changed.connect(func(_t: String) -> void: _refresh())
	search.text_submitted.connect(func(_t: String) -> void: search.release_focus())
	inv.add_child(search)
	var grid := GridContainer.new()
	grid.columns = COLS
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	inv.add_child(grid)
	for i in Inventory.SLOTS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(SLOT, SLOT)
		b.expand_icon = true
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void: selected = i; _refresh())
		var c := Label.new() # stack count, bottom-right corner
		c.add_theme_font_size_override("font_size", 8)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.anchor_left = 1; c.anchor_top = 1; c.anchor_right = 1; c.anchor_bottom = 1
		c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		c.grow_vertical = Control.GROW_DIRECTION_BEGIN
		b.add_child(c)
		grid.add_child(b)
		buttons.append(b)
		counts.append(c)
	info = Label.new()
	info.add_theme_font_size_override("font_size", 8)
	inv.add_child(info)

	var you := _panel(row, "YOU")
	portrait = AtlasTexture.new()
	portrait.atlas = HERO
	portrait.region = Rect2(0, 0, 24, 32)
	var pic := TextureRect.new()
	pic.texture = portrait
	pic.custom_minimum_size = Vector2(72, 96)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	you.add_child(pic)
	var name_label := Label.new()
	name_label.text = "Hero"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	you.add_child(name_label)
	you.get_parent().custom_minimum_size.x = 130

	Inventory.changed.connect(func() -> void: if visible: _refresh())

func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.physical_keycode:
		KEY_TAB:
			_toggle()
		KEY_I:
			if not search.has_focus(): # typing "i" in the search box must not close it
				_toggle()
		KEY_ESCAPE:
			if visible:
				_toggle()
		KEY_F1: # ponytail: dev-only test items, remove when world pickups exist
			for id in Inventory.ITEMS:
				Inventory.add(id, 25)

func _process(delta: float) -> void:
	if visible: # idle animation: 4 frames on row 0 of the hero sheet
		t += delta
		portrait.region = Rect2((int(t * 6) % 4) * 24, 0, 24, 32)

func _toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	search.release_focus()
	if visible:
		_refresh()

func _refresh() -> void:
	var q := search.text.to_lower()
	for i in Inventory.SLOTS:
		var s: Variant = Inventory.slots[i]
		var b := buttons[i]
		b.icon = load(Inventory.ITEMS[s.id].icon) if s != null else null
		counts[i].text = str(s.count) if s != null and s.count > 1 else ""
		var miss: bool = q != "" and (s == null or not Inventory.ITEMS[s.id].name.to_lower().contains(q))
		b.modulate.a = 0.3 if miss else 1.0
		var style := chosen if i == selected else normal
		for state in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(state, style)
	var cur: Variant = Inventory.slots[selected]
	if cur == null:
		info.text = ""
	else:
		var item: Dictionary = Inventory.ITEMS[cur.id]
		info.text = "%s  x%d  (max %d)" % [item.name, cur.count, item.stack]

# Panel with a title; returns the box that holds its content.
func _panel(parent: Control, title: String) -> VBoxContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(Color(0.04, 0.14, 0.18, 0.9), CYAN, 1, 6))
	parent.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	var l := Label.new()
	l.text = title
	l.add_theme_color_override("font_color", CYAN)
	v.add_child(l)
	return v

func _box(bg: Color, border: Color, width: int, margin: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_content_margin_all(margin)
	return s
