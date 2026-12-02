extends Control

@onready var pages := $Center

func _ready() -> void:
	$Center/Buttons/Play.pressed.connect(func(): get_tree().change_scene_to_file("res://main.tscn"))
	$Center/Buttons/About.pressed.connect(show_page.bind($Center/About))
	$Center/Buttons/Settings.pressed.connect(show_page.bind($Center/Settings))
	$Center/Buttons/Quit.pressed.connect(get_tree().quit)
	$Center/About/Back.pressed.connect(show_page.bind($Center/Buttons))
	$Center/Settings/Back.pressed.connect(show_page.bind($Center/Buttons))
	$Center/Settings/Fullscreen.toggled.connect(func(on: bool):
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED))
	$Center/Settings/Volume.value_changed.connect(func(v: float):
		AudioServer.set_bus_volume_db(0, linear_to_db(v)))
	show_page($Center/Buttons)

func show_page(page: Control) -> void:
	for p in pages.get_children():
		p.visible = p == page
	(page.get_node("Play") if page.has_node("Play") else page.get_node("Back")).grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not $Center/Buttons.visible:
		show_page($Center/Buttons)
