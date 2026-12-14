extends Camera2D

@export var max_scroll_offset: float = 300.0
@export var scroll_speed: float = 3.0
@export var smooth_weight: float = 10.0
@export var edge_zone_range: float = 0.10

var _target_pan: float = 0.0
var _current_pan: float = 0.0
var monitor_open := false

var is_turning:bool = false

func _process(delta: float) -> void:
	if is_turning or monitor_open:
		return
	var viewport_width := get_viewport_rect().size.x
	var mouse_x := get_viewport().get_mouse_position().x
	var edge_zone := viewport_width * edge_zone_range
	
	var pan_input := 0.0
	if mouse_x < edge_zone:
		pan_input = -((edge_zone - mouse_x) / edge_zone) 
	elif mouse_x > viewport_width - edge_zone:
		pan_input = (mouse_x - (viewport_width - edge_zone)) / edge_zone
	
	pan_input += Input.get_axis("ui_left", "ui_right")
	pan_input = clampf(pan_input, -1.0, 1.0)
	
	_target_pan = clampf(_target_pan + pan_input * scroll_speed * delta, -1.0, 1.0)
	_current_pan = lerpf(_current_pan, _target_pan, 1.0 - exp(-smooth_weight * delta))
	
	# moving the camera 2d horizontal offset
	offset.x = _current_pan * max_scroll_offset

	
func set_turning(turning: bool) -> void:
	is_turning = turning

func reset_pan() -> void:
	_target_pan = 0.0
	_current_pan = 0.0
	offset.x = 0.0
