class_name PlayerHead extends Pickup

signal picked_up()

func pickup() -> void:
	picked_up.emit()
