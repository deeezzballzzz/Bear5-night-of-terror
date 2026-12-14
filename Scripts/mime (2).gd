extends Node2D

signal game_over(cause: String)


@onready var area = $Area2D

func _ready() -> void:
	area.game_over.connect(game_over_boardcast)

func game_over_boardcast() -> void:
	game_over.emit("Mime")
