extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


var recipe = {
	"TORCH" = [Vector2(InventoryEnums.ITEMS.WOOD, 1.0), Vector2(InventoryEnums.ITEMS.COAL, 1.0)],
	"BRIDGE" = [Vector2(InventoryEnums.ITEMS.WOOD, 2.0), Vector2(InventoryEnums.ITEMS.STONE, 1.0)],
	"REVIVE" = [Vector2(InventoryEnums.ITEMS.WEED, 1.0), Vector2(InventoryEnums.ITEMS.BERRY, 1.0), Vector2(InventoryEnums.ITEMS.IRON, 1.0)],
	"HEAL" = [Vector2(InventoryEnums.ITEMS.WEED, 1.0), Vector2(InventoryEnums.ITEMS.BERRY, 1.0)],
	"HASTE" = [Vector2(InventoryEnums.ITEMS.BERRY, 1.0), Vector2(InventoryEnums.ITEMS.COAL, 1.0)],
	"WEAPON_WOOD" = [Vector2(InventoryEnums.ITEMS.STONE, 2.0), Vector2(InventoryEnums.ITEMS.WOOD, 1.0)],
	"WEAPON_IRON" = [Vector2(InventoryEnums.ITEMS.IRON, 1.0), Vector2(InventoryEnums.ITEMS.WOOD, 2.0)],
	"FISHING_POLE" = [Vector2(InventoryEnums.ITEMS.WOOD, 1.0), Vector2(InventoryEnums.ITEMS.BERRY, 1.0)],
	"HAMMER" = [Vector2(InventoryEnums.ITEMS.STONE, 3.0), Vector2(InventoryEnums.ITEMS.WOOD, 1.0)]
}


#Torch: 1holz + 1kohle (stackable)
#Brücke: 2 holz + 1 stein (stackable)
#revive: 1 healing + 1 berry + 1 eisen 
#heal: 1 healing + 1berry (stackable)
#haste: 1 berry + 1 kohle (stackable)
#weapon: 2 stein + 1 holz; 
#weapon-op: 1 eisen + 2 holz
#fishing pole: 1 holz + 1 berry
#hammer: 3 stein + 1 holz
