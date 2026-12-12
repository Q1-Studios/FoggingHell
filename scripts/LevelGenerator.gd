extends Node3D

const MAP_SCENE: PackedScene = preload("res://scenes/mapGeneration.tscn")

@export var min_blob_size: int = 25 # for entity spawning

var level_count: int = 0

@export var overlap_rows: int = 8 
@export var maps_kept: int = 2 

var maps: Array[Node3D] = [] # oldest first

var berryThreshhold = 1
var torchThreshhold = 3
var fishThreshhold = 4
var ironThreshhold = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generateLevel(3.0, 0)
	generateLevel(30.0, 0)
	
func generateLevel(difficulty: float, seed: int = 0) :
	var map := _nextMap()
	var previous: Node3D = maps.back() if not maps.is_empty() else null
	var level: Array = map.new_level(difficulty, seed, previous, overlap_rows if previous else 0)
	if previous:
		previous.release_tail(overlap_rows) 
	maps.append(map)
	
	while maps.size() > maps_kept:
		maps.pop_front().queue_free()

	seed = level[0]
	var start_pos = level[1]
	var hut_pos = level[2]
	difficulty = level[3]
	
	var rng = RandomNumberGenerator.new()
	rng.seed = seed
	
	# assign befor check to ensure randomnumbergenerator state is consistent
	var irongoal = rng.randi_range(1, 2)
	if difficulty < ironThreshhold:
		irongoal = 0
	
	var berriegoal = rng.randi_range(int(difficulty), 2*int(difficulty))
	if difficulty < berryThreshhold:
		berriegoal = 0	
		
	var fishgoal = rng.randi_range(int(difficulty / 2), int(difficulty))
	if difficulty < fishThreshhold:
		fishgoal = 0
	
	var torchgoal = rng.randi_range(0, int(difficulty))
	if difficulty < torchThreshhold:
		torchgoal= 0
	
	
	var mission = [
		Vector2(InventoryEnums.ITEMS.HAMMER, 1),
		Vector2(InventoryEnums.ITEMS.WOOD, rng.randi_range(1, 3*int(difficulty))),
		Vector2(InventoryEnums.ITEMS.STONE, rng.randi_range(0, 3*int(difficulty))),
		Vector2(InventoryEnums.ITEMS.BERRY, berriegoal),
		Vector2(InventoryEnums.ITEMS.FISH, fishgoal),
		Vector2(InventoryEnums.ITEMS.TORCH, torchgoal),
		Vector2(InventoryEnums.ITEMS.IRON, irongoal),
	]
	
	# empty grass blobs in world space: [{ "tiles": [Vector3], "center": Vector3 }, ...]
	var blobs: Array = []
	for blob in map.find_empty_blobs(min_blob_size):
		blobs.append({
			"tiles": _toWorld(map, blob.tiles),
			"center": map.cell_to_world(blob.center),
		})

	return [mission, start_pos, hut_pos, map.cell_to_world(start_pos), map.cell_to_world(hut_pos), blobs]


func _toWorld(map: Node3D, cells: Array) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for c in cells:
		out.append(map.cell_to_world(c))
	return out


func _nextMap() -> Node3D:
	level_count += 1
	if maps.is_empty():
		var first: Node3D = $MapGenerator
		first.name = "Level%d" % level_count
		return first
	var map: Node3D = MAP_SCENE.instantiate()
	map.name = "Level%d" % level_count
	map.auto_generate = false
	add_child(map)
	if not maps.is_empty():
		var previous: Node3D = maps.back()
		var step: float = (previous.length - overlap_rows) * previous.grid_map.cell_size.z
		map.transform = previous.transform.translated_local(Vector3(0, 0, step))
	return map
	
