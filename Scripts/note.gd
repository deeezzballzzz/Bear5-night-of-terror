extends Sprite2D

@export var hacky: Control

@onready var passwordLabel: Label = $Code
func _ready() -> void:
	visible = false
	hacky.spawn_note.connect(password_display)
	
func password_display(password: String) -> void:
	visible = true
	print(password)
	passwordLabel.text = password
