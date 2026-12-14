extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.HASTE

func get_item_scene() -> PackedScene:
	return GlobalPreloads.HASTE_ITEM
