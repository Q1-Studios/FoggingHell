class_name DestroyableItem
extends PickupItem

@export var health:float 
@export var tile:Node3D
@export var tileCollider:CollisionShape3D
@export var breakable:Array[ItemEnums.ITEMS]


func _ready() -> void:
	item.find_child("ItemCollider").disabled = false
	pickupable=false
	
	
func hit(dmg:float) -> void: 
	health -= dmg
	if health <= 0: 
		drop(position)
		destroyTile()
#Call when Item needs to be dropped either by the inventory or anything else
func drop(pos:Vector3) -> void: 
	item.visible=true
	item.find_child("ItemCollider").disabled = false
	position = pos
	
#Turns it of it is destroyed by an action Item. 
func destroyTile() -> void: 
	tile.visible=false
	tileCollider.disabled=true
	pickupable = true
