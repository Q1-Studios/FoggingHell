extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.TORCH

func get_item_scene() -> PackedScene:
	return GlobalPreloads.TORCH_ITEM
