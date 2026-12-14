extends Control

signal spawn_note(active_password: String)

const password_length:= 5
const CHARSET := "0123456789"

@export var cams: CanvasLayer

@onready var password_input: LineEdit = $LineEdit
@onready var status_label: Label = $Label


@onready var maxSpawnTime = 33.0
@onready var minSpawnTime = 33.0

var active_pass: String = " "
var nextSpawn: float
var pass_locked: bool = false

func _ready() -> void:
	visible = false
	password_input.text_changed.connect(_on_password_text_changed)
	password_input.text_submitted.connect(on_password_submitted)
	active_pass = generate_password(password_length, CHARSET)
	nextSpawn = randi_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(nextSpawn).timeout
	await cams.monitor_down
	visible = true
	pass_locked = true
	spawn_note.emit(active_pass)


func generate_password(length: int, pool: String):
	var result := ""
	var max_idx := pool.length() -1
	for i in range(length):
		var idx := randi_range(0, max_idx)
		result += pool[idx]
	return result


func _on_password_text_changed(new_text: String) -> void:
	var digits_only := ""
	for i in range(new_text.length()):
		var ch := new_text[i]
		if ch >= "0" and ch <= "9":
			digits_only += ch
	if digits_only != new_text:
		var caret := password_input.caret_column
		password_input.text = digits_only
		password_input.caret_column = mini(caret, digits_only.length())


func on_password_submitted(entered_text: String) -> void:
	check_password(entered_text)

func check_password(raw_input: String) -> void:
	var cleaned := raw_input.strip_edges()
	if cleaned == active_pass:
		status_label.text = "Success!"
		pass_locked = false
		next_spawn()
	else:
		status_label.text = "..."

func next_spawn() -> void:
	nextSpawn = randi_range(minSpawnTime, maxSpawnTime)
	await get_tree().create_timer(2.5).timeout
	visible = false
	password_input.text = ""
	status_label.text = ""
	active_pass = generate_password(password_length, CHARSET)
	await get_tree().create_timer(nextSpawn).timeout
	await cams.monitor_down
	visible = true
	pass_locked = true
	spawn_note.emit(active_pass)
	password_input.grab_focus()
	
