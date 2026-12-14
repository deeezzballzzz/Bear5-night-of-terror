extends Node

var cause_death: String = ""

func record_death(cause: String) -> void:
	cause_death = cause
	
func reset_death_info() -> void:
	cause_death = ""
