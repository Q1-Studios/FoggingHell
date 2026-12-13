@abstract 
class_name PickupItem 
extends Node3D
	
@abstract func get_item_enum() -> InventoryEnums.ITEMS
@abstract func get_item_scene() -> PackedScene

	
func _ready() -> void:
	var body: Object = self
	if not body is PhysicsBody3D:
		return
	for player in get_tree().get_nodes_in_group("Players"):
		if player is PhysicsBody3D:
			body.add_collision_exception_with(player)
