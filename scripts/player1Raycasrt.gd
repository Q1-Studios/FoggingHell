extends RayCast3D

var heldItem

var INVENTORY_MAX_SIZE: int = 3
var INVENTORY_MAX_STACK_SIZE: int = 3
var currentInvSize: int
var playerInv: Array

var DAMAGE_AMOUNT: int = 10

@onready var parentPlayer = $"../.."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:

	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if is_colliding():
		collision_logic()

func collision_logic() -> void:
	# print(get_collider(), get_collision_point())
	var collider = get_collider()
	
	#print(collider)
	
	var hut := _find_goal_hut(collider)
	if hut:
		hut.repair(parentPlayer)
		return
	
	if parentPlayer.active_hand == null:
		print("active hand was null (This print is in raycast)")
		return
	
	# TEMP
	if( is_instance_of(collider, Interactible)):
		collider = collider as Interactible
		collider.damage_self(DAMAGE_AMOUNT)
	
	#match parentPlayer.active_hand:
	#	InventoryEnums.ITEMS.PICKAXE:
	#		if collider is Rock:
	#			(collider as Rock).damage_self(DAMAGE_AMOUNT)
	#			#emit_signal("damageResource", DAMAGE_AMOUNT, InventoryEnums.ITEMS.STONE)
	#			
	#	InventoryEnums.ITEMS.AXE:
	#		if collider is OurTree:
	#			(collider as OurTree).damage_self(DAMAGE_AMOUNT)
	#			#emit_signal("damageResource", DAMAGE_AMOUNT, InventoryEnums.ITEMS.WOOD)
	#	InventoryEnums.ITEMS.FISHING_POLE:
	#				if collider is Water:
	#					(collider as Water).fish_4_fish()
	#					collider.queue_free()
	#			
	#	_:
	#		if collider is BerryBush:
	#			#emit_signal("damageResource", DAMAGE_AMOUNT, InventoryEnums.ITEMS.BERRY)
	#			(collider as BerryBush).damage_self(DAMAGE_AMOUNT)

	if collider is PlayerHead:
		# pick up player head
		print("Collected a crumbled friend")
		var success: bool = pickupMultipleItems([
			InventoryEnums.ITEMS.PLAYER_HEAD,
			InventoryEnums.ITEMS.PLAYER_TORSO,
			InventoryEnums.ITEMS.PLAYER_LEGS
		])
		if success: 
			(collider as PlayerHead).pickup()
	elif is_instance_of(collider, PickupItem):
		var item = collider as PickupItem
		
		if pickupItem(item.get_item_enum()):
			item.queue_free()
					

func _find_goal_hut(node: Node) -> GoalHut:
	for i in 5:
		if node == null:
			break
		if node is GoalHut:
			return node
		node = node.get_parent()
	return null

func pickupMultipleItems(pickupEnums: Array[InventoryEnums.ITEMS]) -> bool:
	if (playerInv.size() + pickupEnums.size()) > INVENTORY_MAX_SIZE:
		print("Could not pickup %s items, since inventory is already too full" % str(playerInv.size()))
		return false
		
	for pickupEnum in pickupEnums:
		pickupItem(pickupEnum)
	
	return true

func pickupItem(pickupEnum) -> bool:
	playerInv = parentPlayer.inventory_array
	currentInvSize = playerInv.size()
	print("current inv size = ", currentInvSize)
	
	# make check whole array, return too early
	if currentInvSize >= INVENTORY_MAX_SIZE:
		var tempPosition = 0
		var replacementTuple = Vector2(pickupEnum, 1.0)
		for itemTuple in playerInv:
			if itemTuple.x == pickupEnum:
				if itemTuple.y < INVENTORY_MAX_STACK_SIZE:
					print("looking at item ", itemTuple)
					itemTuple.y = itemTuple.y + 1
					print("updated item ", itemTuple)
					replacementTuple = itemTuple
					playerInv[tempPosition] = replacementTuple
					return true
			tempPosition += 1

	var itemTuple = Vector2(pickupEnum, 1.0)
	var itemTuplePos: int = 0
	for tuple in playerInv:
		if tuple.x == pickupEnum:
			if tuple.y < INVENTORY_MAX_STACK_SIZE:
				print("looking at item ", tuple)
				tuple.y = tuple.y + 1
				print("updated item ", tuple)
				itemTuple = tuple
				playerInv[itemTuplePos] = itemTuple
				return true
		print("current item tuple pos ",itemTuplePos)
		itemTuplePos = itemTuplePos + 1
	
	playerInv.append(itemTuple)
	return true
				
