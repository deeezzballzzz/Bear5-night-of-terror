extends Control

@export var main_menu: String
@export var display_seconds := 3.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await get_tree().create_timer(display_seconds).timeout
	SceneLoader.load_scene(main_menu)
