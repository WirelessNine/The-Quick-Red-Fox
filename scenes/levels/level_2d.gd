class_name Level2D
extends Node2D

@export var camera: Camera2D
@export var player: Player2D


func _ready() -> void:
	Transition.fade_out()

	player.died.connect(_on_player_died)


func _on_player_died() -> void:
	await get_tree().create_timer(0.5).timeout

	Transition.fade_in()

	await Transition.transition_finished

	get_tree().reload_current_scene()

	Globals.reset_values()
