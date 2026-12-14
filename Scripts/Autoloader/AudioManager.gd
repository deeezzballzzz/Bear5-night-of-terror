extends Node

@export var music: AudioStream
@export var active_scene_paths: Array[String] = [
	"res://Scenes/main_menu.tscn",
	"res://Scenes/selection_scene.tscn"
	
]

var player: AudioStreamPlayer2D = AudioStreamPlayer2D.new()

func _ready() -> void:
	music = preload("res://Assets/eisoptrophobia-character-select-128-ytshorts.savetube.me.mp3")
	player.stream = music
	player.bus = &"Master"
	add_child(player)
	evaluate_current_scene()
	
func _process(delta: float) -> void:
	evaluate_current_scene()

func evaluate_current_scene() -> void:
	var current = get_tree().current_scene
	if current == null:
		return
	var should_play: bool = current.scene_file_path in active_scene_paths
	
	if should_play:
		if not player.playing:
			player.play()
	else:
		if player.playing:
			player.stop()
		
	
	
