extends CharacterBody3D

signal healthChanged

@export_category("Player Properties")
@export var move_speed : float = 3.0
@export var jump_velocity : float = 1.0
@export var double_jump_velocity : float = 0
@export var follow_lerp_factor : float = 25.0
@export var jump_limit : int = 2

@export_group("Game Juice")
@export var jumpStretchSize := Vector3(0.8, 0.8, 0.8)

@export_group("Grab System")
@export var hide_held_objects := true

@onready var char = $"."
@onready var bag = $"../../InGameUI/Game_Controls/invBtn"
@onready var jump = $"../../InGameUI/Game_Controls/jumpBtn"
@onready var model = $"."
@onready var animation = $AnimationPlayer
@onready var spring_arm = %Gimbal
@onready var particle_trail = $ParticleTrail
@onready var footsteps = $Footsteps
@onready var camera = $Gimbal/Camera3D
@onready var grab = $"../../InGameUI/Level3_Controls/grabBtn"
@onready var drop = $"../../InGameUI/Level3_Controls/dropBtn"
@onready var heart_container = get_node_or_null("%heartContainer")
@onready var grab_area = $GrabArea

@export var throwForce = 7.6
@export var followSpeed = 7.0
@export var followDistance = 2.0
@export var maxDistanceFromCamera = 4.0
@export var dropBelowPlayer = false
@export var groundRay: RayCast3D

var heldObject: RigidBody3D
var held_object_original_visibility: bool
var held_object_original_freeze_mode: int
var held_object_original_collision_layer: int
var held_object_original_collision_mask: int
var grabbable_objects: Array[RigidBody3D] = []
var closest_grabbable_object: RigidBody3D = null

# FIXED: Remove duplicate health system, let GameSaveManager handle it
@export var maxHealth = 5
@onready var currentHealth: int = maxHealth

var is_grounded = false
var can_double_jump = false
var click_count = 0
var double_click_time = 0.3
var time_since_last_click = 0.0
var jump_button_pressed_last_frame = false
var is_running = false
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity") * 2.5

var slipback_timer := 0.0
var slipback_vector := Vector3.ZERO
@export var slipback_force := 4.5
@export var slipback_duration := 0.4

var is_invincible = false
@export var hit_cooldown_duration := 1.0
var is_dying = false
var is_recovering = false

# REMOVED: Duplicate health save system - GameSaveManager handles this now

func _ready():
	add_to_group("Player")
	grab.pressed.connect(_on_grab_pressed)
	drop.pressed.connect(_on_drop_pressed)
	
	if grab_area:
		grab_area.body_entered.connect(_on_grab_area_body_entered)
		grab_area.body_exited.connect(_on_grab_area_body_exited)
	
	if grab:
		grab.visible = false
	if drop:
		drop.visible = false
	
	# REMOVED: Local health loading - Main.gd handles this now
	# The Main.gd script will set our health values and connect signals

func _on_health_changed(new_health: int):
	if heart_container and heart_container.has_method("updateHearts"):
		heart_container.updateHearts(new_health)

func _physics_process(delta):
	if is_dying:
		return

	if slipback_timer > 0:
		slipback_timer -= delta
		velocity.x = slipback_vector.x
		velocity.z = slipback_vector.z
		move_and_slide()
		return

	handleCollision()
	player_animations()
	update_closest_object()
	
	if not is_recovering:
		get_input(delta)
		handle_key_chest_proximity()

	var currently_running = is_moving()
	if currently_running != is_running:
		is_running = currently_running

	spring_arm.position = lerp(spring_arm.position, position, delta * follow_lerp_factor)

	if is_moving():
		var movement_direction = Vector3(velocity.x, 0, velocity.z).normalized()
		if movement_direction.length() > 0.1:
			var target_rotation = atan2(-movement_direction.x, -movement_direction.z)
			model.rotation.y = lerp_angle(model.rotation.y, target_rotation, delta * 12)

	is_grounded = is_on_floor()
	if is_grounded:
		can_double_jump = true

	time_since_last_click += delta

	if not is_recovering:
		var jump_pressed_this_frame = jump.is_pressed() and not jump_button_pressed_last_frame
		jump_button_pressed_last_frame = jump.is_pressed()

		if jump_pressed_this_frame:
			if time_since_last_click <= double_click_time:
				click_count += 1
			else:
				click_count = 1

			time_since_last_click = 0.0

			if click_count == 1 and is_on_floor():
				perform_jump()

		if time_since_last_click > double_click_time:
			click_count = 0

	if not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()

func _process(_delta):
	if heldObject and is_instance_valid(heldObject):
		var targetPos = char.global_transform.origin + (char.global_basis * Vector3(0, 2, -1.5))
		heldObject.global_position = targetPos

func get_input(_delta):
	var move_direction := Vector3.ZERO
	move_direction.x = Input.get_axis("move_left", "move_right")
	move_direction.z = Input.get_axis("move_up", "move_down")
	move_direction = move_direction.rotated(Vector3.UP, spring_arm.rotation.y).normalized()
	velocity = Vector3(move_direction.x * move_speed, velocity.y, move_direction.z * move_speed)

func handle_camera_input(delta):
	pass

func perform_jump():
	AudioManager.jump_sfx.play()
	AudioManager.jump_sfx.pitch_scale = 1.12
	jumpTween()
	animation.play("Jump_Full_Long", -0.8, -0.7)
	velocity.y = jump_velocity

func jumpTween():
	var tween = get_tree().create_tween()
	tween.tween_property(self, "scale", jumpStretchSize, 0.1)
	tween.tween_property(self, "scale", Vector3(1, 1, 1), 0.1)

func is_moving():
	return abs(velocity.z) > 0 or abs(velocity.x) > 0

func player_animations():
	if is_recovering:
		return
		
	particle_trail.emitting = false
	footsteps.stream_paused = true

	if is_on_floor():
		if is_moving():
			animation.play("Running_B", 0.0)
			particle_trail.emitting = true
			footsteps.stream_paused = false
		else:
			animation.play("Idle", 0.5)

func _on_grab_area_body_entered(body: Node3D):
	if body is RigidBody3D and (is_answer_object(body.name) or is_key_object(body.name)):
		if body not in grabbable_objects:
			grabbable_objects.append(body)

func _on_grab_area_body_exited(body: Node3D):
	if body in grabbable_objects:
		grabbable_objects.erase(body)

func is_answer_object(object_name: String) -> bool:
	return (
		# Set1 choices
		object_name.begins_with("set1_choices_c1") or
		object_name.begins_with("set1_choices_1w1") or
		object_name.begins_with("set1_choices_2w1") or
		object_name.begins_with("set1_choices_c2") or
		object_name.begins_with("set1_choices_1w2") or
		object_name.begins_with("set1_choices_2w2") or
		object_name.begins_with("set1_choices_c3") or
		object_name.begins_with("set1_choices_1w3") or
		object_name.begins_with("set1_choices_2w3") or
		object_name.begins_with("set1_choices_c4") or
		object_name.begins_with("set1_choices_1w4") or
		object_name.begins_with("set1_choices_2w4") or
		object_name.begins_with("set1_choices_c5") or
		object_name.begins_with("set1_choices_1w5") or
		object_name.begins_with("set1_choices_2w5") or
		object_name.begins_with("set1_choices_c6") or
		object_name.begins_with("set1_choices_1w6") or
		object_name.begins_with("set1_choices_2w6") or
		object_name.begins_with("set1_choices_c7") or
		object_name.begins_with("set1_choices_1w7") or
		object_name.begins_with("set1_choices_2w7") or
		object_name.begins_with("set1_choices_c8") or
		object_name.begins_with("set1_choices_1w8") or
		object_name.begins_with("set1_choices_2w8") or
		object_name.begins_with("set1_choices_c9") or
		object_name.begins_with("set1_choices_1w9") or
		object_name.begins_with("set1_choices_2w9") or
		object_name.begins_with("set1_choices_c10") or
		object_name.begins_with("set1_choices_1w10") or
		object_name.begins_with("set1_choices_2w10") or

		# Set2 choices
		object_name.begins_with("set2_choices_c1") or
		object_name.begins_with("set2_choices_1w1") or
		object_name.begins_with("set2_choices_2w1") or
		object_name.begins_with("set2_choices_c2") or
		object_name.begins_with("set2_choices_1w2") or
		object_name.begins_with("set2_choices_2w2") or
		object_name.begins_with("set2_choices_c3") or
		object_name.begins_with("set2_choices_1w3") or
		object_name.begins_with("set2_choices_2w3") or
		object_name.begins_with("set2_choices_c4") or
		object_name.begins_with("set2_choices_1w4") or
		object_name.begins_with("set2_choices_2w4") or
		object_name.begins_with("set2_choices_c5") or
		object_name.begins_with("set2_choices_1w5") or
		object_name.begins_with("set2_choices_2w5") or
		object_name.begins_with("set2_choices_c6") or
		object_name.begins_with("set2_choices_1w6") or
		object_name.begins_with("set2_choices_2w6") or
		object_name.begins_with("set2_choices_c7") or
		object_name.begins_with("set2_choices_1w7") or
		object_name.begins_with("set2_choices_2w7") or
		object_name.begins_with("set2_choices_c8") or
		object_name.begins_with("set2_choices_1w8") or
		object_name.begins_with("set2_choices_2w8") or
		object_name.begins_with("set2_choices_c9") or
		object_name.begins_with("set2_choices_1w9") or
		object_name.begins_with("set2_choices_2w9") or
		object_name.begins_with("set2_choices_c10") or
		object_name.begins_with("set2_choices_1w10") or
		object_name.begins_with("set2_choices_2w10")
	)


func is_key_object(object_name: String) -> bool:
	# Check Set1 keys
	for i in range(1, 21):
		if object_name == "set1_choices_key" + str(i):
			return true
	
	# Check Set2 keys
	for i in range(1, 21):
		if object_name == "set2_choices_key" + str(i):
			return true
	
	return false

func get_closest_grabbable_object() -> RigidBody3D:
	if grabbable_objects.is_empty():
		return null
	
	var closest_object: RigidBody3D = null
	var closest_distance: float = INF
	
	for i in range(grabbable_objects.size() - 1, -1, -1):
		if not is_instance_valid(grabbable_objects[i]):
			grabbable_objects.remove_at(i)
	
	for obj in grabbable_objects:
		var distance = global_position.distance_to(obj.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest_object = obj
	
	return closest_object

func _on_grab_pressed():
	if is_recovering:
		return
		
	if heldObject != null:
		return
	
	if closest_grabbable_object:
		set_held_object(closest_grabbable_object)
		
		if grab:
			grab.visible = false
		if drop:
			drop.visible = true

func _on_drop_pressed():
	if is_recovering:
		return
		
	if heldObject != null:
		soft_drop_held_object()
		
		if drop:
			drop.visible = false
		update_button_visibility()

func set_held_object(body):
	if body is RigidBody3D and (is_answer_object(body.name) or is_key_object(body.name)):
		heldObject = body
		held_object_original_visibility = body.visible
		held_object_original_freeze_mode = body.freeze_mode
		held_object_original_collision_layer = body.collision_layer
		held_object_original_collision_mask = body.collision_mask
		
		body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		body.collision_layer = 0
		body.collision_mask = 0
		
		if hide_held_objects:
			body.visible = false

func drop_held_object():
	if heldObject != null:
		restore_object_visibility(heldObject)
		heldObject.freeze_mode = held_object_original_freeze_mode
		heldObject.collision_layer = held_object_original_collision_layer
		heldObject.collision_mask = held_object_original_collision_mask
		heldObject = null

func soft_drop_held_object():
	var obj = heldObject
	drop_held_object()
	if obj and is_instance_valid(obj):
		# ✅ Wait for physics
		await get_tree().process_frame
		
		# ✅ Reset velocities
		obj.linear_velocity = Vector3.ZERO
		obj.angular_velocity = Vector3.ZERO
		
		# ✅ Simply place the key in front of the player on the ground
		var drop_position = global_position + (-global_transform.basis.z * 1.2)
		drop_position.y = global_position.y  # Same height as player
		
		obj.global_position = drop_position
		
		# ✅ No impulse, just let gravity handle it
		await get_tree().process_frame

func throw_held_object():
	var obj = heldObject
	drop_held_object()
	if obj and is_instance_valid(obj):
		await get_tree().process_frame
		obj.apply_central_impulse(-char.global_transform.basis.z * throwForce * 10)


func restore_object_visibility(obj: RigidBody3D):
	if obj and is_instance_valid(obj):
		obj.visible = held_object_original_visibility

func update_closest_object():
	var new_closest = get_closest_grabbable_object()
	
	if new_closest != closest_grabbable_object:
		closest_grabbable_object = new_closest
	
	update_button_visibility()

func update_button_visibility():
	if heldObject != null:
		if grab:
			grab.visible = false
		if drop:
			drop.visible = true
	elif closest_grabbable_object:
		if grab:
			grab.visible = true
		if drop:
			drop.visible = false
	else:
		if grab:
			grab.visible = false
		if drop:
			drop.visible = false

func handle_key_chest_proximity():
	if heldObject and is_instance_valid(heldObject):
		for i in range(1, 21):
			if heldObject.name == "set1_choices_key" + str(i):
				var chest_label = get_node_or_null("%Set1_Label_Chest" + str(i))
				if chest_label and chest_label is TextureRect and not chest_label.visible:
					var chest = get_node_or_null("%Chest" + str(i))
					if chest:
						var distance_to_chest = global_position.distance_to(chest.global_position)
						if distance_to_chest <= 3.0:
							chest_label.visible = true
							return true
	return false

func handleCollision():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()

func _on_hurtbox_area_entered(area: Area3D) -> void:
	if area.name == "finishEmote":
		var anim_data = animation.get_animation("Cheer")
		if anim_data:
			anim_data.loop_mode = Animation.LOOP_LINEAR
			animation.play("Cheer")
	
	elif area.name == "hitbox" and not is_invincible and not is_dying:
		is_invincible = true
		currentHealth -= 1
		healthChanged.emit(currentHealth)

		if currentHealth <= 0:
			is_dying = true
			# FIXED: Use call_deferred to let the save system complete first
			call_deferred("trigger_game_restart")
		elif currentHealth > 0:
			is_recovering = true
			velocity = Vector3.ZERO
			
			var obstacle_position = area.get_parent().global_position
			apply_slipback(obstacle_position)
			
			animation.play("Lie_StandUp")
			await animation.animation_finished
			
			is_recovering = false
			
			await get_tree().create_timer(hit_cooldown_duration).timeout
			is_invincible = false

	# Stage 1 danger zones - spawn at SpawnPosition
	elif (area.name == "level1_dangerzone" or area.name == "level2_dangerzone" or area.name == "level3_dangerzone") and not is_invincible and not is_dying:
		is_invincible = true
		currentHealth -= 1
		healthChanged.emit(currentHealth)
		
		if currentHealth <= 0:
			is_dying = true
			# FIXED: Use call_deferred to let the save system complete first
			call_deferred("trigger_game_restart")
		elif currentHealth > 0:
			is_recovering = true
			velocity = Vector3.ZERO
			
			animation.play("Lie_StandUp")
			await animation.animation_finished
			
			is_recovering = false
			
			await get_tree().create_timer(hit_cooldown_duration).timeout
			is_invincible = false

	# Stage 2 danger zones - spawn at s2_spawns_level1
	elif (area.name == "s2_dangerzone_level1" or area.name == "s2_dangerzone_level2" or area.name == "s2_dangerzone_level3") and not is_invincible and not is_dying:
		is_invincible = true
		currentHealth -= 1
		healthChanged.emit(currentHealth)
		
		if currentHealth <= 0:
			is_dying = true
			# FIXED: Use call_deferred to let the save system complete first
			call_deferred("trigger_game_restart")
		elif currentHealth > 0:
			is_recovering = true
			velocity = Vector3.ZERO
			
			animation.play("Lie_StandUp")
			await animation.animation_finished
			
			is_recovering = false
			
			await get_tree().create_timer(hit_cooldown_duration).timeout
			is_invincible = false

	# Stage 3 danger zones - spawn at s3_spawns_level1
	elif (area.name == "s3_dangerzone_level1" or area.name == "s3_dangerzone_level2" or area.name == "s3_dangerzone_level3") and not is_invincible and not is_dying:
		is_invincible = true
		currentHealth -= 1
		healthChanged.emit(currentHealth)
		
		if currentHealth <= 0:
			is_dying = true
			# FIXED: Use call_deferred to let the save system complete first
			call_deferred("trigger_game_restart")
		elif currentHealth > 0:
			is_recovering = true
			velocity = Vector3.ZERO
			
			animation.play("Lie_StandUp")
			await animation.animation_finished
			
			is_recovering = false
			
			await get_tree().create_timer(hit_cooldown_duration).timeout
			is_invincible = false

# Add this new function to your player script:
func trigger_game_restart():
	var restart_button = get_tree().get_first_node_in_group("RespawnButton")
	if restart_button and restart_button.has_method("restart_game_complete"):
		restart_button.restart_game_complete()

func apply_slipback(from_position: Vector3):
	var push_dir = (global_position - from_position).normalized()
	push_dir.y = 0
	push_dir = push_dir.normalized()
	slipback_vector = push_dir * slipback_force
	slipback_timer = slipback_duration
