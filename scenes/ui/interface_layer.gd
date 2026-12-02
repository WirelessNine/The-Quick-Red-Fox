extends CanvasLayer

@onready var cherries_amount: Label = %CherriesAmount
@onready var gems_amount: Label = %GemsAmount


func _ready() -> void:
	_on_items_collected_changed()

	Globals.items_collected_changed.connect(_on_items_collected_changed)


func _on_items_collected_changed() -> void:
	cherries_amount.text = str(Globals.cherries)
	gems_amount.text = str(Globals.gems)
