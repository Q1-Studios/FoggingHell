extends Node3D
class_name Map

@export_category("Fog")
@export var fog_spawn_offset_z = 20.0
@export var fog_spawn_offset_x = 30.0
@export var fog_movement_speed: float = 0.5
@export var fog_damage: float = 30.0
@export var fog_damage_range: float = 10.0

@export_category("Wolphies")
@export var wolphi_scale: float = 0.4

@onready var nav_region: NavigationRegion3D = $NavigationRegion3D
@onready var levelGenerator: LevelGenerator = $NavigationRegion3D/MapGeneration
@onready var the_fog: Node3D = $FogTest
@onready var fog_movement_timer: Timer = $FogMovementTimer
@onready var fog_damage_cooldown_timer: Timer = $FogDamageCooldown

const WOLPHI_SCENE: PackedScene = preload("res://scenes/wolphi.tscn")

var players: Array[Node3D]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for player in get_tree().get_nodes_in_group("Players"):
		players.append(player as Player)
		player.pleaseSpawnCraftedItem.connect(spawnItem)
	# [mission, start_pos, hut_pos, map.cell_to_world(start_pos), map.cell_to_world(hut_pos), blobs]
	var level =  await levelGenerator.generateLevel(3.0, 0)
	
	# Wait one physics frame so StaticBody3D colliders register
	await get_tree().physics_frame

	# Bake the navigation mesh
	nav_region.bake_navigation_mesh(true)
	#do not await baking because of speeeeed
	#await nav_region.bake_finished
	
	var mission: Array = level[0]
	var start_pos: Vector3 = level[1]
	var goal_pos: Vector3 = level[2]
	var world_start: Vector3 = level[3]
	var world_goal: Vector3 = level[4]
	var blobs: Array = level[5]
	var rng: RandomNumberGenerator = level[6]
	var goal_hut: Node3D = level[7]
	
	$Players/Player.position = world_start + Vector3(2, 0, -2)
	the_fog.global_position = $Players/Player.position - Vector3(fog_spawn_offset_x, 0, fog_spawn_offset_z)

	fog_movement_timer.autostart = true
	fog_damage_cooldown_timer.one_shot = true
	
	spawn_wolphies(blobs, world_start, rng)
	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	
	if fog_damage_cooldown_timer.is_stopped():
		check_for_players()
		fog_damage_cooldown_timer.start()
	
func check_for_players() -> void:
	for node in get_tree().get_nodes_in_group("Players"):
		if not node is Player:
			continue

		var player = node as Player
		if not player.is_downed() and is_player_in_fog(player as Player):
			print("Player %s is taking damage" % str(player.player_number))
			player.take_damage(fog_damage)
		
func is_player_in_fog(player: Player) -> bool:
	return player.global_position.z < (the_fog.global_position.z + fog_damage_range)
	
func spawn_wolphies(blobs: Array, world_start: Vector3, rng: RandomNumberGenerator) -> void:
	print("Spawning wolphies for seed " + str(rng.seed))
	var blobs_size: int = blobs.size()
	var chosen_blob_indices: Array[int] = []
	var chosen_blobs_count = rng.randi_range(1, blobs_size-1)
	
	print(str("Choosing ", chosen_blobs_count, " blobs from ", blobs_size, " for spawning"))
	
	# prevent endless looping
	var max_iterations: int = 100
	var iteration: int = 0
	while chosen_blob_indices.size() < chosen_blobs_count and iteration < max_iterations:
		iteration += 1
		var index = rng.randi_range(0, blobs_size - 1);
		
		#one wolphi per blob
		if chosen_blob_indices.has(index):
			continue;
			
		var blob = blobs[index]
		if blob.has("tiles"):
			var tiles: Array = blob.get("tiles", []);
			if tiles.size() < 1:
				continue;
			
			var tile: Vector3 = tiles[rng.randi_range(0, tiles.size() - 1)]
			if tile.z < world_start.z + 20:
				# Prevent wolphies form spawn camping
				continue;
			
			# Spawning wolphi
			var wolphi: Wolphi = WOLPHI_SCENE.instantiate()
			add_child(wolphi)
			wolphi.scale = Vector3.ONE * wolphi_scale
			wolphi.global_position = tile
			print("Spawned wolphi at " + str(tile))
			chosen_blob_indices.append(index)
	
	print(str("Choosing ", chosen_blobs_count, " blobs from ", blobs_size, " for spawning"))
	# select random blob indices
	while chosen_blob_indices.size() < chosen_blobs_count:
		var index = rng.randi_range(0, blobs_size - 1);
		if not chosen_blob_indices.has(index):
			chosen_blob_indices.append(index)
	
	print(str("Choosen indices ", str(chosen_blob_indices)))
	# get blobs objects
	for index in chosen_blob_indices:
		var blob = blobs[index]
		if blob.has("tiles"):
			var tiles: Array = blob.get("tiles", []);
			if tiles.size() < 1:
				continue;
			
			#Spawning wolphi
			var tile: Vector3 = tiles[rng.randi_range(0, tiles.size() - 1)]
			var wolphi: Wolphi = WOLPHI_SCENE.instantiate()
			add_child(wolphi)
			print("Spawned wolphi at " + str(tile))
			wolphi.scale = Vector3.ONE * wolphi_scale
			wolphi.global_position = tile
	
func spawnItem(itemData: Array):
	var currentPlayer = players[0]
	for player in players:
		if player.name == itemData[2]:
			currentPlayer = player
	
	
	var itemId = itemData[0]
	var count = itemData[1]
	
	for i in range(count):
		var item = _esKrachtSwitchCaseIdToSceneIsShiachAberKeineZeit(itemId).instantiate()
		levelGenerator.add_child(item)
		item.global_position = currentPlayer.global_position + Vector3.UP * 0.6
	print(itemData)

func _on_fog_movement_timer_timeout() -> void:
	the_fog.global_position.z += fog_movement_speed
	
	
func _esKrachtSwitchCaseIdToSceneIsShiachAberKeineZeit(itemId) -> PackedScene:
	match itemId:
		ItemEnums.ITEMS.HAMMER:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.FISHING_POLE:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.WEAPON_WOOD:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.WEAPON_IRON:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.TORCH:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.BRIDGE:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.REVIVE: return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.HEAL: return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.HASTE:  return preload("res://scenes/Items/Plank.tscn")
		_: return preload("res://scenes/Items/Plank.tscn")
