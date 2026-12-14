extends Node2D

@export var initial_scene: StringName = &""
@export var play_button: TextureButton
@onready var controls_button: TextureButton = $CanvasLayer/ControlsButton
@onready var dropdown: Control = $CanvasLayer/Dropdown
var dropdown_tween: Tween

@onready var music = $Music
@export var track: AudioStream

func play_track() -> void:
	if track == null or music == null:
		return
	music.stream = track
	music.play()


func _ready() -> void:
	for button: TextureButton in [play_button, controls_button]:
		button.material = button.material.duplicate()
		for event in [button.mouse_entered, button.mouse_exited, button.focus_entered, button.focus_exited]:
			event.connect(_highlight.bind(button))
		button.button_down.connect(func(): button.material.set_shader_parameter("pressed", true))
		button.button_up.connect(func(): _refresh_color(button))
	play_button.pressed.connect(_on_button_pressed)
	controls_button.toggled.connect(_toggle_controls)

func _highlight(button: TextureButton) -> void:
	button.material.set_shader_parameter("highlighted", button.is_hovered() or button.has_focus())

func _refresh_color(button: TextureButton) -> void:
	button.material.set_shader_parameter("pressed", button.toggle_mode and button.button_pressed)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			controls_button.button_pressed = not controls_button.button_pressed
		elif event.keycode == KEY_ESCAPE and controls_button.button_pressed:
			controls_button.button_pressed = false
		else:
			return
		get_viewport().set_input_as_handled()

func _toggle_controls(open: bool) -> void:
	controls_button.material.set_shader_parameter("expanded", open)
	_refresh_color(controls_button)
	if dropdown_tween:
		dropdown_tween.kill()
	dropdown.show()
	dropdown_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var height: float = $CanvasLayer/Dropdown/Controls.size.y if open else 0.0
	dropdown_tween.tween_property(dropdown, "size:y", height, 0.18)
	if not open:
		dropdown_tween.tween_callback(dropdown.hide)

func _on_button_pressed() -> void:
	if play_button.disabled:
		return
	play_button.disabled = true
	SceneLoader.load_scene(initial_scene)
