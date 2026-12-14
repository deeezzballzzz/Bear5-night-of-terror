extends Node2D

signal game_over(cause: String)

@export var start_x = -500
@export var end_x = 500
@export var bottom_y = 0

var maxSpawnTime: float = 20.0
var minSpawnTime: float = 15.0
var nextSpawn: float

var camSpeed: float = 1.0
var normalSpeed: float = 4.0
var awaySpeed: float = -8.0
var active = false

var speed: float

@export var cams: CanvasLayer
@export var mask: Node2D

func _ready() -> void:
	global_position = Vector2(start_x, -100.0)
	visible = false
	nextSpawn = randf_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(nextSpawn).timeout
	
	spawn_crab()

func spawn_crab():
	global_position.x = start_x
	visible = true
	active = true
	
func _process(delta: float) -> void:
	if not active:
		return
	else:
		if mask.mask_active == true:
			speed = awaySpeed
		elif cams.are_cams_up == true:
			speed = camSpeed
		elif cams.are_cams_up == false:
			speed = camSpeed
		
		if global_position.x < end_x-10.0:
			position.x += speed
		else:
			game_over.emit("Crab")
			global_position.x = start_x
		
		if global_position.x <= start_x:
			active = false
			visible = false
			nextSpawn = randf_range(minSpawnTime, maxSpawnTime)
			await get_tree().create_timer(nextSpawn).timeout
			spawn_crab()
	

	
