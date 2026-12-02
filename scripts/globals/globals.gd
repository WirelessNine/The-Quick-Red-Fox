extends Node

signal items_collected_changed

var cherries: int = 0
var gems: int = 0


func reset_values() -> void:
	cherries = 0
	gems = 0
