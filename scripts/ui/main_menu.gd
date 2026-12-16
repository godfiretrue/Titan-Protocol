extends Control

## Small menu that bridges the Warp Studio splash to the first mission.

@onready var _start_button: Button = $MenuMargin/Column/StartButton
@onready var _quit_button: Button = $MenuMargin/Column/QuitButton

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_start_button.pressed.connect(_on_start_pressed)
	_quit_button.pressed.connect(_on_quit_pressed)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/levels/greybox_arena.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
