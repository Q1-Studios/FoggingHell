extends Node3D
class_name Map

@export_category("Fog")
@export var fog_spawn_offset_z = 20.0
@export var fog_spawn_offset_x = 30.0
@export var fog_movement_speed: float = 0.5
@export var fog_damage: float = 30.0
@export var fog_damage_range: float = 10.0

@onready var the_fog: Node3D = $FogTest
@onready var fog_movement_timer: Timer = $FogMovementTimer
@onready var fog_damage_cooldown_timer: Timer = $FogDamageCooldown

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
	
	$Players/Player.position = world_start + Vector3(2, 0, 2)
	the_fog.global_position = $Players/Player.position - Vector3(fog_spawn_offset_x, 0, fog_spawn_offset_z)
	#$Players/Player2.position = world_start+Vector3(2, 0, -2)
	fog_movement_timer.autostart = true
	fog_damage_cooldown_timer.one_shot = true
	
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

func _on_fog_movement_timer_timeout() -> void:
	the_fog.global_position.z += fog_movement_speed
