extends Node3D
class_name Map

@export_category("Fog")
@export var fog_spawnOffset_z = 15.0
@export var fog_spawnOffset_x = 30.0
@export var fog_movement_speed: float = 0.7
@export var fog_damage: float = 30.0
@export var fog_damage_range: float = 1.0
@export var lightning_offset_z: float = 10.0
@export var laggingPlayerDistance: float = 5.0

@export_category("Wolphies")
@export var wolphi_scale: float = 0.4

@export_category("Map bounds")
@export var bounds_wall_height: float = 30.0
@export var bounds_wall_thickness: float = 1.0

@onready var nav_region: NavigationRegion3D = $NavigationRegion3D
@onready var levelGenerator: LevelGenerator = $NavigationRegion3D/MapGeneration
@onready var the_fog: Node3D = $FogTest
@onready var fog_movement_timer: Timer = $FogMovementTimer
@onready var fog_damage_cooldown_timer: Timer = $FogDamageCooldown
@onready var do_the_zeus: Timer = $DoTheZeus
@onready var lightning_origin: Marker3D = $FogTest/LIGHTNINGSPAWNER/Pathrenderer/Node3D/Origin
@onready var lightning_target: Marker3D = $FogTest/LIGHTNINGSPAWNER/Pathrenderer/Node3D/Target
@onready var lightning_sfx: AudioStreamPlayer3D = $FogTest/LIGHTNINGSPAWNER/Pathrenderer/Node3D/Target/LightningSFX

const WOLPHI_SCENE: PackedScene = preload("res://scenes/wolphi.tscn")
const AXE_SCENE: PackedScene = preload("res://scenes/Items/Axe.tscn")
const PICKAXE_SCENE: PackedScene = preload("res://scenes/Items/Pickaxe.tscn")

const AXE_OFFSET: Vector3 = Vector3(-2, 0, -1)
const PICKAXE_OFFSET: Vector3 = Vector3(-2, 0, 1)
const LEVEL_TOOLS: Array[int] = [ItemEnums.ITEMS.AXE, ItemEnums.ITEMS.PICKAXE]

var players: Array[CharacterBody3D]
@export var difficulty: float = 1.0
var spawned_wolphies: bool = false
var goal_hut: GoalHut

var bounds_body: StaticBody3D
var bounds_min_z: float = -INF

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for player in get_tree().get_nodes_in_group("Players"):
		players.append(player as Player)
		player.pleaseSpawnCraftedItem.connect(spawnItem)
	start_level(true)


func start_level(is_first: bool) -> void:
	# [mission, start_pos, hut_pos, map.cell_to_world(start_pos), map.cell_to_world(hut_pos), blobs, rng, goal_hut]
	var level = levelGenerator.generateLevel(difficulty, 0)
	update_bounds()
	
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
	var goal_hut: GoalHut = level[7]
	
	goal_hut.repair_completed.connect(_on_goal_hut_repaired)
	print("Level difficulty %s mission: %s" % [difficulty, str(mission)])
	
	if is_first:
		for i in players.size():
			players[i].global_position = world_start + _spawnOffset(i)
			players[i].velocity = Vector3.ZERO

		fog_movement_timer.autostart = true
		fog_damage_cooldown_timer.one_shot = true
		do_the_zeus.autostart = true
	else:
		teleportLatePlayers(world_start)

	reset_tools(world_start)
	reset_fog(world_start)
	
	if not is_first or not spawned_wolphies:
		spawn_wolphies(blobs, world_start, rng)
		spawned_wolphies = true


func _on_goal_hut_repaired(_hut: GoalHut) -> void:
	difficulty += 1
	start_level.call_deferred(false)
	
	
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
	# spawn wolphies according to difficulty
	var min_spawn_count = min(difficulty, blobs_size - 1)
	var max_spawn_count = min(2 * difficulty, blobs_size - 1)
	var chosen_blobs_count = rng.randi_range(min_spawn_count, max_spawn_count)
	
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
	
func spawnItem(itemData: Array):
	if players.is_empty():
		return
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
	

func teleportLatePlayers(world_start: Vector3) -> void:
	var slot: int = 0
	for player in players:
		var is_lagging: bool = player.global_position.z < world_start.z - laggingPlayerDistance
		if not is_lagging and player.global_position.z >= bounds_min_z:
			continue
		player.global_position = world_start + _spawnOffset(slot)
		player.velocity = Vector3.ZERO
		slot += 1


func update_bounds() -> void:
	var chunks: Array = levelGenerator.maps # oldest first
	if chunks.is_empty():
		return

	if bounds_body == null:
		bounds_body = StaticBody3D.new()
		bounds_body.name = "MapBounds"
		add_child(bounds_body)
		for wall_name in ["Left", "Right", "Back", "Front"]:
			var shape := CollisionShape3D.new()
			shape.name = wall_name
			shape.shape = BoxShape3D.new()
			bounds_body.add_child(shape)

	var oldest: Node3D = chunks.front()
	var newest: Node3D = chunks.back()
	var half_cell: Vector3 = newest.grid_map.cell_size / 2.0
	var corner_a: Vector3 = oldest.cell_to_world(Vector3i(0, 0, 0)) - half_cell
	var corner_b: Vector3 = newest.cell_to_world(Vector3i(newest.width - 1, 0, newest.length - 1)) + half_cell
	var min_x: float = minf(corner_a.x, corner_b.x)
	var max_x: float = maxf(corner_a.x, corner_b.x)
	var min_z: float = minf(corner_a.z, corner_b.z)
	var max_z: float = maxf(corner_a.z, corner_b.z)
	var mid_y: float = corner_a.y
	bounds_min_z = min_z

	var t: float = bounds_wall_thickness
	var h: float = bounds_wall_height
	var length_z: float = max_z - min_z + 2.0 * t
	var length_x: float = max_x - min_x + 2.0 * t
	var mid_x: float = (min_x + max_x) / 2.0
	var mid_z: float = (min_z + max_z) / 2.0
	_place_wall("Left", Vector3(min_x - t / 2.0, mid_y, mid_z), Vector3(t, h, length_z))
	_place_wall("Right", Vector3(max_x + t / 2.0, mid_y, mid_z), Vector3(t, h, length_z))
	_place_wall("Back", Vector3(mid_x, mid_y, min_z - t / 2.0), Vector3(length_x, h, t))
	_place_wall("Front", Vector3(mid_x, mid_y, max_z + t / 2.0), Vector3(length_x, h, t))


func _place_wall(wall_name: String, center: Vector3, size: Vector3) -> void:
	var wall: CollisionShape3D = bounds_body.get_node(wall_name)
	(wall.shape as BoxShape3D).size = size
	wall.global_position = center


func _spawnOffset(slot: int) -> Vector3:
	var side: float = -1.0 if slot % 2 == 0 else 1.0
	var distance: float = 2.0 + floorf(slot / 2.0)
	return Vector3(-2, 0, side * distance)



func reset_tools(world_start: Vector3) -> void:
	for node in find_children("*", "RigidBody3D", true, false):
		if node is PickupItem and int(node.get_item_enum()) in LEVEL_TOOLS:
			var parent: Node = node.get_parent()
			var is_wrapper: bool = parent.scene_file_path == node.get_item_scene().resource_path
			(parent if is_wrapper else node).queue_free()

	for player in players:
		var inventory: Array = player.inventory_array
		for i in range(inventory.size() - 1, -1, -1):
			if int(inventory[i].x) in LEVEL_TOOLS:
				inventory.remove_at(i)
		if int(player.active_hand) in LEVEL_TOOLS:
			player.active_hand = ItemEnums.ITEMS.EMPTY

	_spawn_item_at(AXE_SCENE, world_start + AXE_OFFSET, PI/2)
	_spawn_item_at(PICKAXE_SCENE, world_start + PICKAXE_OFFSET, PI/2)


func _spawn_item_at(scene: PackedScene, pos: Vector3, y_rotation: float = 0.0) -> void:
	var item: Node3D = scene.instantiate()
	levelGenerator.add_child(item)
	item.global_position = pos + Vector3.UP * 0.6
	item.rotation.y = y_rotation


func reset_fog(world_start: Vector3) -> void:
	var spawn_point: Vector3 = world_start + Vector3(2, 0, -2)
	the_fog.global_position = spawn_point - Vector3(fog_spawnOffset_x, 0, fog_spawnOffset_z)
	place_lightning()


func place_lightning() -> void:
	var fog_position = the_fog.global_position;
	var lightning_z = fog_position.z + lightning_offset_z
	
	# lightning can strike the whole depth of the map
	var lightning_x: float = randf_range(0, 29)
	
	lightning_origin.global_position = Vector3(lightning_x, lightning_origin.global_position.y, lightning_z)
	lightning_target.global_position = Vector3(lightning_x, lightning_target.global_position.y, lightning_z)
	lightning_sfx.play()

func _on_fog_movement_timer_timeout() -> void:
	the_fog.global_position.z += fog_movement_speed
	
	
func _esKrachtSwitchCaseIdToSceneIsShiachAberKeineZeit(itemId) -> PackedScene:
	var id = int(itemId)
	match id:
		ItemEnums.ITEMS.HAMMER:  return preload("res://scenes/Items/Plank.tscn")
		ItemEnums.ITEMS.AXE:  return preload("res://scenes/Items/Axe.tscn")
		ItemEnums.ITEMS.PICKAXE:  return preload("res://scenes/Items/Pickaxe.tscn")
		ItemEnums.ITEMS.FISHING_POLE:  return preload("res://scenes/Items/FishingPole.tscn")
		ItemEnums.ITEMS.WEAPON_WOOD:  return preload("res://scenes/Items/WeaponWood.tscn")
		ItemEnums.ITEMS.WEAPON_IRON:  return preload("res://scenes/Items/WeaponIron.tscn")
		ItemEnums.ITEMS.TORCH:  return preload("res://scenes/Items/Torch.tscn")
		ItemEnums.ITEMS.BRIDGE:  return preload("res://scenes/Items/Bridge.tscn")
		ItemEnums.ITEMS.REVIVE: return preload("res://scenes/Items/Revive.tscn")
		ItemEnums.ITEMS.HEAL: return preload("res://scenes/Items/Heal.tscn")
		ItemEnums.ITEMS.HASTE:  return preload("res://scenes/Items/Haste.tscn")
		_: return preload("res://scenes/Items/Plank.tscn")



func _on_do_the_zeus_timeout() -> void:
	place_lightning()
