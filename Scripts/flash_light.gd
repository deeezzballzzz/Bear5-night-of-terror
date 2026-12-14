extends PointLight2D

signal flash

var is_flash_on = false
@export var backOffice: Node2D
@export var power: Node2D


func _ready() -> void:
	visible = is_flash_on
	power.power_out.connect(light_fail)
	
func light_fail() -> void:
	if is_flash_on:
		is_flash_on = false
		visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("flash") and not backOffice.visible and not power.is_out_of_power:
		is_flash_on = not is_flash_on
		power.set_active_consumer("flashlight", is_flash_on, 1)
		visible = is_flash_on
		flash.emit()
