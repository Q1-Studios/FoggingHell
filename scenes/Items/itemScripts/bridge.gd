extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.BRIDGE

func get_item_scene() -> PackedScene:
	return GlobalPreloads.BRIDGE_ITEM
