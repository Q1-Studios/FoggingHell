extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.WEAPON_WOOD

func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/WeaponWood.tscn")
