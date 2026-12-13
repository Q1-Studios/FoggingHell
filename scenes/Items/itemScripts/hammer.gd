extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.HAMMER
	
func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/Hammer.tscn")
