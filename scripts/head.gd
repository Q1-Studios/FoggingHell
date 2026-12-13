class_name PlayerHead extends PickupItem

signal picked_up()

func pickup() -> void:
	picked_up.emit()
	
func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.PLAYER_HEAD

func get_item_scene() -> PackedScene:
	return preload("res://scenes/head.tscn")
