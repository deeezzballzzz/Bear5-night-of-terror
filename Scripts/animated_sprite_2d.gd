extends AnimatedSprite2D


@export var bus_name: StringName = &"STFX"
@onready var flip_stfx: AudioStreamPlayer2D = $Flip
@export var pool_size = 6

var stfx_pool: Array[AudioStreamPlayer2D] = []
var pool_index = 0



func _ready() -> void:
	stop()
	visible = false
	for i in range(pool_size):
		var p := AudioStreamPlayer2D.new()
		p.stream = flip_stfx.stream
		p.bus = bus_name
		add_child(p)
		stfx_pool.append(p)

func set_open(open: bool) -> void:
	visible = true
	if open:
		play("Monitor")
		play_stfx()
		await animation_finished
	else:
		play_backwards("Monitor")
		play_stfx()
		await animation_finished
		if frame == 0:
			visible = false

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
