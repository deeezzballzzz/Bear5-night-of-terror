extends Control

signal game_over()

@onready var rat: TextureRect = $"../Panel/Rat"

@onready var ratPath: Array = [1, 2, 3, 4, 5]
@onready var ratPos: Array = [Vector2(410, 40), Vector2(410, 120), Vector2(410, 200), Vector2(410, 280), Vector2(410, 360)]

@onready var vent_panel: Control = $"../Panel"
@export var vent_buttons: Array[Button] = []

@onready var ratStart = Vector2(410, 40)
@onready var RatmaxMovementTimer = 20.0
@onready var RatminMovementTimer = 15.0
@onready var ratKillTimer = 5.0

var rat_movement = 0

var rat_step = 0
var rat_pos = 0


func _ready() -> void:
	rat.position = ratStart
	rat_movement = randf_range(RatminMovementTimer, RatmaxMovementTimer)
	await get_tree().create_timer(rat_movement).timeout
	rat_step += 1
	move_rat()

func move_rat() -> void:
	rat_pos = ratPath[rat_step]
	rat.position = ratPos[rat_step]
	
	if is_current_area_trapped():
		vent_panel.remove_snare()
		rat_step = 0
		rat_pos = ratPath[rat_step]
		rat.position = ratPos[rat_step]
	
	
	if rat_pos == 5:
		await get_tree().create_timer(ratKillTimer).timeout
		game_over.emit()
		
	next_movement()

func is_current_area_trapped() -> bool:
	if vent_panel == null or vent_panel.active_snare_button == null:
		return false
	if rat_pos < 2 or rat_pos > 4:
		return false
	return vent_panel.active_snare_button == vent_buttons[rat_pos - 2]


func next_movement() -> void:
	rat_movement = randf_range(RatminMovementTimer, RatmaxMovementTimer)
	await get_tree().create_timer(rat_movement).timeout
	rat_step += 1
	move_rat()
	
