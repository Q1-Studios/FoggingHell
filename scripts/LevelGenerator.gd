extends Node3D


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
	
	var mission: Array = $MissionGenerator.generateMission(seed, difficulty)
	
