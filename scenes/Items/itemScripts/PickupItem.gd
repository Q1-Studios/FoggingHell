@abstract 
class_name PickupItem 
extends Node3D
	
@export var item:Node3D
@export var texture:Texture2D
@export var type:ItemEnums.ITEMS
@export var stackable:bool = true
@export var pickupable:bool = true

func pickUpItem() -> Node3D:
	if pickupable:
		get_parent().remove_child(self)
		var mesh =  item.find_child("MeshInstance3D")
		var mat =mesh.get_surface_override_material(0)
		if mat != null:
			var newMat = mat.duplicate()
			newMat.no_depth_test = true
			mesh.material_override = newMat
		return self
	return null

func dropItem(newParent:Node3D) -> Node3D: 
	reparent(newParent)
	position=newParent.position
	var mesh = item.find_child("MeshInstance3D")
	var mat = mesh.get_surface_override_material(0)
	if mat != null:
		var newMat = mat.duplicate()
		newMat.no_depth_test = false
		mesh.material_override = newMat
	return self

func _ready() -> void:
	var body: Object = self
	if not body is PhysicsBody3D:
		return
	for player in get_tree().get_nodes_in_group("Players"):
		if player is PhysicsBody3D:
			body.add_collision_exception_with(player)
