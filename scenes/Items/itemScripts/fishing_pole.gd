extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.FISHING_POLE

func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/FishingPole.tscn")
