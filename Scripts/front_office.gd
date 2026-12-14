extends Node2D



func _ready() -> void:
	visible = true
	get_viewport().size_changed.connect(_fit_office)
	_fit_office()

func _fit_office() -> void:
	# Keep the background centered with room for either end of the pan.
	var viewport_size := get_viewport_rect().size
	var room_size: Vector2 = $Background/Sprite2D.get_rect().size * $Background/Sprite2D.scale
	var factor := maxf(1.0, maxf((viewport_size.x + 354.0) / (room_size.x * 0.75),
			(viewport_size.y + 2.0) / (room_size.y * 0.5)))
	scale = Vector2(0.75, 0.5) * factor
	position = -$Background/Sprite2D.position * scale

func load_back_scene(current_scene: int):
	if current_scene == 1:
		visible = true
	else:
		visible = false
