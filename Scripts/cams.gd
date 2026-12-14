extends CanvasLayer

signal monitor_toggled(is_open: bool)
signal monitor_down

signal game_over(cause: String)

signal camera_changed(cam_id: String, cam_index: int)

@export var toggle_action: String = "toggle_monitor"
@export var camera_names: PackedStringArray = [ 
	"CAM 1 - WEST HALL",
	"CAM 2 - EAST HALL",
	"CAM 3 - STORAGE",
	"CAM 4 - LEFT DINING HALL",
	"CAM 5 - RIGHT DINING HALL",
	"CAM 6 - STAGE",
	"CAM 7 - PARTS AND SERVICE"
	]

@export var camera_backgrounds: Array[Texture2D] = []
@export var vent_material: ShaderMaterial
@export var sally: Node2D
@export var hacky: Control
@export var bear5: Node2D


@export var frontVent: Node2D
@export var rightVent: Node2D
@export var power: Node2D

@onready var cam_display: TextureRect = $CameraMain/CamDisplay
@onready var music_box_ui: Control = get_node_or_null("CameraMain/Control")
@onready var SallyCams: TextureRect = get_node_or_null("CameraMain/Sally")
@onready var bear5Cams: TextureRect = get_node_or_null("CameraMain/Bear5")
@onready var bonk: AudioStreamPlayer2D = $AudioStreamPlayer2D


@onready var monitor_panel = $CameraMain
@onready var camera_label = $CameraMain/CamLabel
@onready var cam_menu = $CameraMain/camsPanel
@onready var toggle_cam_button = $PullUpCams
@onready var cams_button = $CameraMain/GridContainer/Cams
@onready var cam_layout = $CameraMain/CamLayoutFrame
@onready var vents_button = $CameraMain/GridContainer/Vents
@onready var vent_panel = $Panel

@onready var Rat = get_node_or_null("Rat")
@onready var Roach = get_node_or_null("Cockroach")


var monitor_sprite: AnimatedSprite2D
var transitioning := false

var are_cams_up: bool = false
var current_cam_index: int = 0

var cams = true

var sally_pos = 5
var bear5_pos = 6

var power_out = false

# sound effects
@export var bus_name: StringName = &"STFX"
@onready var change: AudioStreamPlayer2D = $SwitchCams
@export var pool_size = 6

var stfx_pool: Array[AudioStreamPlayer2D] = []
var pool_index = 0



func _ready() -> void:
	if is_instance_valid(Rat):
		Rat.game_over.connect(rat_game_over)
	if is_instance_valid(music_box_ui):
		music_box_ui.game_over.connect(puppet_game_over)
	if is_instance_valid(Roach):
		Roach.check_vent.connect(check_vent)
	power.power_out.connect(cam_fail)
	
	monitor_panel.visible = false
	_update_monitor_prompt(false)
	toggle_cam_button.pressed.connect(toggle_monitor)
	cams_button.pressed.connect(toggle_cams)
	vents_button.pressed.connect(toggle_cams)

	if is_instance_valid(sally):
		sally.moved_to_camera.connect(sally_moved)
	if is_instance_valid(bear5):
		bear5.moved_to_camera.connect(bear5_moved)
	_connect_camera_buttons()
	select_camera(0)
	update_sally_sprite()
	update_bear5_sprite()
	for i in range(pool_size):
		var p := AudioStreamPlayer2D.new()
		p.stream = change.stream
		p.bus = bus_name
		add_child(p)
		stfx_pool.append(p)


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


func cam_fail() -> void:
	current_cam_index = 10
	if are_cams_up:
		are_cams_up = false
		toggle_monitor()
		power_out = true


func check_vent(vent: int) -> void:
	if (vent == 2 and not frontVent.isVentClosed) or (vent == 1 and not rightVent.isRightVentClosed):
		game_over.emit("Roach")
	else:
		bonk.play()

func rat_game_over() -> void:
	game_over.emit("Rat")


func puppet_game_over() -> void:
	game_over.emit("Puppet")


func _input(event: InputEvent) -> void:
	if toggle_action != "" and InputMap.has_action(toggle_action) and not power_out:
		if event.is_action_pressed(toggle_action):
			toggle_monitor()
			get_viewport().set_input_as_handled()
			
func toggle_monitor() -> void:
	if transitioning or toggle_cam_button.disabled or (is_instance_valid(hacky) and hacky.pass_locked):
		return
	var game = get_parent()
	if game.mask_active or game.camera.is_turning or not game.front_scene.visible:
		return
	set_monitor_open(not are_cams_up)

func toggle_cams() -> void:
	if not cams:
		cams = true
		select_camera(current_cam_index)
	elif cams:
		cams = false
		select_vents()
	play_stfx()


func _update_monitor_prompt(open: bool) -> void:
	toggle_cam_button.text = "Close monitor" if open else "Open monitor"
	if InputMap.has_action(toggle_action):
		var events := InputMap.action_get_events(toggle_action)
		if not events.is_empty():
			toggle_cam_button.text += "  [%s]" % events[0].as_text().trim_suffix(" (Physical)")

func set_monitor_open(open: bool) -> void:
	if transitioning or are_cams_up == open:
		return
	transitioning = true
	toggle_cam_button.hide()
	if open:
		monitor_toggled.emit(true)
		if monitor_sprite:
			await monitor_sprite.set_open(true)
	are_cams_up = open
	power.set_active_consumer("cams", are_cams_up, 1)
	monitor_panel.visible = open
	_update_monitor_prompt(open)
	if open:
		cams = true
		select_camera(current_cam_index)
	else:
		vent_panel.hide()
		if is_instance_valid(music_box_ui):
			music_box_ui.set_camera_context(false, current_cam_index)
		update_sally_sprite()
		update_bear5_sprite()
		if monitor_sprite:
			await monitor_sprite.set_open(false)
		monitor_down.emit()
		monitor_toggled.emit(false)
	transitioning = false
	toggle_cam_button.show()
	
func select_vents() -> void:
	camera_label.visible = false
	cam_menu.visible = false
	cam_layout.visible = false
	vent_panel.visible = true
	if is_instance_valid(music_box_ui):
		music_box_ui.set_camera_context(false, current_cam_index)
	
	
	update_sally_sprite()
	update_bear5_sprite()
	cam_display.texture = camera_backgrounds[7]
	cam_display.material = vent_material
	print(current_cam_index)



func select_camera(index: int) -> void:
	cam_display.material = null
	camera_label.visible = true
	cam_menu.visible = true
	cam_layout.visible = true
	vent_panel.visible = false
	play_stfx()
	if camera_names.is_empty():
		return
	
	current_cam_index = clampi(index, 0, camera_names.size()-1)
	camera_label.text = camera_names[current_cam_index]
	
	
	
	if current_cam_index < camera_backgrounds.size():
		cam_display.texture = camera_backgrounds[current_cam_index]
	else:
		cam_display.texture = null
	update_sally_sprite()
	update_bear5_sprite()
	if is_instance_valid(music_box_ui):
		music_box_ui.set_camera_context(are_cams_up, current_cam_index)
	camera_changed.emit(camera_names[current_cam_index], current_cam_index)
	
	
	
func _connect_camera_buttons() -> void:
	for i in range(cam_menu.get_child_count()):
		var btn := cam_menu.get_child(i)
		if btn is BaseButton:
			btn.pressed.connect(select_camera.bind(i))

func sally_moved(cam: int) -> void:
	sally_pos = cam
	update_sally_sprite()

func update_sally_sprite() -> void:
	
	if is_instance_valid(SallyCams):
		SallyCams.visible = are_cams_up and (current_cam_index == sally_pos) and cams

func bear5_moved(cam: int) -> void:
	bear5_pos = cam
	update_bear5_sprite()

func update_bear5_sprite() -> void:
	if is_instance_valid(bear5Cams):
		bear5Cams.visible = are_cams_up and (current_cam_index == bear5_pos) and cams
