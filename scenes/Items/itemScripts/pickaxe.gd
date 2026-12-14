extends PickupItem


func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.PICKAXE
	
func get_item_scene() -> PackedScene:
	return GlobalPreloads.PICKAXE_ITEM
