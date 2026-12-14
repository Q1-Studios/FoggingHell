extends CharacterBody3D
class_name Player

signal health_update(health: float)
signal endurance_update(endurance: float)

signal pleaseSpawnCraftedItem(itemVetor: Array)

@export_category("Misc")
@export var player_number: int = 1;
@export var active_hand: InventoryEnums.ITEMS
@export var color: Color;

@export_category("Movement")
@export var movement_speed: float = 4.0
@export var sprint_multiplier: float = 1.5
@export var rotation_speed: float = TAU * 2

@export_category("Health")
@export var base_health: float = 100.0
@export var base_endurance: float = 100
@export var endurance_decline: float = 20.0
@export var endurance_increase: float = 5.0
@export var regain_endurance_cooldown_sec: float = 1.0
var hearts: int = 3

@onready var rotation_body = $Rotation
@onready var childRayCast = $Rotation/PlayerRaycast
@onready var regain_endurance_timer: Timer = $RegainEnduranceTimer
@onready var player_model: PlayerModel = $Rotation/PlayerChar
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

@onready var walking_sfx: AudioStreamPlayer3D = $WalkingSFX
@onready var drop_item_sfx: AudioStreamPlayer3D = $DropItemSFX
@onready var player_crumble_sfx: AudioStreamPlayer3D = $PlayerCrumbleSFX
@onready var eating_sfx: AudioStreamPlayer3D = $EatingSFX
@onready var craft_complete_sfx: AudioStreamPlayer3D = $CraftCompleteSFX
@onready var damage_sfx: AudioStreamPlayer3D = $DamageSFX
@onready var torch_ignite_sfx: AudioStreamPlayer3D = $TorchEquippedSFX

var healthScript:Node

@onready var inventory_array = [Vector2(InventoryEnums.ITEMS.TORCH, 1.0)]

var playerParent = get_parent()


var playerId: String = str("player", player_number);
var health: float
var endurance: float

var HEALING_AMOUNT:int = 10
var FISH_ENDURANCE: int = 5
var BERRY_ENDURANCE: int = 3
func _ready() -> void:
	(player_model.backpack as Backpack).set_color(color)
	playerId = str("player", player_number)
	health = base_health
	endurance = base_endurance
	regain_endurance_timer.timeout.connect(_on_regain_endurance_timer_timeout)
	regain_endurance_timer.start(regain_endurance_cooldown_sec)
	
	print(InventoryEnums.ITEMS.keys()[active_hand])

	
func _physics_process(delta: float) -> void:
	if not is_downed():
		move_player(delta)
	else:
		if walking_sfx.playing:
			walking_sfx.stop()
	get_input_Interaction()
	print_inventory()
	
func move_player(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	var input_dir: Vector2 = get_input_dir()
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * movement_speed
		velocity.z = direction.z * movement_speed
		if not walking_sfx.playing:
			walking_sfx.play()
		if walking_sfx.stream_paused:
			walking_sfx.stream_paused = false
	else:
		velocity.x = move_toward(velocity.x, 0, movement_speed)
		velocity.z = move_toward(velocity.z, 0, movement_speed)
		if not walking_sfx.stream_paused:
			walking_sfx.stream_paused = true

	if is_sprinting() and endurance > 0:
		regain_endurance_timer.stop()
		velocity.x = velocity.x * sprint_multiplier
		velocity.z = velocity.z * sprint_multiplier
		update_endurance(-endurance_decline * delta)
	elif regain_endurance_timer.is_stopped():
		regain_endurance_timer.start(regain_endurance_cooldown_sec)
	
	var movement_direction = Vector2(velocity.x, velocity.z)
	var horizontal_velocity: float = movement_direction.length()
	if not is_downed():
		var relative_velocity: float = (horizontal_velocity / (movement_speed * sprint_multiplier))
		player_model.set_movement_speed(relative_velocity)
	else:
		player_model.set_movement_speed(0)
		walking_sfx.stop()

	# Rotation
	if horizontal_velocity > 0:
		rotation_body.rotation.y = rotate_toward(
			rotation_body.rotation.y, 
			Vector2(direction.x, -direction.z).angle(), 
			rotation_speed * delta
		)
		
	move_and_slide()
	
func get_input_dir() -> Vector2:
	return Input.get_vector(
		str(playerId, "_down"),
		str(playerId, "_up"),  
		str(playerId, "_left"),
		str(playerId, "_right")
	)
	
func is_sprinting() -> bool:
	return Input.is_action_pressed("%s_sprint" % playerId)
	
func heal(amount:int)-> void: 
	update_health(+amount)
	
	if health > base_health/3*2 and hearts < 3:
		healthScript.AddHealth()
		hearts += 1
	if health > base_health/3 and hearts < 2:
		healthScript.AddHealth()
		hearts += 1
	if health > 0 and hearts < 1:
		healthScript.AddHealth()
		hearts += 1
		
	#if((int(floor(health))%3)==0): 
		#healthScript.AddHealth()

func take_damage(dmg: float) -> void:
	update_health(-dmg)
	
	if health < base_health/3*2 and hearts > 2:
		healthScript.RemoveHealth()
		hearts -= 1
	if health < base_health/3 and hearts > 1:
		healthScript.RemoveHealth()
		hearts -= 1
	if health <= 0 and hearts > 0:
		healthScript.RemoveHealth()
		hearts -= 1
		
	#if((int(floor(health))%3)==0): 
		
	if is_downed():
		crumble_under_the_pressure()
	else:
		damage_sfx.play()
		
func crumble_under_the_pressure() -> void:
	print("Player %s is crumbeling" % player_number)
	player_model.crumble_under_the_pressure()
	player_crumble_sfx.play()
	collision_shape.disabled = true

func update_health(val: float) -> void:
	health = clamp(0, health + val, base_health)
	
	health_update.emit(health)
	
func is_downed() -> bool:
	return health <= 0

func get_input_Interaction() -> void:
	if Input.is_action_pressed(str(playerId, "_interact")):
		childRayCast.set_enabled(true)
		player_model.start_attacking()
	else: 
		childRayCast.set_enabled(false)

func print_inventory() -> void:
	# please add player 2/ general multiplayer support
	if Input.is_action_just_pressed("%s_inventory" % playerId):
		print_inventory_helper()

func print_inventory_helper() -> void:
	print(inventory_array.size())
	for itemTuple in inventory_array:
		#print(InventoryEnums.ITEMS.keys()[itemTuple.x])
		print(InventoryEnums.ITEMS.keys()[itemTuple.x], " count ", itemTuple.y)
			
func update_endurance(val: float) -> void:
	endurance = clamp(0, endurance + val, base_endurance)
	endurance_update.emit(endurance)
	#print("%s Endurance: %s" % [playerId, str(endurance)])

func _on_regain_endurance_timer_timeout() -> void:
	update_endurance(endurance_increase)

func triggerCraft(itemVector) -> void:
	if Input.is_action_pressed("%s_craft" % playerId):
		craft(itemVector)

#M Button to craft torch
# itemVector is used on recipe dictionary ->  1:1 match of order and amount as in recipe dict
func craft(itemVector) -> void:
	var itemRecipeName = RecipeDictionary.recipe.keys()[itemVector.x]
	var itemRecipe = RecipeDictionary.recipe[itemRecipeName]
	var inventoryDuplicate = inventory_array.duplicate()
	var itemRecipeDuplicate = itemRecipe.duplicate()

	var positionInArray = 0
	for itemTupleInventory in inventory_array:
		for itemTupleRecipe in itemRecipe:
			if itemTupleInventory.x == itemTupleRecipe.x:
				if itemTupleInventory.y >= itemTupleRecipe.y:
					#print("Position in inventory ", positionInArray, " we have enough items")
					if itemTupleInventory.y == itemTupleRecipe.y:
						positionInArray = removeSpecificVector(inventoryDuplicate, itemTupleInventory) #position of tuple to be removed in duplicate inv array with which we then overwrite our inv with
						inventoryDuplicate.remove_at(positionInArray)
						
					else:
						var currentTuple = inventoryDuplicate[positionInArray]
						currentTuple.y = currentTuple.y - itemTupleRecipe.y
						inventoryDuplicate[positionInArray] = currentTuple
					
					#print_inventory_helper()
					var _removedRecipeVector = itemRecipeDuplicate.pop_at(0)
					#print("Popped Item", _removedRecipeVector)
		positionInArray += 1
	
	if itemRecipeDuplicate.is_empty():
		inventory_array = inventoryDuplicate
		var itemId = remapRecipeToItem(itemRecipeName)
		var signalVector = [itemId, itemVector[1], name]
		emit_signal("pleaseSpawnCraftedItem", signalVector)
		craft_complete_sfx.play()
		#print(RecipeDictionary.recipe.keys()[itemVector.x], " spawned")

func remapRecipeToItem(itemRecipeName):
	for enumName in InventoryEnums.ITEMS:
		if enumName.match(itemRecipeName):
			print("crafted Item", InventoryEnums.ITEMS[enumName])
			return InventoryEnums.ITEMS[enumName]
	
func removeSpecificVector(duplicateInv, item) -> int:
	var positionInArray = 0
	for itemTuple in duplicateInv:
		if itemTuple.x == item.x:
			return positionInArray
		positionInArray += 1
	print("RemoveSpecificVector got fucked and is in should never happen state")
	return -1 # Idk how we even got here, should not be the case that i dont find the item ID

func dropSpecificItemFromInventory(inventorySlot) -> void:
	var poppedVector = inventory_array.pop_at(inventorySlot)
	print(poppedVector.x)
	for iteration in range(poppedVector.y):
		var signalVector = [poppedVector.x, 1.0, name]
		emit_signal("pleaseSpawnCraftedItem", signalVector)
	if poppedVector.y > 0:
		drop_item_sfx.play()

func consumeOneSpecificItemFromInventory(inventorySlot) -> void:
	var item = inventory_array[inventorySlot]
	print(item.x)
	var castedId = int(item.x)
	match castedId:
		InventoryEnums.ITEMS.FISH:
			update_endurance(FISH_ENDURANCE)
			print("ate fish", endurance)
			helperRemoveOneItem(inventorySlot)
			eating_sfx.play()
		InventoryEnums.ITEMS.BERRY:
			update_endurance(BERRY_ENDURANCE)
			print("ater berry: ", health)
			helperRemoveOneItem(inventorySlot)
			eating_sfx.play()
		InventoryEnums.ITEMS.HEAL:
			print("old health: ", health)
			heal(10)
			print("new health: ", health)
			helperRemoveOneItem(inventorySlot)
			eating_sfx.play()
		InventoryEnums.ITEMS.HASTE:
			# needs timer for attack boost
			eating_sfx.play()
			pass

func helperRemoveOneItem(currentInventorySlot):
	print("old inv")
	print_inventory_helper()
	var item = inventory_array[currentInventorySlot]
	item.y -= 1
	if item.y <= 0:
		inventory_array.pop_at(currentInventorySlot)
	else:
		inventory_array[currentInventorySlot] = item
	print("new inv")
	print_inventory_helper()

func _on_torch_equipped() -> void:
	torch_ignite_sfx.play()
