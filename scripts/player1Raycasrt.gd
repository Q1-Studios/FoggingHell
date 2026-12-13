extends RayCast3D

var heldItem

var INVENTORY_MAX_SIZE: int = 3
var INVENTORY_MAX_STACK_SIZE: int = 3
var currentInvSize: int
var playerInv: Array

var DAMAGE_AMOUNT: int = 10

@onready var parentPlayer = $"../.."

@onready var add_to_inventory_sfx: AudioStreamPlayer3D = $AddToInventorySFX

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
	
	if collider is Interactible:
		collider = collider as Interactible
		
		var active_item = parentPlayer.active_hand;
		if can_harvest(collider, active_item):
			print("Start harvesting")
			collider.damage_self(DAMAGE_AMOUNT)
			
		# Handle collision with water
		if collider is Water:
			var water = collider as Water
			if active_item == InventoryEnums.ITEMS.BRIDGE:
				water.place_bridge()
			elif active_item == InventoryEnums.ITEMS.FISHING_POLE:
				water.fish_4_fish()

	if collider is PlayerHead:
		# pick up player head
		var player_head = collider as PlayerHead
		print("Collected a crumbled friend")
		var success: bool = pickupMultipleItems([
			InventoryEnums.ITEMS.PLAYER_HEAD,
			InventoryEnums.ITEMS.PLAYER_TORSO,
			InventoryEnums.ITEMS.PLAYER_LEGS
		])
		if success: 
			player_head.pickup()
			
	elif collider is PickupItem:
		var item = collider as PickupItem
		if pickupItem(item.get_item_enum()):
			add_to_inventory_sfx.play()
			item.queue_free()

func can_harvest(node: Interactible, active_item: InventoryEnums.ITEMS) -> bool:
	return	(
		node is BerryBush 
		or node is Rock && active_item == InventoryEnums.ITEMS.PICKAXE
		or node is OurTree && active_item == InventoryEnums.ITEMS.AXE	
	)
		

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
		return false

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
				
