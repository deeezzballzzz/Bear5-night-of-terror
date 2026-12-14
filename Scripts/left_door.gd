extends Node2D

var isLeftDoorClosed := false
@export var power: Node2D
@export var bus_name: StringName = &"STFX"

@onready var sprite: AnimatedSprite2D = $LeftDoorSprite
@onready var door_sound: AudioStreamPlayer2D = $DoorSound
@export var pool_size = 6

var stfx_pool: Array[AudioStreamPlayer2D] = []
var pool_index = 0
#var fallback: AudioStreamPlayer


func _ready() -> void:
	power.power_out.connect(door_fail)
	for i in range(pool_size):
		var p := AudioStreamPlayer2D.new()
		p.stream = door_sound.stream
		p.bus = bus_name
		add_child(p)
		stfx_pool.append(p)
	
func door_fail() -> void:
	if isLeftDoorClosed:
		sprite.play_backwards("LeftDoorClose")
		isLeftDoorClosed = false


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("toggleLeftDoor") or sprite.is_playing() or power.is_out_of_power:
		return
	if isLeftDoorClosed:
		sprite.play_backwards("LeftDoorClose")
		play_stfx()
	else:
		sprite.play("LeftDoorClose")
		play_stfx()
	isLeftDoorClosed = not isLeftDoorClosed
	power.set_active_consumer("left door", isLeftDoorClosed, 1)

func play_stfx() -> void:
	if stfx_pool.is_empty():
		return
	var player :=find_available_player()
	player.play()

func find_available_player() -> AudioStreamPlayer2D:
	for p in stfx_pool:
		if not p.playing:
			return p
	var fallback := stfx_pool[pool_index]
	pool_index = (pool_index + 1) % stfx_pool.size()
	return fallback
