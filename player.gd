extends CharacterBody2D

const SPEED := 80.0
const ANIM_FPS := 10.0
const ZOOMS := [0.5, 1.0, 2.0, 3.0] # 0.5 shows exactly one zone's width, 3 is max zoom in

@onready var sprite: Sprite2D = $Sprite
var row := 0 # sheet rows: 0 down, 1 up, 2 left, 3 right
var t := 0.0
var leaving := false

func _ready() -> void:
	_apply_zoom()

# ponytail: zoom keys are hardcoded; move to input actions when keybinds are configurable.
func _unhandled_input(event: InputEvent) -> void:
	var step := 0
	if event is InputEventMouseButton and event.pressed:
		step = 1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else 0
	elif event is InputEventKey and event.pressed and not event.echo:
		step = 1 if event.physical_keycode == KEY_EQUAL else -1 if event.physical_keycode == KEY_MINUS else 0
	if step != 0:
		Zones.zoom_step = clampi(Zones.zoom_step + step, 0, ZOOMS.size() - 1)
		_apply_zoom()

func _apply_zoom() -> void:
	$Camera2D.zoom = Vector2.ONE * ZOOMS[Zones.zoom_step]

func _physics_process(delta: float) -> void:
	if leaving:
		return
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = v * SPEED
	move_and_slide()
	var edge := Zones.SIZE * 16
	var side := "w" if position.x < 0 else "e" if position.x > edge else "n" if position.y < 0 else "s" if position.y > edge else ""
	if side != "" and Zones.go(side, position):
		leaving = true
		get_tree().reload_current_scene()
		return
	if v == Vector2.ZERO:
		t = 0.0
	else:
		t += delta * ANIM_FPS
		if absf(v.x) > absf(v.y):
			row = 2 if v.x < 0 else 3
		else:
			row = 1 if v.y < 0 else 0
	# hero sheet: 3 rows per direction (idle, walk, attack), 6 columns
	sprite.frame_coords = Vector2i(int(t) % 6, row * 3 + (0 if v == Vector2.ZERO else 1))
