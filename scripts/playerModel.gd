class_name PlayerModel extends Node3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var backpack: Node3D = $Backpack
@onready var head: RigidBody3D = $Head
@export var playerHand:Node3D

const MOVEMENT_SPEED_MULTIPLIER: float = 3.0
const MOVEMENT_BLEND_PARAMETER: String = "parameters/Idle2Walk/blend_amount"
const ATTACK_REQUEST_PARAMETER: String = "parameters/OneShot/request"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not animation_tree:
		push_error("PlayerModel: AnimationTreeStateMaschine not found")
		return
	animation_tree.active = true
	set_movement_speed(0.0)
	
	# Add high gravity, so that on crumbeling, the pieces do not fly of
	for child in get_children():
		if not child is RigidBody3D:
			continue
		var pieces: RigidBody3D = child as RigidBody3D
		pieces.gravity_scale = 1.0
	
func start_attacking() -> void:
	animation_tree[ATTACK_REQUEST_PARAMETER] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	
func set_movement_speed(val: float) -> void:
	animation_tree[MOVEMENT_BLEND_PARAMETER] = clamp(0, val, 1) * MOVEMENT_SPEED_MULTIPLIER
	
func crumble_under_the_pressure() -> void:
	head.gravity_scale = 20.0
	animation_tree.active = false
	
func _on_head_picked_up() -> void:
	print("Player Header picked up")
	await get_tree().create_timer(0.1).timeout
	queue_free()
