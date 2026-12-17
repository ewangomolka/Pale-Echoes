extends Node

signal changed(current: int, maximum: int)
signal died
@export_range(1, 10000) var maximum := 100
@onready var current := maximum

func damage(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	current = maxi(0, current - amount)
	changed.emit(current, maximum)
	if current == 0:
		died.emit()

func heal(amount: int) -> void:
	if current > 0 and amount > 0:
		current = mini(maximum, current + amount)
		changed.emit(current, maximum)
