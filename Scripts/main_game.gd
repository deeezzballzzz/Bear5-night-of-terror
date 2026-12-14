extends Node2D

signal turn_around(scene: int)
var _current_scene: int = 1

@onready var maingame = $"."
@onready var front_scene = $FrontOffice
@onready var back_scene = $BackOffice
@onready var turn_wipe: ColorRect = $HUD/TurnWipe
@onready var camera = $Camera2D
@onready var mask_rect: ColorRect = $HUD/Mask
@onready var mask_active: bool = false
@onready var camera_system = $CamSystem




var mask_mat: ShaderMaterial

@export var turn_duration: float = 0.4
@export var swing_distance: float = 260.0
@export var game_over_scene: String = ""

@export var hacky: Control
@export var racoon: Node
@export var sally: Node
@export var crab: Node
@export var mime: Node
@export var cams: Node
@export var phantomb: Node
@export var bear5: Node

var is_game_over = false

var can_turn_around: bool = true
var turn_tween: Tween

const CAST = {
	"Bear 5": ["FrontOffice/Bear5", "CamSystem/CameraMain/Bear5"],
	"Phantom Bear": ["FrontOffice/PhantomBear5"],
	"Racoon": ["FrontOffice/Racoon"],
	"Sally": ["FrontOffice/SallyMouse", "CamSystem/CameraMain/Sally"],
	"Puppet": ["CamSystem/CameraMain/Control"],
	"Crab": ["FrontOffice/Crab"],
	"Mime": ["Mime"],
	"Rat": ["CamSystem/Rat", "CamSystem/Panel/Rat"],
	"Cockroach": ["CamSystem/Cockroach", "CamSystem/Panel/Cockroach"],
	"Jester": ["CamSystem/Jester"],
	"Hacky": ["Hacky", "BackOffice/Sprite2D"],
}

func _enter_tree() -> void:
	# Children have not entered the tree yet, so excluded AI never starts.
	if SceneLoader.lineup.is_empty():
		return
	for id in CAST:
		if id not in SceneLoader.lineup:
			for path in CAST[id]:
				get_node(path).free()

func _ready() -> void:
	$FrontOffice/DeskClock.six_am.connect(_on_six_am)
	camera_system.monitor_sprite = $FrontOffice/Monitor
	camera_system.monitor_toggled.connect(func(open: bool):
		camera.monitor_open = open
		$FrontOffice/ClosedMonitor.visible = not open
	)
	for character in [racoon, sally, crab, mime, phantomb, bear5]:
		if is_instance_valid(character):
			character.game_over.connect(on_character_game_over)
	cams.game_over.connect(on_character_game_over)
	
	turn_around.connect(front_scene.load_back_scene)
	turn_around.connect(back_scene.load_back_scene)
	mask_mat = mask_rect.material as ShaderMaterial
	if mask_mat != null:
		mask_mat.set_shader_parameter("eye_radius", Vector2(0.12, 0.30))
		mask_mat.set_shader_parameter('progress', 0.0)
		mask_mat.set_shader_parameter("mask_color", Color(0.01, 0.01, 0.015, 0.98))
	mask_rect.visible = false

func _on_six_am() -> void:
	if is_game_over:
		return
	is_game_over = true
	SceneLoader.load_scene("res://Scenes/WinScreen.tscn")

func on_character_game_over(cause: String) -> void:
	if is_game_over or game_over_scene.is_empty():
		return
	is_game_over = true
	
	print("Game over triggered by: ", cause)
	await $Jumpscares.play_jumpscare(cause)
	Cause.record_death(cause)
	SceneLoader.load_scene(game_over_scene)



func set_mask_active(active: bool) -> void:
	if mask_mat == null:
		return
	mask_rect.visible = true
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(
		mask_mat,
		"shader_parameter/progress",
		1.0 if active else 0.0,
		0.18
	)
	if not active:
		tween.tween_callback(func() -> void:
			mask_rect.visible = false
		)



func _input(event: InputEvent) -> void:
	if camera_system.transitioning or camera_system.are_cams_up:
		return
	if event.is_action_pressed("Turn around") and can_turn_around:
		#_start_cooldown()
		_play_180_turn(_current_scene)
		can_turn_around = false
	elif event.is_action_pressed("mask") and not camera_system.are_cams_up:
		mask_active = not mask_active
		set_mask_active(mask_active)
#func _start_cooldown() -> void:
	#can_turn_around = false
	#await get_tree().create_timer(cooldown_time).timeout
	#can_turn_around = true



func _play_180_turn(target_scene: int) -> void:
	if turn_tween and turn_tween.is_valid():
		turn_tween.kill()
	
	var half_time := turn_duration * 0.5 
	var dir:= 1.0 if target_scene == 2 else -1.0
	
	# lock camera
	if camera.has_method('set_turning'):
		camera.set_turning(true)
	
	turn_tween = create_tween().set_parallel(true)
	turn_tween.tween_property(camera, "offset:x", camera.offset.x + (swing_distance * dir), half_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	turn_tween.tween_property(turn_wipe, "color:a", 0.25, half_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	await turn_tween.finished
	
	# midpoint
	if _current_scene == 1:
			_current_scene = 2
			turn_around.emit(_current_scene)
	else:
		_current_scene = 1
		turn_around.emit(_current_scene)
	
	if camera.has_method("reset_pan"):
		camera.reset_pan()
	camera.offset.x = -swing_distance * dir
	
	turn_tween = create_tween().set_parallel(true)
	turn_tween.tween_property(camera, "offset:x", 0.0, half_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	turn_tween.tween_property(turn_wipe, "color:a", 0.0, half_time)\
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	await turn_tween.finished
	
	if camera.has_method("set_turning"):
		camera.set_turning(false)
	
	can_turn_around = true
	
	
		
