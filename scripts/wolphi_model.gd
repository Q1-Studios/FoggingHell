class_name WolphiModel extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree

const MOVEMENT_BLEND_PARAMETER: String = "parameters/Idle2Walk2Run/blend_amount"
const ATTACK_REQUEST_PARAMETER: String = "parameters/Attack/request"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not animation_tree:
		push_error("WolphiModel: AnimationTreeStateMaschine not found")
		return
	animation_tree.active = true
	set_movement_speed(0.0)

func start_attacking() -> void:
	animation_tree[ATTACK_REQUEST_PARAMETER] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	
func stop_attacking() -> void:
	animation_tree[ATTACK_REQUEST_PARAMETER] = AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT
	
func set_movement_speed(val: float) -> void:
	animation_tree[MOVEMENT_BLEND_PARAMETER] = clamp(0, val * 2, 2) - 1
