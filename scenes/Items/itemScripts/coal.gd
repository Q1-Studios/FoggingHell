extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.COAL
	
func get_item_scene() -> PackedScene:
	return GlobalPreloads.COAL_ITEM
