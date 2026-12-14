extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.STONE

func get_item_scene() -> PackedScene:
	return GlobalPreloads.COBBLE_ITEM
