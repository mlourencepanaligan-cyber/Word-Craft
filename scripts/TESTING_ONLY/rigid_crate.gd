extends RigidBody3D

class_name RigidCrate

# Rolling force settings
@export var roll_force: float = 300.0
@export var roll_radius: float = 3.0
@export var roll_torque: float = 50.0
@export var continuous_roll: bool = true
@export var detection_groups: Array[String] = ["player", "character", "enemy", "npc"]

# Internal components
var detection_area: Area3D
var collision_shape: CollisionShape3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	setup_detection_area()
	
# Setup the detection area for character collision
func setup_detection_area() -> void:
	# Create Area3D for detection
	detection_area = Area3D.new()
	detection_area.name = "DetectionArea"
	add_child(detection_area)
	
	# Create collision shape for the detection area
	collision_shape = CollisionShape3D.new()
	collision_shape.name = "DetectionShape"
	detection_area.add_child(collision_shape)
	
	# Create a sphere shape for detection
	var sphere_shape = SphereShape3D.new()
	sphere_shape.radius = roll_radius
	collision_shape.shape = sphere_shape
	
	# Connect signals
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	
	# Set collision layers/masks as needed
	detection_area.collision_layer = 0  # Don't collide with anything
	detection_area.collision_mask = 1   # Detect bodies on layer 1

# Called when a body enters the detection area
func _on_body_entered(body: Node3D) -> void:
	if is_character(body):
		print("Character/Enemy entered: ", body.name)
		if not continuous_roll:
			roll_nearby_rigids(body.global_position, body)

# Called when a body exits the detection area
func _on_body_exited(body: Node3D) -> void:
	# Optional: Add any cleanup or additional effects here
	pass

# Check if the body is a character/enemy we want to detect
func is_character(body: Node3D) -> bool:
	# Check if body is in any of the detection groups
	for group in detection_groups:
		if body.is_in_group(group):
			return true
	
	# Alternative: check by class name or node name patterns
	var name_lower = body.name.to_lower()
	if (name_lower.contains("player") or 
		name_lower.contains("character") or 
		name_lower.contains("enemy") or
		name_lower.contains("npc") or
		name_lower.contains("mob")):
		return true
	
	# Check by common character controller types
	if (body is CharacterBody3D or 
		body is RigidBody3D and body.has_method("get_velocity")):
		return true
		
	return false

# Roll all nearby rigid bodies based on character movement
func roll_nearby_rigids(character_position: Vector3, character_body: Node3D = null) -> void:
	var space_state = get_world_3d().direct_space_state
	
	# Get character velocity using multiple methods
	var character_velocity = Vector3.ZERO
	if character_body:
		# Try different ways to get velocity
		if character_body.has_method("get_velocity"):
			character_velocity = character_body.get_velocity()
		elif "velocity" in character_body:
			character_velocity = character_body.velocity
		elif character_body is RigidBody3D:
			character_velocity = character_body.linear_velocity
		elif character_body is CharacterBody3D:
			character_velocity = character_body.velocity
	
	# Get all RigidBody3D nodes to roll
	var rigid_bodies = get_tree().get_nodes_in_group("pushable_rigids")
	
	# If no specific group is set, find all RigidBody3D nodes
	if rigid_bodies.is_empty():
		rigid_bodies = find_all_rigid_bodies()
	
	for rigid in rigid_bodies:
		if rigid == self or rigid == character_body:  # Don't roll self or the character
			continue
			
		if rigid is RigidBody3D:
			var distance = character_position.distance_to(rigid.global_position)
			
			# Only roll if within radius
			if distance <= roll_radius and distance > 0:
				apply_rolling_force(rigid, character_position, character_velocity, distance)

# Find all RigidBody3D nodes in the scene
func find_all_rigid_bodies() -> Array:
	var rigids = []
	var root = get_tree().current_scene
	
	if root:
		_collect_rigid_bodies(root, rigids)
	
	return rigids

# Recursively collect all RigidBody3D nodes
func _collect_rigid_bodies(node: Node, rigids: Array) -> void:
	if node is RigidBody3D:
		rigids.append(node)
	
	for child in node.get_children():
		_collect_rigid_bodies(child, rigids)

# Apply rolling force to a rigid body
func apply_rolling_force(rigid: RigidBody3D, character_pos: Vector3, character_velocity: Vector3, distance: float) -> void:
	# Calculate direction from character to rigid body
	var push_direction = (rigid.global_position - character_pos).normalized()
	
	# Use character's movement direction for more realistic rolling
	var movement_direction = character_velocity.normalized()
	if movement_direction.length() < 0.1:  # If character is not moving much
		movement_direction = push_direction  # Fall back to radial push
	
	# Calculate force strength based on distance (closer = stronger effect)
	var force_multiplier = (roll_radius - distance) / roll_radius
	var final_force = roll_force * force_multiplier
	
	# Apply linear force in the direction of character movement
	var force_vector = movement_direction * final_force
	force_vector.y = max(force_vector.y, 0)  # Prevent downward force
	
	rigid.apply_central_impulse(force_vector)
	
	# Apply torque for rolling effect
	# Calculate torque perpendicular to both movement direction and up vector
	var roll_axis = movement_direction.cross(Vector3.UP).normalized()
	if roll_axis.length() < 0.1:  # Handle edge case when moving straight up/down
		roll_axis = Vector3.RIGHT if abs(movement_direction.x) < 0.5 else Vector3.FORWARD
	
	var torque_strength = roll_torque * force_multiplier
	var torque_vector = roll_axis * torque_strength
	
	# Apply torque for rolling
	rigid.apply_torque_impulse(torque_vector)
	
	# Optional: Add slight random variation for more natural movement
	var random_torque = Vector3(
		randf_range(-0.5, 0.5),
		randf_range(-0.2, 0.2), 
		randf_range(-0.5, 0.5)
	) * torque_strength * 0.3
	
	rigid.apply_torque_impulse(random_torque)

# Continuously roll rigids while any character/enemy is in area
func roll_rigids_continuously() -> void:
	var bodies_in_area = detection_area.get_overlapping_bodies()
	var all_characters = []
	
	# Collect all characters/enemies in the area
	for body in bodies_in_area:
		if is_character(body):
			all_characters.append(body)
	
	# Apply rolling effect from each character/enemy
	for character in all_characters:
		roll_nearby_rigids(character.global_position, character)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# Continuous rolling while character is in the area
	if continuous_roll:
		roll_rigids_continuously()
	pass

# Optional: Visual debug drawing
func _draw_debug_info() -> void:
	if Engine.is_editor_hint():
		# Draw debug sphere in editor
		pass
