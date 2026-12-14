extends Area2D

signal game_over()
signal dealtWith

@export var spawnTime: float = 20.0
@export var spawnVariation: float = 5.0
@export var health: float = 7.5

@export var min_move_speed: float = 20.0
@export var max_move_speed: float = 150.0
@export var curve_amplitude: float = 70.0
@export var curve_frequency: float = 3.2

@export var roam_area: Rect2 = Rect2(Vector2(-320, -140), Vector2(640, 280))
@export var retarget_interval: float = 1.6


var _is_active: bool = false
var _is_hovered: bool = false
var _hover_elapsed: float = 0.0
var _target_pos: Vector2 = Vector2.ZERO
var _retarget_timer: float = 0.0

var _current_speed: float = 110.0
var _curve_phase: float = 0.0
var _curve_sign: float = 1.0
var killtimer: float = 22.0

var dealtWithBool: bool = false

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_set_active(false)
	_schedule_next_spawn()
	
func _process(delta:float) -> void:
	if not _is_active or not _is_hovered:
		return
	
	_update_movement(delta)
	
	_hover_elapsed += delta
	var progress := clampf(_hover_elapsed / health, 0.0, 1.0)
	modulate.a = 1.0 - progress
	
	if _hover_elapsed >= health*0.9:
		dealt()

func _update_movement(delta: float) -> void:
	_retarget_timer -= delta
	if _retarget_timer <= 0.0 or position.distance_to(_target_pos) < 8.0:
		_pick_new_target()
	
	var to_target := _target_pos - position
	var dist := to_target.length()
	
	if dist < 0.001:
		return
		
	var dir := to_target / dist
	var perp := Vector2(-dir.y, dir.x)
	
	_curve_phase += delta * curve_frequency
	var wave_offset := perp * sin(_curve_phase) * curve_amplitude * _curve_sign * delta
	
	var forward_step := dir * minf(_current_speed * delta, dist)
	position += forward_step + wave_offset
	
	position.x = clampf(position.x, roam_area.position.x, roam_area.end.x)
	position.y = clampf(position.y, roam_area.position.y, roam_area.end.y)
	
	
func _pick_new_target():
	_target_pos = Vector2(
		randf_range(roam_area.position.x, roam_area.end.x),
		randf_range(roam_area.position.y, roam_area.end.y)
	)
	_current_speed = randf_range(min_move_speed, max_move_speed)
	_curve_sign = -1.0 if randf() < 0.5 else 1.0
	retarget_interval = randf_range(0.9, 2.2)
	_retarget_timer = retarget_interval

func spawn_enemy():
	modulate.a = 1.0
	_hover_elapsed = 0.0
	_is_hovered =  false
	position = Vector2(
		randf_range(roam_area.position.x, roam_area.end.x),
		randf_range(roam_area.position.y, roam_area.end.y)
	)
	_set_active(true)
	await get_tree().create_timer(killtimer).timeout
	if _is_active and not dealtWithBool:
		game_over.emit()
	elif dealtWithBool:
		dealtWithBool = false
	

func dealt() -> void:
	dealtWithBool = true
	killtimer = 22.0
	_set_active(false)
	dealtWith.emit()
	_schedule_next_spawn()

func _set_active(active: bool) -> void:
	_is_active = active
	visible = active
	monitoring = active
	monitorable = active
	input_pickable = active

func _schedule_next_spawn() -> void:
	var delay := randf_range(spawnTime - spawnVariation, spawnTime + spawnVariation)
	await get_tree().create_timer(delay).timeout
	if not _is_active:
		spawn_enemy()

func _on_mouse_entered() -> void:
	_is_hovered = true

func _on_mouse_exited() -> void:
	_is_hovered = false
	
