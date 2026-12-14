extends Control

signal game_over()

@export var puppet_cam_index: int = 2
@export var max_charge: float = 100.0
@export var drain_rate: float = 3.0
@export var wind_rate: float = 30.0 

@onready var wind_up_button: Button =$Button 
@onready var music_box_bar: ProgressBar = $ProgressBar

var music_box_charge = 100.0
var is_winding = false
var keep_track = true

var monitor: bool = false
var current_cam: int = 0

func _ready() -> void:
	visible = false
	wind_up_button.visible = true
	music_box_bar.visible = true
	wind_up_button.button_down.connect(on_wind_button_down)
	wind_up_button.button_up.connect(on_wind_button_up)
	

func set_camera_context(monitor_open: bool, cam_index: int) -> void:
	monitor = monitor_open
	current_cam = cam_index
	
	if not monitor or current_cam != 2:
		is_winding = false
	
	refresh_visibility()
	
func refresh_visibility() -> void:
	visible = monitor and current_cam == 2

func _process(delta: float) -> void:
	if keep_track:
		if is_winding:
			music_box_charge = minf(max_charge, music_box_charge + wind_rate * delta)
		else:
			music_box_charge = maxf(0.0, music_box_charge - drain_rate * delta)

		if music_box_bar != null:
			music_box_bar.value = music_box_charge
			
		if music_box_charge <= 0.0:
			game_over.emit()
			keep_track = false
		#is_winding = false
		
func on_wind_button_down() -> void:
	is_winding = true

func on_wind_button_up() -> void:
	is_winding = false
