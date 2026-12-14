extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.BERRY
	
func get_item_scene() -> PackedScene:
	return GlobalPreloads.BERRY_ITEM
