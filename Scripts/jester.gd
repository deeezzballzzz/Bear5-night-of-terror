extends Node2D

var maxDistractionSpawnTime: float = 15.0
var minDistractionSpawnTime: float = 15.0
@onready var jester_spawn_effect: AudioStreamPlayer2D = $JesterSpawnEffect

var minHeatTime: float = 25.0
var maxHeatTime: float = 35.0


var attack_method = 1
var nextSpawn
func _ready():
	visible = false
	attack_method = randi_range(1, 1)
	if attack_method == 1:
		nextSpawn = randi_range(minDistractionSpawnTime, maxDistractionSpawnTime)
	#elif attack_method == 2:
		#nextSpawn = randi_range(minHeatTime, maxHeatTime)
	await get_tree().create_timer(nextSpawn).timeout
	if attack_method == 1:
		distract()
	elif attack_method == 2:
		attack()

func distract() -> void:
	modulate.a = 0.0
	visible = true
	jester_spawn_effect.play()
	for i in range(10):
		modulate.a += 0.10
		await get_tree().create_timer(0.05).timeout
	for i in range(50):
		modulate.a -= 0.02
		await get_tree().create_timer(0.05).timeout
	
	
	
	scheduleSpawn()

func attack() -> void:
	scheduleSpawn()

func scheduleSpawn() -> void:
	#attack_method = randi_range(1, 2)
	if attack_method == 1:
		nextSpawn = randi_range(minDistractionSpawnTime, maxDistractionSpawnTime)
	#elif attack_method == 2:
		#nextSpawn = randi_range(minHeatTime, maxHeatTime)
	if attack_method == 1:
		await get_tree().create_timer(nextSpawn).timeout
		distract()
	elif attack_method == 2:
		await get_tree().create_timer(nextSpawn).timeout
		attack()
