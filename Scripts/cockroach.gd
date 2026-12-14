extends Control

signal check_vent(pathNumber: int)

@onready var cockroach: TextureRect = $"../Panel/Cockroach"

#@export var frontVent: Node2D
#@export var rightVent: Node2D



@onready var roachPath1: Array = [1, 2, 6, 7, 8, 9, 10]
@onready var roachPath2: Array = [1, 2, 3, 4, 5]
@onready var roachPos1: Array = [Vector2(410, 40), Vector2(410, 140), Vector2(540, 140), Vector2(660, 140), Vector2(660, 250), Vector2(660, 380), Vector2(660, 500)]
@onready var roachPos2: Array = [Vector2(410, 40), Vector2(410, 120), Vector2(410, 200), Vector2(410, 280), Vector2(410, 360)]

@onready var roachMaxMovementTimer = 10.0
@onready var roachMinMovementTimer = 7.0
@onready var roachKillTimer = 10.0

var roach_movement = 0

var roach_step = 0
var roach_pos = 1
var roachPath
var pathNum 
var roachPos

func _ready() -> void:
	pathNum = randi_range(1, 2)
	if pathNum == 1:
		roachPath = roachPath1
		roachPos = roachPos1
	elif pathNum == 2:
		roachPath = roachPath2
		roachPos = roachPos2
	cockroach.position = roachPos[0]
	roach_movement = randf_range(roachMinMovementTimer, roachMaxMovementTimer)
	await get_tree().create_timer(roach_movement).timeout
	roach_step += 1
	move_roach()

func move_roach() -> void:
	roach_pos = roachPath[roach_step]
	cockroach.position = roachPos[roach_step]
	
	if roach_pos == 10 and pathNum == 1 or roach_pos == 5 and pathNum == 2:
		start_attack()
	else:
		next_movement()

func start_attack() -> void:
	print("start attack ", roach_pos)
	await get_tree().create_timer(roachKillTimer).timeout
	check_vent.emit(pathNum)
	
	pathNum = randi_range(1, 2)
	if pathNum == 1:
		roachPath = roachPath1
	elif pathNum == 2:
		roachPath = roachPath2
	roach_step = 0
	roach_pos = roachPath[roach_step]
	cockroach.position = roachPos[roach_step]

func next_movement() -> void:
	roach_movement = randf_range(roachMinMovementTimer, roachMaxMovementTimer)
	await get_tree().create_timer(roach_movement).timeout
	roach_step += 1
	move_roach()
	
