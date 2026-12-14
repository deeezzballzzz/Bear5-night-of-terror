extends Panel

signal snare_changed(node_name: String)

# Design-space size the vent diagram (and its hotspots) were authored in.
const DESIGN_SIZE := Vector2(1152.0, 648.0)

var active_snare_button: Button = null

func _ready() -> void:
	visible = false
	get_viewport().size_changed.connect(_fit_to_viewport)
	_fit_to_viewport()
	for child in get_children():
		if child is Button:
			_set_button_snare_visible(child, false)
			child.pressed.connect(_on_vent_node_pressed.bind(child))

# The vent artwork is drawn stretched over the whole viewport, so the overlay
# (snare buttons, rat, roach) has to be stretched by the same factor or the
# buttons drift off the vents whenever the window shape changes.
func _fit_to_viewport() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	scale = viewport_size / DESIGN_SIZE

func _on_vent_node_pressed(button: Button) -> void:
	if active_snare_button != null:
		_set_button_snare_visible(active_snare_button, false)

	active_snare_button = button
	_set_button_snare_visible(active_snare_button, true)

	#print("Moved snare to: ", button.name)
	snare_changed.emit(button.name)

func remove_snare() -> void:
	if active_snare_button != null:
		_set_button_snare_visible(active_snare_button, false)
		active_snare_button = null

func _set_button_snare_visible(button: Button, is_visible: bool) -> void:
	var badge := button.get_node_or_null("Snarebadge") as CanvasItem
	if badge:
		badge.visible = is_visible
