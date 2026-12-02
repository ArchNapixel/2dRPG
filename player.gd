extends CharacterBody2D

const SPEED := 80.0
const ANIM_FPS := 8.0

@onready var sprite: Sprite2D = $Sprite
var row := 0 # sheet rows: 0 down, 1 up, 2 left, 3 right
var t := 0.0

func _physics_process(delta: float) -> void:
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = v * SPEED
	move_and_slide()
	if v == Vector2.ZERO:
		t = 0.0
	else:
		t += delta * ANIM_FPS
		if absf(v.x) > absf(v.y):
			row = 2 if v.x < 0 else 3
		else:
			row = 1 if v.y < 0 else 0
	sprite.frame_coords = Vector2i(int(t) % 4, row)
