extends Node2D

signal game_over(cause: String)
signal end_attack



@export var right_door: Node2D
@export var left_door: Node2D
@onready var bonk: AudioStreamPlayer2D = $AudioStreamPlayer2D

@onready var maxSpawnTime: float = 15.0
@onready var minSpawnTime: float = 10.0
@onready var killTimer: float = 2.5

@onready var spawn_left: AudioStreamPlayer2D = $SpawnLeft
@onready var spawn_right: AudioStreamPlayer2D = $SpawnRight



var nextSpawn = 0.0



func _ready() -> void:
	visible = false
	nextSpawn = randf_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(nextSpawn).timeout
	visible = true
	start_attack()





func schedule_next_spawn() -> void:
	nextSpawn = randf_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(nextSpawn).timeout
	visible = true
	start_attack()


func start_attack() -> void:
	var doorNumber = randi_range(1, 2) 
	if doorNumber == 1:
		spawn_left.play()
		print("right door")
		global_position = Vector2(530,60)
	else:
		spawn_right.play()
		print("left door")
		global_position = Vector2(-530,60)
	await get_tree().create_timer(killTimer).timeout
	if doorNumber == 1:
		if right_door.isDoorClosed:
			bonk.play()
			visible = false
		elif not right_door.isDoorClosed:
			game_over.emit("Racoon")
	else:
		if left_door.isLeftDoorClosed:
			visible = false
			bonk.play()
		elif not left_door.isLeftDoorClosed:
			game_over.emit("Racoon")
	
	schedule_next_spawn()
		
	end_attack.emit()
	
