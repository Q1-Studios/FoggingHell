extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# [mission, start_pos, hut_pos, map.cell_to_world(start_pos), map.cell_to_world(hut_pos), blobs]
	var level =  $MapGeneration.generateLevel(3.0, 0)
	var mission: Array = level[0]
	var start_pos: Vector3 = level[1]
	var goal_pos: Vector3 = level[2]
	var world_start: Vector3 = level[3]
	var world_goal: Vector3 = level[4]
	var blobs: Array = level[5]
	
	$Players/Player.position = world_goal+Vector3(2, 0, 2)
	#$Players/Player2.position = world_start+Vector3(2, 0, -2)
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
