extends Node2D
signal turnedAround


func _ready() -> void:
	visible = false

func load_back_scene(current_scene: int):
	if current_scene == 2:
		visible = true
		turnedAround.emit()
	else:
		visible = false
