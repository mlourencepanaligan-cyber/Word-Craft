extends CharacterBody3D

signal healthChanged

@export_category("Player Properties")
@export var move_speed : float = 6.0
@export var jump_velocity : float = 8.0
@export var double_jump_velocity : float = 8.5
@export var follow_lerp_factor : float = 4.0
@export var jump_limit : int = 2

@export_group("Game Juice")
@export var jumpStretchSize := Vector3(0.8, 1.2, 0.8)

@export var inv: Inv

@onready var char = $Noah
@onready var bag = $"../Game_Controls/bagBtn"
@onready var jump = $"../Game_Controls/jumpBtn"
@onready var model = $Noah
@onready var animation = $AnimationPlayer
@onready var spring_arm = %Gimbal
@onready var particle_trail = $ParticleTrail
@onready var footsteps = $Footsteps
@onready var camera = $Gimbal/Camera3D
@onready var grab = $"../Game_Controls/grabBtn"

@export var throwForce = 7.6
@export var followSpeed = 5.0
@export var followDistance = 2.5
@export var maxDistanceFromCamera = 5.0
@export var dropBelowPlayer = false
@export var groundRay: RayCast3D
@onready var interactRay = $Gimbal/Camera3D/InteractRay

var heldObject: RigidBody3D
@export var maxHealth = 5
@onready var currentHealth: int = maxHealth

var is_grounded = false
var can_double_jump = false
var click_count = 0
var double_click_time = 0.3
var time_since_last_click = 0.0
var jump_button_pressed_last_frame = false
var is_running = false
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity") * 2.0

# Slipback variables
var slipback_timer := 0.0
var slipback_vector := Vector3.ZERO
@export var slipback_force := 15.0
@export var slipback_duration := 0.2

func _ready():
	add_to_group("Player")
	grab.pressed.connect(_on_grab_pressed)

func _physics_process(delta):
	# Apply slipback
	if slipback_timer > 0:
		slipback_timer -= delta
		velocity.x = slipback_vector.x
		velocity.z = slipback_vector.z
		move_and_slide()
		return

	handle_holding_object()
	handleCollision()

	player_animations()
	get_input(delta)

	var currently_running = is_moving()
	if currently_running != is_running:
		is_running = currently_running

	spring_arm.position = lerp(spring_arm.position, position, delta * follow_lerp_factor)

	if is_moving():
		var look_direction = Vector2(velocity.z, velocity.x)
		model.rotation.y = lerp_angle(model.rotation.y, look_direction.angle(), delta * 12)

	is_grounded = is_on_floor()
	if is_grounded:
		can_double_jump = true

	time_since_last_click += delta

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
		elif click_count == 2 and can_double_jump and not is_on_floor():
			perform_flip_jump()
			click_count = 0

	if time_since_last_click > double_click_time:
		click_count = 0

	if not is_on_floor():
		velocity.y -= gravity * delta

	move_and_slide()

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
	animation.play("Jump_Full_Long")
	velocity.y = jump_velocity

func perform_flip_jump():
	AudioManager.jump_sfx.play()
	AudioManager.jump_sfx.pitch_scale = 0.8
	animation.play("Flip", -1, 2)
	velocity.y = double_jump_velocity
	can_double_jump = false
	await animation.animation_finished
	animation.play("Jump_Full_Long", 0.5)

func jumpTween():
	var tween = get_tree().create_tween()
	tween.tween_property(self, "scale", jumpStretchSize, 0.1)
	tween.tween_property(self, "scale", Vector3(1, 1, 1), 0.1)

func is_moving():
	return abs(velocity.z) > 0 or abs(velocity.x) > 0

func collect(item):
	inv.insert(item)

func player_animations():
	particle_trail.emitting = false
	footsteps.stream_paused = true

	if is_on_floor():
		if is_moving():
			animation.play("Walking_A", 0.5)
			particle_trail.emitting = true
			footsteps.stream_paused = false
		else:
			animation.play("Idle", 0.5)

func _on_grab_pressed():
	if heldObject != null:
		drop_held_object()
	elif interactRay.is_colliding():
		set_held_object(interactRay.get_collider())

func _on_drop_pressed():
	if heldObject != null:
		throw_held_object()

func set_held_object(body):
	if body is RigidBody3D:
		heldObject = body

func drop_held_object():
	heldObject = null

func throw_held_object():
	var obj = heldObject
	drop_held_object()
	obj.apply_central_impulse(char.global_transform.basis.z * throwForce * 10)

func handle_holding_object():
	if heldObject != null:
		var targetPos = char.global_transform.origin + (char.global_basis * Vector3(-1, 1, 0))
		var objectPos = heldObject.global_transform.origin
		heldObject.linear_velocity = (targetPos - objectPos) * followSpeed

		if heldObject.global_position.distance_to(char.global_position) > maxDistanceFromCamera:
			drop_held_object()

		if dropBelowPlayer and groundRay.is_colliding():
			if groundRay.get_collider() == heldObject:
				drop_held_object()

func handleCollision():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		print_debug(collider.name)

func _on_hurtbox_area_entered(area: Area3D) -> void:
	if area.name == "hitbox":
		currentHealth -= 1
		if currentHealth < 0:
			currentHealth = maxHealth

		healthChanged.emit(currentHealth)

# Called by obstacle to push player back
func apply_slipback(from_position: Vector3):
	var push_dir = (global_position - from_position).normalized()
	slipback_vector = push_dir * slipback_force
	slipback_timer = slipback_duration
