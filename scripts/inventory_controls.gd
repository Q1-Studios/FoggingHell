extends Control

var currentInvPos: int = 300
var selectArray:Array = []
var INV_NAV_AMOUNT:int = 3

var invSlotOneSelect: Node
var invSlotTwoSelect: Node
var invSlotThreeSelect: Node


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	invSlotOneSelect = $InvSlotOne/InvSlotOneSelect
	invSlotTwoSelect = $InvSlotTwo/InvSlotTwoSelect
	invSlotThreeSelect = $InvSlotThird/InvSlotThreeSelect
	
	selectArray.append(invSlotOneSelect)
	selectArray.append(invSlotTwoSelect)
	selectArray.append(invSlotThreeSelect)
	iterateDisableVis()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	handleInvNav()
	pass


func handleInvNav() -> void:
	if Input.is_action_just_pressed("increaseInvNav"):
		print("balls")
		iterateDisableVis()
		currentInvPos += 1
		toggleSlateWheelVis(currentInvPos)
	if Input.is_action_just_pressed("decreaseInvNav"):
		print("balls")
		iterateDisableVis()
		currentInvPos -= 1
		toggleSlateWheelVis(currentInvPos)
		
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
