extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.FISH
	
func get_item_scene() -> PackedScene:
	return GlobalPreloads.FISH_ITEM
