extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.BRIDGE

func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/Bridge.tscn")
