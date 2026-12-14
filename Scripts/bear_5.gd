extends Node2D

signal game_over(cause: String)
signal moved_to_camera(cam_index: int)

@export var cams: CanvasLayer

@onready var path: Array = [6, 5, 4, 3, 0]

var movement = 20.0
var currentMovement = 0

var killTimer = 5.0
var camStep = 0
var currentCam = 0


func _ready() -> void:
	visible = false
	currentCam = path[camStep]
	

func _process(delta: float) -> void:
	if currentCam == 0:
		visible = true
		await get_tree().create_timer(killTimer).timeout
		game_over.emit("Bear5")
	
	
	if is_stalled():
		return
	currentMovement += delta
	if currentMovement >= movement:
		camStep += 1
		currentCam = path[camStep]
		moved_to_camera.emit(currentCam)
		currentMovement = 0

func is_stalled() -> bool:
	var viewed_cam = cams.current_cam_index
	if currentCam == viewed_cam:
		return true
	else:
		return false
	
	
	
	
