extends Sprite2D


@export var hacky: Control
@onready var label: Label = $Label

func _ready() -> void:
	visible = false
	hacky.spawn_note.connect(show_pass)

func show_pass(Pass: String) -> void:
	print("show")
	label.text = Pass
	visible = true
	
