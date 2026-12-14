extends Node2D

signal power_changed(new_percent: float, usage_level: int)
signal power_out

@export var power_label: Label
@export var usage1: TextureRect
@export var usage2: TextureRect
@export var usage3: TextureRect
@export var usage4: TextureRect

@export var starting: float = 100.0
@export var base_drain_per_sec: float = 0.05
@export var extra_drain: float = 0.12
@export var min_usage_level: int = 0
@export var max_usage_level: int = 4

var power_percent: float = 100.0
var usage_level: int = 1
var is_out_of_power: bool = false

var users: Dictionary = {}

func _ready() -> void:
	power_percent = clampf(starting, 0.0, 100.0)
	recalculate_usage()
	power_changed.emit(power_percent, usage_level)
	
func _process(delta:float) -> void:
	if is_out_of_power:
		return
	var drain_rate := get_drain_rate(usage_level)
	if drain_rate > 0.0:
		var previous_int := ceili(power_percent)
		power_percent = maxf(power_percent - drain_rate*delta, 0.0)
		power_label.text = "Power: %d%%" % ceili(power_percent)
		
		if ceili(power_percent) != previous_int or power_percent <= 0.0:
			power_changed.emit(power_percent, usage_level)
		
		if power_percent <= 0.0:
			is_out_of_power = true
			power_out.emit()
		
func set_active_consumer(source_name: String, active: bool, usage_cost: int = 1) -> void:
	if active:
		users[source_name] = 1
	else:
		users.erase(source_name)
	recalculate_usage()
	
func recalculate_usage() -> void:
	var total := min_usage_level
	for cost in users.values():
		total += int(cost)
	var clamped_usage := clampi(total, min_usage_level, max_usage_level)
	if clamped_usage != usage_level:
		usage_level = clamped_usage
		power_changed.emit(power_percent, usage_level)
	
	if usage_level == 0:
		usage1.visible = false
		usage2.visible = false
		usage3.visible = false
		usage4.visible = false
	
	elif usage_level == 1:
		usage1.visible = true
		usage2.visible = false
		usage3.visible = false
		usage4.visible = false
	
	elif usage_level == 2:
		usage1.visible = true
		usage2.visible = true
		usage3.visible = false
		usage4.visible = false
	
	elif usage_level == 3:
		usage1.visible = true
		usage2.visible = true
		usage3.visible = true
		usage4.visible = false
	
	elif usage_level == 4:
		usage1.visible = true
		usage2.visible = true
		usage3.visible = true
		usage4.visible = true
	
	if usage_level == 0:
		usage1.visible = false
		usage2.visible = false
		usage3.visible = false
		usage4.visible = false
		

func get_drain_rate(level: int) -> float:
	var extra_steps := level
	return base_drain_per_sec + (extra_drain * float(extra_steps))

func get_display_percent() -> int:
	return ceili(power_percent)
		
