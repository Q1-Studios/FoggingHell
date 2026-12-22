class_name Inventory
extends Node


@export var inventoryUISlots:Array[Node]
var inventorySlots:Array[Stack]
var inventorySlotStackCounter:Array[int]
var maxInvenotryStackCount:int = 3
var currentSelectedInvSlot:int = 0
var inHand:Node3D
var player:Node3D 

func _ready() -> void:
	inventorySlots.resize(len(inventoryUISlots))
	updateTextureInInvetnroySlot()
func assignPlayer(p:Node3D)->Inventory:
	player=p
	return self

func addItemToInventory(item: Node3D)-> bool:
	if item.pickupable: 
		if(isInventoryFull()):
			return false
		var counter =0
		if(item.stackable):
			print("item.type")
			#Adding to Stack
			for el in inventorySlots: 
				if (el != null):
					if (el.stack[0].type == item.type && len(inventorySlots[counter].stack) < maxInvenotryStackCount):
						print(item.type)
						inventorySlots[counter].stack.append(item.pickUpItem())
						updateTextureInInvetnroySlot()
						updateHand()
						return true
				counter+=1
		var pos = inventorySlots.find(null)
		if pos == -1:
			return false
		var st = Stack.new()
		st.stack.append(item.pickUpItem())
		inventorySlots[pos] = st
		updateTextureInInvetnroySlot()
		updateHand()
		return true
	return false
#-----------------Remove Functions--------------
func removeItem(item:Node3D)-> void: 
	var counter =0
	for el in inventorySlots: 
		if(el != null && el.stack[0].type == item.type): 
			removeFromInventoryAtPos(counter)
			return
		counter +=1
		
func removeItemType(item:ItemEnums.ITEMS)-> Node3D: 
	var counter =0
	for el in inventorySlots: 
		if(el != null && el.stack[0].type == item): 
			return removeFromInventoryAtPos(counter)
		counter +=1
	return null
	
func removeFromInventoryAtPos(pos:int)->Node3D: 
	if pos < len(inventorySlots) && inventorySlots[pos]!= null: 
		if len(inventorySlots[pos].stack) > 1:
			var item = inventorySlots[pos].stack.pop_back()
			updateTextureInInvetnroySlot()
			return item
		if len(inventorySlots[pos].stack) == 1: 
			removeTextureInInventorySlot(pos)
			var item =  inventorySlots[pos].stack.pop_back()
			inventorySlots[pos]=null
			updateTextureInInvetnroySlot()
			updateHand()
			return item
			
	return null

func RemoveListOfItems(list:Dictionary[ItemEnums.ITEMS,int])-> Array[Node3D]:
	var arr:Array[Node3D]
	if !containsItemList(list):
		return arr
	for key in list: 
		for i in range(list.get(key)) : 
			arr.append(removeItemType(key))
	return arr 
#-----------------Contains----------
func containsItemType(item:ItemEnums.ITEMS) -> bool: 
	for el in inventorySlots: 
		if(el != null && el.stack[0].type == item): 
			return true
	return false 

func containsItemList(list:Dictionary[ItemEnums.ITEMS,int]) -> bool: 
	var counter=0 
	var arr:Array[bool]
	for key in list:
		counter=0
		for el in inventorySlots: 
			if el != null:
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
		if(el != null && el.stack[0].type == item): 
			return el.stack[0]
	return null 

func selectItem(item:ItemEnums.ITEMS)->void:
	for el in range(len(inventorySlots)): 
		if(inventorySlots[el] != null && inventorySlots[el].stack[0].type == item): 
			currentSelectedInvSlot=el
			updateTextureInInvetnroySlot()
			updateHand()
			return

# -----------------Inventory Selection--------------
func previousSlot()->void:
	currentSelectedInvSlot-=1
	if currentSelectedInvSlot < 0: 
		currentSelectedInvSlot = len(inventoryUISlots)-1
	updateTextureInInvetnroySlot()
	updateHand()

func nextSlot()->void: 
	currentSelectedInvSlot +=1 
	if currentSelectedInvSlot>= len(inventoryUISlots):
		currentSelectedInvSlot=0
	updateTextureInInvetnroySlot()
	updateHand()
	
func displayTextureInInventorySlot(tex:Texture,pos:int) -> void:
	inventoryUISlots[pos].get_child(1).texture = tex 
	inventoryUISlots[pos].get_child(2).text = str(len(inventorySlots[pos].stack))
	
#-------------- Display in the Inventory --------------
func removeTextureInInventorySlot(pos:int)-> void: 
	inventoryUISlots[pos].get_child(1).texture = null
	inventoryUISlots[pos].get_child(2).text = ""
	
func updateTextureInInvetnroySlot()-> void:
	for i in range(len(inventoryUISlots)):
		if i < len(inventorySlots) && inventorySlots[i]!=null:
			inventoryUISlots[i].get_child(1).texture = inventorySlots[i].stack[0].texture 
			inventoryUISlots[i].get_child(2).text = str(len(inventorySlots[i].stack))
		else:
			inventoryUISlots[i].get_child(2).text = " "

	for i in range(len(inventoryUISlots)):
			inventoryUISlots[i].get_child(0).visible = false
	inventoryUISlots[currentSelectedInvSlot].get_child(0).visible = true

#---------helper Functions
func isInventoryFull()->bool:
	var j = false
	if !inventorySlots.has(null): 
		j=true
		for i in inventorySlots: 
			if len(i.stack)<maxInvenotryStackCount:
				j = false
	return j

func currentlyEquipped()->PickupItem: 
	if inventorySlots[currentSelectedInvSlot]==null: 
		return null
	if currentSelectedInvSlot < len(inventorySlots) && inventorySlots[currentSelectedInvSlot]!= null:
		if inventorySlots[currentSelectedInvSlot].stack.get(0) != null:
			return inventorySlots[currentSelectedInvSlot].stack.get(0)
	return null

# -------------Add and Remove item from Hand -----------
func placeItemIntoHand(item:Node3D) -> void:
	var hand = player.find_children("Hand")[0]
	hand.add_child(item)
	item.position = Vector3.ZERO
	item.find_children("ItemCollider")[0].disabled=true

func removeItemFromHand(item:Node3D)->void: 
		var hand = player.find_children("Hand")[0]
		hand.remove_child(item)
		item.find_children("ItemCollider")[0].disabled=false

func updateHand()->void:
	var equipped = currentlyEquipped()
	if inHand != equipped: 
		if(equipped!=null):
			placeItemIntoHand(equipped)
		if(inHand!=null):
			removeItemFromHand(inHand)
	inHand=equipped
