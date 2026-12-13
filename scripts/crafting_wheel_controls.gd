extends Control

var active: bool = true
var currentWheelPos: int = 90
var WHEEL_NAV_AMOUNT: int = 9

var torchSelect: Node
var bridgeSelect: Node
var reviveSelect: Node
var healSelect: Node
var hasteSelect: Node
var weaponWoodSelect: Node
var weaponIronSelect: Node
var fishingRodSelect: Node
var hammerSelect: Node

var player:Player
@onready var ring = $TextureRect
@onready var recipe_label: Label = $TextureRect/Recipe

var itemIdToCraft: int 
var selectArray = []
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	torchSelect = $TextureRect/TorchSlate/TorchSelect
	bridgeSelect = $TextureRect/BridgeSlate/BridgeSelect
	reviveSelect = $TextureRect/ReviveSlate/ReviveSelect
	healSelect = $TextureRect/HealSlate/HealSelect
	hasteSelect = $TextureRect/HasteSlate/HasteSelect
	weaponWoodSelect = $TextureRect/WeaponWoodSlate/WeaponWoodSelect
	weaponIronSelect = $TextureRect/WeaponIronSlate/WeaponIronSelect
	fishingRodSelect = $TextureRect/FishingRodSlate/FishingRodSelect
	hammerSelect = $TextureRect/HammerSlate/HammerSelect
	
	
	selectArray.append(torchSelect)
	selectArray.append(bridgeSelect)
	selectArray.append(reviveSelect)
	selectArray.append(healSelect)
	selectArray.append(hasteSelect)
	selectArray.append(weaponWoodSelect)
	selectArray.append(weaponIronSelect)
	selectArray.append(fishingRodSelect)
	selectArray.append(hammerSelect)
	
	iterateDisableVis()
	
	#print("crafting node script printing if it has player: ", player)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	craftItem()
	toggleWheelVis()
	handleWheelNav()

func toggleWheelVis() -> void:
	if Input.is_action_just_pressed("%s_openCraftingWheel" % player.playerId) and active == false:
		visible = true
		active = true
	elif Input.is_action_just_pressed("%s_openCraftingWheel" % player.playerId) and active == true:
		visible = false
		active = false
		
func handleWheelNav() -> void:
	if Input.is_action_just_pressed("%s_increaseWheelNav" % player.playerId) and active == true:
		iterateDisableVis()
		currentWheelPos += 1
		#print(currentWheelPos % WHEEL_NAV_AMOUNT)
		toggleSlateWheelVis(currentWheelPos)
	if Input.is_action_just_pressed("%s_decreaseWheelNav" % player.playerId) and active == true:
		iterateDisableVis()
		currentWheelPos -= 1
		#print(currentWheelPos % WHEEL_NAV_AMOUNT)
		toggleSlateWheelVis(currentWheelPos)
		
	var itemRecipeName = RecipeDictionary.recipe.keys()[currentWheelPos % WHEEL_NAV_AMOUNT]
	var itemRecipe = RecipeDictionary.recipe[itemRecipeName]
	recipe_label.text = _get_crafting_recipe(itemRecipe)

func _get_crafting_recipe(recipe: Array) -> String:
	var lines := PackedStringArray()
	for vector: Vector2 in recipe:
		print("Ingredient ", vector)
		var item_name = InventoryEnums.ITEMS.find_key(vector.x as int)
		if item_name == null:
			item_name = "UNKNOWN"
		var value: int = vector.y as int
		if value <= 0:
			continue
		lines.append("%d x %s" % [value, item_name])
		
	return "\n".join(lines)
	
func toggleSlateWheelVis(currentWheelPos) -> void:
	print(currentWheelPos % WHEEL_NAV_AMOUNT)
	match currentWheelPos % WHEEL_NAV_AMOUNT:
		0:
			torchSelect.visible = true
		1:
			bridgeSelect.visible = true
		2:
			reviveSelect.visible = true
		3:
			healSelect.visible = true
		4:
			hasteSelect.visible = true
		5:
			weaponWoodSelect.visible = true
		6:
			weaponIronSelect.visible = true
		7:
			fishingRodSelect.visible = true
		8:
			hammerSelect.visible = true

func craftItem() -> void:
	if Input.is_action_just_pressed("%s_craft" % player.playerId) and active == true:
		#print("Craft wheel controls -> current player ", player)
		player.craft(Vector2(currentWheelPos % WHEEL_NAV_AMOUNT, 1.0))

func iterateDisableVis() -> void:
	for item in selectArray:
		item.visible = false


func setPlayer(passedPlayer) -> void:
	#print("crafting wheel has set player to ", passedPlayer)
	player = passedPlayer
