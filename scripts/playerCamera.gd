class_name Player_Camera extends Camera3D

@export_category("Offset")
@export var camera_offset: Vector3 = Vector3(10, 0, 10)

@export_category("Movement")
@export var lerp_speed: float = 0.5
@export var invScene: PackedScene = preload("res://scenes/Inventory.tscn")
@export var craftScene: PackedScene = preload("res://scenes/CraftingWheel.tscn")
@export var healthScene: PackedScene = preload("res://scenes/Health.tscn")


const INITIAL_ROTATION: Vector3 = Vector3(
	deg_to_rad(-50.0),
	deg_to_rad(-90.0),
	deg_to_rad(0.0)
)

var players: Array[Player] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for player in get_tree().get_nodes_in_group("Players"):
		players.append(player as Player)
	
	rotation = INITIAL_ROTATION
	spawnInvAndCraft()
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(_delta: float) -> void:
	if players.is_empty():
		return # Dispatch amount of Y compute groups (536870913) is larger than device limit (65535)

	var pos_x: float = 0.0
	var pos_z: float = 0.0
	
	for player in players:
		pos_x += player.global_position.x
		pos_z += player.global_position.z
	pos_x /= players.size()
	pos_z /= players.size()
	
	var camera_position = Vector3(pos_x, global_position.y, pos_z) - camera_offset
	global_position = global_position.lerp(camera_position, lerp_speed)

@export var disableInvAndCraftOverrideHack:bool = false	
func spawnInvAndCraft() -> void:
	if disableInvAndCraftOverrideHack:
		return
	var counter = 0
	for currPlayer in players:
		var newInv = invScene.instantiate()
		var newCraft = craftScene.instantiate()
		var newHealth = healthScene.instantiate()
		
		add_child(newInv)
		add_child(newCraft)
		add_child(newHealth)
		
		newInv.setPlayer(currPlayer)
		print(newInv.player)
		newCraft.setPlayer(currPlayer)
		currPlayer.healthScript = newHealth
		newHealth.setColor(currPlayer.color)
		newCraft.ring.self_modulate= currPlayer.color
		
		print(newCraft.player)
		if counter == 0:
			newInv.position = Vector2(10.0, 10.0)
			newCraft.position = Vector2(10.0, 150.0)
			newHealth.position = Vector2(400.0, 50.0)
		elif counter == 1:
			# substract more i go up on y axis
			# will fix this in the future
			newInv.position = get_viewport().get_visible_rect().size - Vector2(400.0, 1075.0)
			newCraft.position = get_viewport().get_visible_rect().size - Vector2(400.0, 955.0)
			newHealth.position = get_viewport().get_visible_rect().size - Vector2(400.0+200.0, 1075.0-50.0)
		elif counter == 2:
			newInv.position = get_viewport().get_visible_rect().size - Vector2(400.0, 130.0)
			newCraft.position = get_viewport().get_visible_rect().size - Vector2(400.0, 470.0)
			newHealth.position = get_viewport().get_visible_rect().size - Vector2(400.0+200.0, 130.0+50.0)
		elif counter == 3:
			newInv.position = get_viewport().get_visible_rect().size - Vector2(1900.0, 130.0)
			newCraft.position = get_viewport().get_visible_rect().size - Vector2(1900.0, 470.0)
			newCraft.position = get_viewport().get_visible_rect().size - Vector2(1900.0-400.0, 470.0-50.0)
		counter += 1
		
