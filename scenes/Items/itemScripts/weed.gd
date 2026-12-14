extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.WEED
	
func get_item_scene() -> PackedScene:
	return GlobalPreloads.WEED_ITEM
