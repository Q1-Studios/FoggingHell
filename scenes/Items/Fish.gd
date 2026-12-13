extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.FISH
	
func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/Plank.tscn")
