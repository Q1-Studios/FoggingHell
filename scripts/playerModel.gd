class_name PlayerModel extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var backpack: Node3D = $Backpack

const MOVEMENT_SPEED_MULTIPLIER: float = 3.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not animation_tree:
		push_error("PlayerModel: AnimationTreeStateMaschine not found")
		return
	animation_tree.active = true
	animation_tree["parameters/Idle2Walk/blend_amount"] = 0.0
	
func start_attacking() -> void:
	animation_tree["parameters/OneShot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	
func set_movement_speed(val: float) -> void:
	animation_tree["parameters/Idle2Walk/blend_amount"] = clamp(0, val, 1) * MOVEMENT_SPEED_MULTIPLIER
	
