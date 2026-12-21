class_name Inventory
extends Node


@export var inventoryUISlots:Array[Node]
var inventorySlots:Array[Stack]
var inventorySlotStackCounter:Array[int]
var maxInvenotryStackCount:int
var currentSelectedInvSlot:int = 0

func _ready() -> void:
	updateTextureInInvetnroySlot()

func addItemToInventory(item: Node3D,player:Node3D)-> bool:
	if item.pickupable: 
		if(isInventoryFull()):
			return false
		var counter =0
		if(item.stackable):
			print("item.type")
			for el in inventorySlots: 
				if (el.stack[0].type == item.type && len(inventorySlots[counter].stack) < maxInvenotryStackCount):
					print(item.type)
					inventorySlots[counter].stack.append(item.pickUpItem())
					displayTextureInInventorySlot(item.texture,counter)
					placeItemIntoHand(el.stack[0],player)
					return true
				counter+=1
		if len(inventorySlots) >= len(inventoryUISlots):
			return false
		var st = Stack.new()
		st.stack.append(item.pickUpItem())
		inventorySlots.append(st)
		displayTextureInInventorySlot(item.texture,len(inventorySlots) - 1)
		placeItemIntoHand(st.stack[0],player)
		return true
	return false
#-----------------Remove Functions--------------
func removeItem(item:Node3D)-> void: 
	var counter =0
	for el in inventorySlots: 
		if(el.stack[0].type == item.type): 
			removeFromInventoryAtPos(counter)
		counter +=1
		
func removeItemType(item:ItemEnums.ITEMS)-> Node3D: 
	var counter =0
	for el in inventorySlots: 
		if(el.stack[0].type == item): 
			return removeFromInventoryAtPos(counter)
		counter +=1
	return null
	
func removeFromInventoryAtPos(pos:int)->Node3D: 
	if pos < len(inventorySlots): 
		if len(inventorySlots[pos].stack) > 1:
			var item = inventorySlots[pos].stack.pop_back()
			updateTextureInInvetnroySlot()
			return item
		if len(inventorySlots[pos].stack) == 1: 
			removeTextureInInventorySlot(pos)
			var item =  inventorySlots[pos].stack.pop_back()
			inventorySlots.pop_at(pos)
			return item
			
	return null

func RemoveListOfItems(list:Dictionary[ItemEnums.ITEMS,int])-> Array[Node3D]:
	var arr:Array[Node3D]
	for key in list: 
		for i in range(list.get(key)) : 
			arr.append(removeItemType(key))
	return arr 
#-----------------Contains----------
func containsItemType(item:ItemEnums.ITEMS) -> bool: 
	for el in inventorySlots: 
		if(el.stack[0].type == item): 
			return true
	return false 

func containsItemList(list:Dictionary[ItemEnums.ITEMS,int]) -> bool: 
	var counter=0 
	var arr:Array[bool]
	for key in list:
		for el in inventorySlots: 
			for st in el.stack: 
				if st.type == key: 
					counter+=1
		arr.append((counter>=list.get(key)))
	var contains:bool = true
	for el in arr: 
		if(!contains):
			break
		contains = el
	return contains

func getItemScript(item:ItemEnums.ITEMS)-> PickupItem:
	for el in inventorySlots: 
		if(el.stack[0].type == item): 
			return el.stack[0]
	return null 

func selectItem(item:ItemEnums.ITEMS,player:Node3D)->void:
	for el in range(len(inventorySlots)): 
		if(inventorySlots[el].stack[0].type == item): 
			currentSelectedInvSlot=el
			updateTextureInInvetnroySlot()
			placeItemIntoHand(inventorySlots[el].stack[0],player)
			return

# -----------------Inventory Selection--------------
func previousSlot()->void:
	if currentSelectedInvSlot <= 0: 
		currentSelectedInvSlot = len(inventoryUISlots)-1
	updateTextureInInvetnroySlot()

func nextSlot()->void: 
	currentSelectedInvSlot +=1 
	if currentSelectedInvSlot>= len(inventoryUISlots):
		currentSelectedInvSlot=0
	updateTextureInInvetnroySlot()
	
func displayTextureInInventorySlot(tex:Texture,pos:int) -> void:
	inventoryUISlots[pos].get_child(1).texture = tex 
	inventoryUISlots[pos].get_child(2).text = str(len(inventorySlots[pos].stack))
	
#-------------- Display in the Inventory --------------
func removeTextureInInventorySlot(pos:int)-> void: 
	inventoryUISlots[pos].get_child(1).texture = null
	inventoryUISlots[pos].get_child(2).text = ""
	
func updateTextureInInvetnroySlot()-> void:
	for i in range(len(inventoryUISlots)):
		if i < len(inventorySlots):
			inventoryUISlots[i].get_child(2).text = str(len(inventorySlots[i].stack))
		else:
			inventoryUISlots[i].get_child(2).text = " "

	for i in range(len(inventoryUISlots)):
			inventoryUISlots[i].get_child(0).visible = false
	inventoryUISlots[currentSelectedInvSlot].get_child(0).visible = true

#---------helper Functions
func isInventoryFull()->bool:
	var j = false
	if len(inventorySlots) >= len(inventoryUISlots): 
		j=true
		for i in inventorySlots: 
			if len(i.stack)<maxInvenotryStackCount:
				j = false
	return j

func currentlyEquipped()->PickupItem: 
	if currentSelectedInvSlot < len(inventorySlots):
		if inventorySlots[currentSelectedInvSlot].stack.get(0) != null:
			return inventorySlots[currentSelectedInvSlot].stack.get(0)
	return null

# -------------Add and Remove item from Hand -----------
func placeItemIntoHand(item:Node3D,player:Node3D) -> void:
	var hand = player.find_children("Hand")[0]
	hand.add_child(item)
	item.position = Vector3.ZERO
	item.find_children("ItemCollider")[0].disabled=true

func removeItemFromHand(player:Node3D,item:Node3D)->void: 
		var hand = player.find_children("Hand")[0]
		hand.remove_child(item)
		item.find_children("ItemCollider")[0].disabled=false
