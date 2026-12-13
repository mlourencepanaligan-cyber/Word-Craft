extends CharacterBody3D

var current_target: CharacterBody3D = null
const SPEED = 5.0
const PATROL_SPEED = 2.0
const PATROL_SIZE = 50.0

@onready var animation_player = $AnimationPlayer

var patrol_progress = 0.0
var patrol_center: Vector3
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

var is_dead = false
var player_caught = false
var attack_timer: Timer

# Patrol & chase states
var should_patrol := false
var force_chase_active := false

func _ready():
	patrol_center = global_position
	add_to_group("enemies")
	
	attack_timer = Timer.new()
	add_child(attack_timer)
	attack_timer.wait_time = 3.0
	attack_timer.one_shot = true
	attack_timer.timeout.connect(_on_attack_timer_timeout)

# --- Force chase control ---
func force_chase(should_chase: bool):
	force_chase_active = should_chase

func set_chase_target(new_target: CharacterBody3D):
	if new_target and new_target.is_in_group("Player"):
		current_target = new_target

# --- Determine chase behavior ---
func should_chase_player() -> bool:
	if not current_target or is_dead or player_caught:
		return false
	return force_chase_active

# --- Death handling ---
func die():
	if is_dead:
		return
	is_dead = true
	velocity = Vector3.ZERO

	if animation_player and animation_player.has_animation("Death_C_Skeletons"):
		animation_player.play("Death_C_Skeletons")
		await animation_player.animation_finished
		set_collision_layer_value(1, false)
	else:
		set_collision_layer_value(1, false)

# --- Patrol movement ---
func patrol_movement(delta):
	if is_dead or player_caught:
		return
		
	patrol_progress += delta * 0.25
	var half_size = PATROL_SIZE / 2.0
	var target_position = Vector3()

	var segment = int(patrol_progress) % 4
	var segment_progress = smoothstep(0.0, 1.0, patrol_progress - int(patrol_progress))
	
	match segment:
		0:
			target_position = patrol_center + Vector3(segment_progress * half_size, 0, 0)
		1:
			target_position = patrol_center + Vector3(half_size - (segment_progress * half_size), 0, -segment_progress * half_size)
		2:
			target_position = patrol_center + Vector3(-segment_progress * half_size, 0, -half_size + segment_progress * half_size)
		3:
			target_position = patrol_center + Vector3(-half_size + segment_progress * half_size, 0, segment_progress * half_size)

	var direction = (target_position - global_position).normalized()
	direction.y = 0
	
	if direction.length() > 0:
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 3.0)
	
	velocity.x = direction.x * PATROL_SPEED
	velocity.z = direction.z * PATROL_SPEED
	
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	move_and_slide()
	if animation_player and animation_player.current_animation != "Running_B":
		animation_player.play("Running_B")

# --- Physics ---
func _physics_process(delta):
	if is_dead or player_caught:
		return
	
	if should_chase_player():
		_chase_target(delta)
	elif should_patrol:
		patrol_movement(delta)

# --- Chase the current target ---
func _chase_target(delta):
	if not current_target:
		return
	
	var direction = (current_target.global_position - global_position).normalized()
	direction.y = 0
	
	if direction.length() > 0:
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.0)
	
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	
	if not is_on_floor():
		velocity.y -= gravity * delta
	
	move_and_slide()
	
	if velocity.length() > 0 and animation_player:
		if animation_player.current_animation != "Running_B":
			animation_player.play("Running_B")

# --- Combat ---
func _on_hitbox_body_entered(body: CharacterBody3D) -> void:
	if player_caught or is_dead:
		return
		
	if body.is_in_group("Player"):
		current_target = body
		player_caught = true
		attack_timer.start()
		
		if body.has_method("set_can_move"):
			body.set_can_move(false)
		elif body.has_method("disable_movement"):
			body.disable_movement()
		elif "can_move" in body:
			body.can_move = false
		
		velocity = Vector3.ZERO

func _on_attack_timer_timeout():
	if not player_caught or not current_target:
		return
		
	animation_player.play("1H_Melee_Attack_Jump_Chop")
	await animation_player.animation_finished

	if current_target.has_node("AnimationPlayer"):
		var anim = current_target.get_node("AnimationPlayer")
		if anim.has_animation("Death_A"):
			anim.play("Death_A")
			await anim.animation_finished
	
	# Respawn logic (optional)
	var spawn_point = get_tree().get_first_node_in_group("Level3_Spawn")
	if spawn_point:
		current_target.global_position = spawn_point.global_position
	
	if current_target.has_method("set_can_move"):
		current_target.set_can_move(true)
	elif current_target.has_method("enable_movement"):
		current_target.enable_movement()
	elif "can_move" in current_target:
		current_target.can_move = true
	
	player_caught = false
