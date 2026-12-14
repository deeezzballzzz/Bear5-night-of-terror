extends AnimatedSprite2D

func _ready() -> void:
	stop()
	visible = false

func set_open(open: bool) -> void:
	visible = true
	if open:
		play("Monitor")
		await animation_finished
	else:
		play_backwards("Monitor")
		await animation_finished
		if frame == 0:
			visible = false
