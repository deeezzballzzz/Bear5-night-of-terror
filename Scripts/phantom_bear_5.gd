extends Node2D

signal game_over(cause: String)


@export var cams: CanvasLayer
@export var flash_light: Node2D

var minSpawnTime = 25.0
var maxSpawnTime = 50.0

var killTimer = 2.5

var nextSpawn
var flashed = false

func _ready() -> void:
	visible = false
	flash_light.flash.connect(despawn)
	nextSpawn = randi_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(nextSpawn).timeout
	await cams.monitor_down
	spawn()

func spawn() -> void:
	visible = true
	await get_tree().create_timer(nextSpawn).timeout
	if flashed == true:
		flashed = false
		schedule_spawn()
	else:
		game_over.emit("Phantom Bear5")

func despawn() -> void:
	visible = false
	flashed = true

func schedule_spawn() -> void: 
	nextSpawn = randi_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(nextSpawn).timeout
	await cams.monitor_down
	spawn()
	
