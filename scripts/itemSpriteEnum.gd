extends Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


enum ITEMS {
	EMPTY = "res://assets/textures/CraftingUI/tile.png",
	WOOD, 
	STONE, 
	FISH, 
	BERRY, 
	COAL, 
	IRON, 
	WEED, 
	PICKAXE, 
	AXE, 
	HAMMER, 
	FISHING_POLE, 
	WEAPON_WOOD, 
	WEAPON_IRON, 
	TORCH, 
	BRIDGE, 
	POTION, 
	REVIVAL_ITEM,
	PLAYER_HEAD,
	PLAYER_TORSO,
	PLAYER_LEGS,
}
