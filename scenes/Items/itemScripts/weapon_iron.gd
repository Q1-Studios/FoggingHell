extends PickupItem

func get_item_enum() -> InventoryEnums.ITEMS:
	return InventoryEnums.ITEMS.WEAPON_IRON

func get_item_scene() -> PackedScene:
	return preload("res://scenes/Items/WeaponIron.tscn")
