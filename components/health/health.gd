extends Node
# Reusable health. Any entity can have it.

signal changed(current: int)
signal died

@export var max_health := 30
var current := 0

func _ready() -> void:
	current = max_health

func take_damage(amount: int) -> void:
	if current <= 0:
		return
	current = max(current - amount, 0)
	changed.emit(current)
	if current == 0:
		died.emit()
