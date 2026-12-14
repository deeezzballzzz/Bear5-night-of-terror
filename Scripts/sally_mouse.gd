extends Node2D

signal game_over(cause: String)
signal moved_to_camera(cam_index: int)

@export var door: Node2D
@onready var bonk: AudioStreamPlayer2D = $AudioStreamPlayer2D


@onready var killTimer: float = 1.0
@onready var startingRoom: int = 0
@onready var maxMovementTime: int = 20
@onready var minMovementTime: int = 10

@onready var set_path: Array = [5, 3, 0]



var nextMovement = 0.0
var currentRoom = 0

func _ready():
	currentRoom = startingRoom
	visible = false
	nextMovement = randi_range(minMovementTime, maxMovementTime)
	await get_tree().create_timer(nextMovement).timeout
	move_to_next_room(currentRoom)

func move_to_next_room(roomInPath: int) -> void:
	if currentRoom < 2:
		currentRoom += 1
		moved_to_camera.emit(set_path[currentRoom])
		await get_tree().create_timer(nextMovement).timeout
		move_to_next_room(currentRoom)
	else:
		visible = true
		start_attack()
	
	
	
func start_attack() -> void:
	await get_tree().create_timer(killTimer).timeout
	
	if door.isLeftDoorClosed:
		visible = false
		bonk.play()
	elif not door.isLeftDoorClosed:
		game_over.emit("Sally")
	currentRoom = startingRoom
	moved_to_camera.emit(set_path[currentRoom])
	await get_tree().create_timer(nextMovement).timeout
	move_to_next_room(currentRoom)
	
	
