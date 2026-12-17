class_name Inventory
extends Node


@export var inventoryUISlots:Array[Node]
var inventorySlots:Array[Stack]
var inventorySlotStackCounter:Array[int]
var maxInvenotryStackCount:int
var currentSelectedInvSlot:int = 0

# Called when the node enters the scene tree for the first time.
func addItemToInventory(item: Node3D,playerHand:Node3D)-> bool:
	if(len(inventorySlots) >= len(inventoryUISlots)):
		return false
	var counter =0
	for el in inventorySlots: 
		if ((el.type) == item.type and len(inventorySlots[counter].stack) < maxInvenotryStackCount):
				inventorySlots[counter].stack.append(item.pickUpItem(playerHand))
				displayTextureInInventorySlot(item.texture,counter)
				return true
	var st = Stack.new()
	st.stack.append(item)
	inventorySlots.append(st)
	return true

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
			updateTextureInInvetnroySlot(pos)
			return inventorySlots[pos].stack.pop_back()
		if len(inventorySlots[pos].stack) == 1: 
			removeTextureInInventorySlot(pos)
			return inventorySlots.pop_at(pos)
	return null
	
func nextSlot()->void: 
	currentSelectedInvSlot +=1 
	if currentSelectedInvSlot>= len(inventoryUISlots):
		currentSelectedInvSlot=0
	updateTextureInInvetnroySlot(0)

func RemoveListOfItems(list:Dictionary[ItemEnums.ITEMS,int])-> Array[Node3D]:
	var arr = Array[Node3D]
	for key in list: 
		for i in range(list.get(key)) : 
			arr.append(removeItemType(key))
	return arr 

func containsItem(item:Node3D) -> bool: 
	for el in inventorySlots: 
		if(el.stack[0].type == item.type): 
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
	
func previousSlot()->void:
	if currentSelectedInvSlot <= 0: 
		currentSelectedInvSlot = len(inventoryUISlots)-1
	updateTextureInInvetnroySlot(0)

func displayTextureInInventorySlot(tex:Texture,pos:int) -> void:
	inventoryUISlots[pos].get_child(1).Texture = tex 
	inventoryUISlots[pos].get_child(2).Text = len(inventorySlots[pos].stack)
	
func removeTextureInInventorySlot(pos:int)-> void: 
	inventoryUISlots[pos].get_child(1).Texture = null
	inventoryUISlots[pos].get_child(2).Text = ""
	
func updateTextureInInvetnroySlot(pos:int)-> void: 
	for i in range(len(inventoryUISlots)):
		inventoryUISlots[i].get_child(0).visible = false
	inventoryUISlots[currentSelectedInvSlot].get_child(0).visible = true
	inventoryUISlots[pos].get_child(2).Text = len(inventorySlots[pos].stack)

func isInventoryFull()->bool: 
	return len(inventorySlots) >= len(inventoryUISlots)
	
