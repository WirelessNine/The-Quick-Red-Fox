extends Area2D

@onready var sprite: AnimatedSprite2D = %Sprite

var collected: bool = false


func _on_body_entered(_body: Node2D) -> void:
	if collected:
		return

	collected = true

	sprite.play(&"collect")

	Globals.cherries += 1
	Globals.items_collected_changed.emit()
