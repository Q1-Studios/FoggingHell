extends Control

var currentInvPos: int = 300
var selectArray:Array = []
var INV_NAV_AMOUNT:int = 3

var invSlotOneSelect: Node
var invSlotTwoSelect: Node
var invSlotThreeSelect: Node

var player:Player 

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	invSlotOneSelect = $InvSlotOne/InvSlotOneSelect
	invSlotTwoSelect = $InvSlotTwo/InvSlotTwoSelect
	invSlotThreeSelect = $InvSlotThird/InvSlotThreeSelect
	
	selectArray.append(invSlotOneSelect)
	selectArray.append(invSlotTwoSelect)
	selectArray.append(invSlotThreeSelect)
	iterateDisableVis()
	invSlotOneSelect.visible = true
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	handleInvNav()
	pass


func handleInvNav() -> void:
	if Input.is_action_just_pressed("increaseInvNav"):
		iterateDisableVis()
		currentInvPos += 1
		toggleSlateWheelVis(currentInvPos)
		
		#setPlayerActiveHand()
		
	if Input.is_action_just_pressed("decreaseInvNav"):
		iterateDisableVis()
		currentInvPos -= 1
		toggleSlateWheelVis(currentInvPos)
	
		#setPlayerActiveHand()

func iterateDisableVis() -> void:
	for item in selectArray:
		item.visible = false

func toggleSlateWheelVis(currentWheelPos) -> void:
	print(currentWheelPos % INV_NAV_AMOUNT)
	match currentWheelPos % INV_NAV_AMOUNT:
		0:
			invSlotOneSelect.visible = true
		1:
			invSlotTwoSelect.visible = true
		2:
			invSlotThreeSelect.visible = true

func setPlayerActiveHand() -> void:
	if player.inventory_array.size() == 0:
		player.active_hand == InventoryEnums.ITEMS.EMPTY
	player.active_hand = player.inventory_array[currentInvPos % INV_NAV_AMOUNT].x
	
	
func setPlayer(passedPlayer) -> void:
	player = passedPlayer

func setInventorySprites() -> void:
	var itemOneId = player.inventory_array[0].x
	var itemTwoId = player.inventory_array[1].x
	var itemThreeId = player.inventory_array[2].x
	
	
