extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.IRON
	
func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/Iron.tscn")
