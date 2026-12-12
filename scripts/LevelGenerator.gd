extends Node3D

var berryThreshhold = 1
var torchThreshhold = 3
var fishThreshhold = 4
var ironThreshhold = 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func generateLevel(difficulty: float, seed: int = 0) :
	var level: Array = $MapGenerator.new_level(difficulty, seed)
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
		irongoal = 0	
		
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
	
	return [mission, start_pos, hut_pos]
	
