extends Control

var currentInvPos: int = 300
var selectArray:Array = []
var INV_NAV_AMOUNT:int = 3

var invSlotOneSelect: Node
var invSlotTwoSelect: Node
var invSlotThreeSelect: Node

var invSlotOneItem: Node
var invSlotTwoItem: Node
var invSlotThreeItem: Node

var invSlotOneLabel: Node
var invSlotTwoLabel: Node
var invSlotThreeLabel: Node


var player:Player 


@onready var axeSprite = "res://assets/textures/CraftingUI/axe.png"
@onready var berrySprite = "res://assets/textures/CraftingUI/berry.png"
@onready var bridgeSprite = "res://assets/textures/CraftingUI/bridge.png"
@onready var coalSprite = "res://assets/textures/CraftingUI/coal.png"
@onready var fishSprite = "res://assets/textures/CraftingUI/fish.png"
@onready var fishingRodSprite = "res://assets/textures/CraftingUI/rod.png"
@onready var hammerSprite = "res://assets/textures/CraftingUI/hammer.png"
@onready var hasteSprite = "res://assets/textures/CraftingUI/haste.png"
@onready var healSprite = "res://assets/textures/CraftingUI/heal.png"
@onready var ironSprite = "res://assets/textures/CraftingUI/iron.png"
@onready var woodSprite = "res://assets/textures/CraftingUI/log.png"
@onready var pickaxeSprite = "res://assets/textures/CraftingUI/pickaxe.png"
@onready var reviveSprite = "res://assets/textures/CraftingUI/revive.png"
@onready var stoneSprite = "res://assets/textures/CraftingUI/stone.png"
@onready var swordIronSprite = "res://assets/textures/CraftingUI/swordB.png"
@onready var swordWoodSprite = "res://assets/textures/CraftingUI/swordA.png"
@onready var emptySprite = "res://assets/textures/CraftingUI/tile.png"
@onready var torchSprite = "res://assets/textures/CraftingUI/torch.png"
@onready var weedSprite = "res://assets/textures/CraftingUI/weed.png"
@onready var playerHeadSprite ="res://assets/textures/CraftingUI/head-item.png"
@onready var playerTorsoSprite ="res://assets/textures/CraftingUI/torso.png"
@onready var playerLegsSprite ="res://assets/textures/CraftingUI/foot.png"


@onready var axeScn = "res://scenes/Items/Axe.tscn"
@onready var berryScn= "res://scenes/Items/berry.tscn"
@onready var bridgeScn ="res://scenes/Items/Bridge.tscn"
@onready var coalScn = "res://scenes/Items/Coal.tscn"
@onready var fishScn = "res://scenes/Items/Fish.tscn"
@onready var fishingRodScn="res://scenes/Items/FishingPole.tscn"
@onready var hammerScn = "res://scenes/Items/Hammer.tscn"
@onready var hasteScn = "res://scenes/Items/Haste.tscn"
@onready var healScn = "res://scenes/Items/Heal.tscn"
@onready var ironScn = "res://scenes/Items/Iron.tscn"
@onready var woodScn = "res://scenes/Items/Plank.tscn"
@onready var pickaxeScn= "res://scenes/Items/Pickaxe.tscn"
@onready var reviveScn = "res://scenes/Items/Revive.tscn"
@onready var stoneScn = "res://scenes/Items/Cobble.tscn"
@onready var swordIronScn= "res://scenes/Items/WeaponIron.tscn"
@onready var swordWoodScn = "res://scenes/Items/WeaponWood.tscn"
@onready var emptyScn = null
@onready var torchScn ="res://scenes/Items/Torch.tscn"
@onready var weedScn = "res://scenes/Items/Weed.tscn"
@onready var playerHeadScn ="res://assets/models/Deer/head.tscn"
@onready var playerTorsoScn ="res://assets/models/Deer/torso.tscn"
@onready var playerLegsScn="res://assets/Shader/foot.tscn"
@onready var spriteArray = []



@onready var scnArray = []
var activeItem:Node3D
func needToLearnCleanWayToDoThis() -> void:
	spriteArray.append(emptySprite)
	spriteArray.append(woodSprite)
	spriteArray.append(stoneSprite)
	spriteArray.append(fishSprite)
	spriteArray.append(berrySprite)
	spriteArray.append(coalSprite)
	spriteArray.append(ironSprite)
	spriteArray.append(weedSprite)
	spriteArray.append(pickaxeSprite)
	spriteArray.append(axeSprite)
	spriteArray.append(hammerSprite)
	spriteArray.append(fishingRodSprite)
	spriteArray.append(swordWoodSprite)
	spriteArray.append(swordIronSprite)
	spriteArray.append(torchSprite)
	spriteArray.append(bridgeSprite)
	spriteArray.append(reviveSprite)
	spriteArray.append(healSprite)
	spriteArray.append(hasteSprite)
	spriteArray.append(playerHeadSprite)
	spriteArray.append(playerTorsoSprite)
	spriteArray.append(playerLegsSprite)
	
	scnArray.append(emptyScn)
	scnArray.append(woodScn)
	scnArray.append(stoneScn)
	scnArray.append(fishScn)
	scnArray.append(berryScn)
	scnArray.append(coalScn)
	scnArray.append(ironScn)
	scnArray.append(weedScn)
	scnArray.append(pickaxeScn)
	scnArray.append(axeScn)
	scnArray.append(hammerScn)
	scnArray.append(fishingRodScn)
	scnArray.append(swordWoodScn)
	scnArray.append(swordIronScn)
	scnArray.append(torchScn)
	scnArray.append(bridgeScn)
	scnArray.append(reviveScn)
	scnArray.append(healScn)
	scnArray.append(hasteScn)
	scnArray.append(playerHeadScn)
	scnArray.append(playerTorsoScn)
	scnArray.append(playerLegsScn)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	invSlotOneSelect = $InvSlotOne/InvSlotOneSelect
	invSlotTwoSelect = $InvSlotTwo/InvSlotTwoSelect
	invSlotThreeSelect = $InvSlotThird/InvSlotThreeSelect
	
	invSlotOneItem = $InvSlotOne/InvSlotOneItem
	invSlotTwoItem = $InvSlotTwo/InvSlotTwoItem
	invSlotThreeItem = $InvSlotThird/InvSlotThreeItem

	invSlotOneLabel = $InvSlotOne/InvSlotOneLabel
	invSlotTwoLabel = $InvSlotTwo/InvSlotTwoLabel
	invSlotThreeLabel = $InvSlotThird/InvSlotThreeLabel

	selectArray.append(invSlotOneSelect)
	selectArray.append(invSlotTwoSelect)
	selectArray.append(invSlotThreeSelect)
	
	iterateDisableVis()
	invSlotOneSelect.visible = true
	needToLearnCleanWayToDoThis()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	handleInvNav()
	setInventorySpriteBetter()
	callPlayerDropFunction()
	callPlayerConsumeFunction()
	pass


func handleInvNav() -> void:
	if Input.is_action_just_pressed("%s_increaseInvNav" % player.playerId):
		currentInvPos += 1
		toggleSlateWheelVis(currentInvPos)
		
		setPlayerActiveHand()
		
	if Input.is_action_just_pressed("%s_decreaseInvNav" % player.playerId):
		currentInvPos -= 1
		toggleSlateWheelVis(currentInvPos)
		
		setPlayerActiveHand()

func iterateDisableVis() -> void:
	for item in selectArray:
		item.visible = false

func toggleSlateWheelVis(currentWheelPos) -> void:
	iterateDisableVis()
	print(currentWheelPos % INV_NAV_AMOUNT)
	match currentWheelPos % INV_NAV_AMOUNT:
		0:
			invSlotOneSelect.visible = true
			invSlotTwoSelect.visible = false
			invSlotThreeSelect.visible = false
		1:
			invSlotOneSelect.visible = false
			invSlotTwoSelect.visible = true
			invSlotThreeSelect.visible = false
		2:
			invSlotOneSelect.visible = false
			invSlotTwoSelect.visible = false
			invSlotThreeSelect.visible = true

func setPlayerActiveHand() -> void:
	RemoveItemFromHand()
	if player.inventory_array.size() == 0:
		player.active_hand = InventoryEnums.ITEMS.EMPTY
		print("player active hand is: ", player.active_hand)
		return
	elif (currentInvPos % INV_NAV_AMOUNT) >= player.inventory_array.size():
		player.active_hand = InventoryEnums.ITEMS.EMPTY
		print("player active hand is: ", player.active_hand)
		return
	else:
		player.active_hand = player.inventory_array[currentInvPos % INV_NAV_AMOUNT].x
		print("else case player active hand is: ", player.active_hand)
		if(scnArray[player.active_hand]!=null):
			AddItemToHand(scnArray[player.active_hand])
			if player.active_hand == InventoryEnums.ITEMS.TORCH:
				player._on_torch_equipped()
	
	
	
func setPlayer(passedPlayer) -> void:
	player = passedPlayer

#func setInventorySprites() -> void:
#	for i in range(player.inventory_array.size()):
#		if i == 0:
#			var itemOneId = int(player.inventory_array[0].x)
#			invSlotOneItem.texture = load(spriteArray[itemOneId])
#		elif i == 1:
#			var itemTwoId = int(player.inventory_array[1].x)
#			invSlotTwoItem.texture = load(spriteArray[itemTwoId])
#		elif i == 2:
#			var itemThreeId = int(player.inventory_array[2].x)
#			invSlotThreeItem.texture = load(spriteArray[itemThreeId])


func setInventorySpriteBetter() -> void:
	#
	var invSize = player.inventory_array.size()
	if invSize == 1:
		var itemOneId = int(player.inventory_array[0].x)
		invSlotOneItem.texture = load(spriteArray[itemOneId])
		invSlotOneLabel.text = str(int(player.inventory_array[0].y))
		invSlotTwoItem.texture = load(emptySprite)
		invSlotTwoLabel.text = str(0)
		invSlotThreeItem.texture = load(emptySprite)
		invSlotThreeLabel.text = str(0)
	if invSize == 2:
		var itemOneId = int(player.inventory_array[0].x)
		invSlotOneItem.texture = load(spriteArray[itemOneId])
		invSlotOneLabel.text = str(int(player.inventory_array[0].y))
		var itemTwoId = int(player.inventory_array[1].x)
		invSlotTwoItem.texture = load(spriteArray[itemTwoId])
		invSlotTwoLabel.text = str(int(player.inventory_array[1].y))
		invSlotThreeItem.texture = load(emptySprite)
		invSlotThreeLabel.text = str(0)
		
	if invSize == 3:
		var itemOneId = int(player.inventory_array[0].x)
		invSlotOneItem.texture = load(spriteArray[itemOneId])
		invSlotOneLabel.text = str(int(player.inventory_array[0].y))
		var itemTwoId = int(player.inventory_array[1].x)
		invSlotTwoItem.texture = load(spriteArray[itemTwoId])
		invSlotTwoLabel.text = str(int(player.inventory_array[1].y))
		var itemThreeId = int(player.inventory_array[2].x)
		invSlotThreeItem.texture = load(spriteArray[itemThreeId])
		invSlotThreeLabel.text = str(int(player.inventory_array[2].y))



func AddItemToHand(Item) -> void:
	RemoveItemFromHand()
	if Item != null:
		var it = load(Item).instantiate()
		activeItem = it
		player.player_model.get_child(1).get_child(2).add_child(activeItem)

func RemoveItemFromHand()->void:
	if is_instance_valid(activeItem):
		activeItem.queue_free()
		activeItem = null
func callPlayerDropFunction():
	if Input.is_action_just_pressed("%s_drop" % player.playerId):
		if (currentInvPos % INV_NAV_AMOUNT) >= player.inventory_array.size():
			pass
		else:
			player.dropSpecificItemFromInventory(currentInvPos % INV_NAV_AMOUNT)

func callPlayerConsumeFunction():
	if Input.is_action_just_pressed("%s_consume" % player.playerId):
		if (currentInvPos % INV_NAV_AMOUNT) >= player.inventory_array.size():
			pass
		else:
			player.consumeOneSpecificItemFromInventory(currentInvPos % INV_NAV_AMOUNT)
