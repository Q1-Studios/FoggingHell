extends Beast
class_name Wolphi

@export_category("Movement")
@export var PATROL_SPEED: float = 2.0
@export var CHASE_SPEED: float = 5.0
@export var ROTATION_SPEED: float = 8.0
@export var FLEEING_COOLDOWN_SEC: float = 3.0

@export_category("Attack")
@export var DAMAGE: float = 34.0
@export var ATTACK_RANGE: float = 2.0
@export var ATTACK_COOLDOWN_SEC: float = 0.75

@export_category("Health")
@export var BASE_HEALTH: float = 100.0

@onready var navgiation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var player_detection_cast: ShapeCast3D = $PlayerDetectionCast
@onready var attack_cooldown_timer: Timer = $AttackCooldown
@onready var fleeing_cooldown_timer: Timer = $FleeingCooldown
@onready var collision_cooldown_timer: Timer = $CollisionCooldown
@onready var wolphi_model: WolphiModel = $Wolf

@onready var growl_sfx: AudioStreamPlayer3D = $GrowlSFX
@onready var howl_sfx: AudioStreamPlayer3D = $HowlSFX

enum { PATROLLING, CHASING, ATTACKING, FLEEING }

var current_state = PATROLLING
var target_player: Player = null
var patrol_vector: Vector3
var health: float


func _ready() -> void:
	patrol_vector = get_initial_patrol_vector()
	health = BASE_HEALTH
	attack_cooldown_timer.one_shot = true
	attack_cooldown_timer.start(ATTACK_COOLDOWN_SEC)
	fleeing_cooldown_timer.one_shot = true
	
func get_initial_patrol_vector() -> Vector3:
	var num = randi() % 100
	if num < 25:
		return Vector3.FORWARD
	elif num < 50:
		return Vector3.RIGHT
	elif num < 75:
		return Vector3.BACK
	else:
		return Vector3.LEFT

func _physics_process(delta: float) -> void:
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	#check if player is in target	
	target_player = get_target_player()
		
	if velocity.x == 0.0 and velocity.z == 0.0:
		patrol_vector = get_initial_patrol_vector()
	
	match current_state:
		PATROLLING:
			patrol(delta)
		CHASING:
			chase_player(delta)
		ATTACKING:
			attack_player(delta)
		FLEEING:
			flee_from_player(delta)
	
	# set speed for animation
	var movement_direction = Vector2(velocity.x, velocity.z)
	var horizontal_velocity: float = movement_direction.length()
	wolphi_model.set_movement_speed(horizontal_velocity / CHASE_SPEED)

	
func patrol(delta: float) -> void:
	if is_target_player_visible():
		current_state = CHASING
	
	velocity = patrol_vector.normalized() * PATROL_SPEED
	rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), delta * ROTATION_SPEED)
	move_and_slide()
	
func chase_player(delta: float) -> void:
	if not target_player or not is_instance_valid(target_player) or not is_target_player_visible():
		print("Player lost! Switching to patrol mode")
		target_player = null
		current_state = PATROLLING
		return;	
	
	if is_target_player_within_attack_range():
		current_state = ATTACKING
	
	# Navigation
	navgiation_agent.target_position = target_player.global_position
	var next_nav_point = navgiation_agent.get_next_path_position()
	var chase_velocity = (next_nav_point - global_position).normalized() * CHASE_SPEED
	velocity = Vector3(chase_velocity.x, velocity.y, chase_velocity.z)
	
	# Rotation
	rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), delta * ROTATION_SPEED)
	move_and_slide()
	
func attack_player(_delta: float) -> void:
	if not is_target_player_within_attack_range() or target_player.is_downed():
		current_state = CHASING
		return
		
	if target_player.is_downed():
		current_state = PATROLLING
		return
	
	if not attack_cooldown_timer.is_stopped():
		return
	
	print("Attacking player for %s damage" % str(DAMAGE))
	wolphi_model.start_attacking()
	target_player.take_damage(DAMAGE)
	growl_sfx.play()
	attack_cooldown_timer.start(ATTACK_COOLDOWN_SEC)

func flee_from_player(delta: float) -> void:
	velocity = patrol_vector * CHASE_SPEED
	rotation.y = lerp_angle(rotation.y, atan2(-velocity.x, -velocity.z), delta * ROTATION_SPEED)
	move_and_slide()
		
func set_fleeing() -> void:
	current_state = FLEEING 
	howl_sfx.play()
	patrol_vector = Vector3(-velocity.x, 0, -velocity.z).normalized()
	fleeing_cooldown_timer.start(FLEEING_COOLDOWN_SEC)

func get_target_player() -> Player:
	if not is_inside_tree() or not is_instance_valid(player_detection_cast):
		return null
		
	if current_state == FLEEING:
		return null
	
	player_detection_cast.force_shapecast_update()
	if not player_detection_cast.is_colliding():
		return null;
	
	var potential_new_target: Player = null
	for i in range(player_detection_cast.get_collision_count()):
		var collider = player_detection_cast.get_collider(i)
		if not collider or not collider is Player:
			continue;
			
		var player: Player = collider as Player
		var equipped: PickupItem = null
		if player.inv != null:
			equipped = player.inv.currentlyEquipped()
		if equipped != null and equipped.type == InventoryEnums.ITEMS.TORCH:
			print("He has a TORCH, RUUUUUUN!")
			set_fleeing()
			return null
			
		if target_player == player and not target_player.is_downed():
			# targeted player still visible,  so keep chasing
			return target_player	
			
		if not player.is_downed():
			# collides with another player, so update targeted player
			potential_new_target = collider
		
	# if another player in sight, turn to him
	return potential_new_target

func is_target_player_visible() -> bool:
	if not target_player or not is_instance_valid(target_player) or target_player.is_downed():
		return false
	
	# spawn single ray cast to see if player is still visible
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(global_position, target_player.global_position)
	var result = space_state.intersect_ray(query)
	
	if not result:
		return false
		
	var collider = result["collider"]
	if not collider is Player:
		return false
		
	return true

func is_target_player_within_attack_range() -> bool:
	if not target_player or not is_instance_valid(target_player):
		return false
	
	var is_in_range: bool = global_position.distance_to(target_player.global_position) <= ATTACK_RANGE
	return is_in_range
	
func _on_collision_detection_area_body_entered(body: Node3D) -> void:
	if not collision_cooldown_timer.is_stopped():
		return
	
	if current_state == PATROLLING or current_state == FLEEING:
		if body is Player and not (body as Player).is_downed():
			return;
		patrol_vector = patrol_vector * -1
		collision_cooldown_timer.start()

func _on_fleeing_cooldown_timeout() -> void:
	current_state = PATROLLING
	patrol_vector = get_initial_patrol_vector()
