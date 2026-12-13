extends Node3D

# ---------- KEY CHOICES ----------
@onready var set1_choices_keys := []
@onready var set2_choices_keys := []

var current_active_set = 1

func _ready() -> void:
	add_to_group("KeyLabelManager")
	
	# Build the key arrays
	for i in range(1, 21):
		var key1 = get_node_or_null("%set1_choices_key" + str(i))
		if key1:
			set1_choices_keys.append(key1)
		
		var key2 = get_node_or_null("%set2_choices_key" + str(i))
		if key2:
			set2_choices_keys.append(key2)
	
	if get_tree().get_nodes_in_group("Player").is_empty():
		push_warning("⚠ No players found in 'Player' group!")
	
	# Load current set
	current_active_set = GameSaveManager.load_current_set()
	if current_active_set == 0 or current_active_set == null:
		current_active_set = 1
	
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	# Enable the correct set on startup
	if current_active_set == 1:
		enable_set1_keys()
	else:
		enable_set2_keys()


func _process(delta: float) -> void:
	var players = get_tree().get_nodes_in_group("Player")
	
	# Reset all panels and labels first
	reset_all_panels_and_labels()
	
	# Check each player for held objects
	for player in players:
		if player and is_instance_valid(player):
			if player.heldObject and is_instance_valid(player.heldObject):
				var key_data = get_key_data(player.heldObject.name)
				if key_data.number > 0:
					show_panels_for_key(key_data.number)
					show_label_for_key(key_data.set, key_data.number)
					break  # Only process first player holding a key


func get_key_data(object_name: String) -> Dictionary:
	# Returns {set: 1 or 2, number: key number}
	# Check Set1 keys
	for i in range(1, 21):
		if object_name == "set1_choices_key" + str(i):
			return {"set": 1, "number": i}
	
	# Check Set2 keys
	for i in range(1, 21):
		if object_name == "set2_choices_key" + str(i):
			return {"set": 2, "number": i}
	
	return {"set": 0, "number": 0}


func reset_all_panels_and_labels() -> void:
	var synonyms_panel = get_node_or_null("%SynonymPanel")
	var antonyms_panel = get_node_or_null("%AntonymPanel")
	
	# Hide all panels
	if synonyms_panel:
		synonyms_panel.visible = false
	if antonyms_panel:
		antonyms_panel.visible = false
	
	# Hide all Set1 key labels
	for i in range(1, 21):
		var key_label = get_node_or_null("%Set1_Label_Key" + str(i))
		if key_label and key_label is TextureRect:
			key_label.visible = false
	
	# Hide all Set2 key labels
	for i in range(1, 21):
		var key_label = get_node_or_null("%Set2_Label_Key" + str(i))
		if key_label and key_label is TextureRect:
			key_label.visible = false


func show_panels_for_key(key_number: int) -> void:
	var synonyms_panel = get_node_or_null("%SynonymPanel")
	var antonyms_panel = get_node_or_null("%AntonymPanel")
	
	# Show appropriate panel based on key number
	if (key_number >= 1 and key_number <= 8) or (key_number >= 19 and key_number <= 20):
		# Keys 1-8 and 19-20: Show Synonyms panel
		if synonyms_panel:
			synonyms_panel.visible = true
	elif key_number >= 9 and key_number <= 18:
		# Keys 9-18: Show Antonyms panel
		if antonyms_panel:
			antonyms_panel.visible = true


func show_label_for_key(set_number: int, key_number: int) -> void:
	var label_prefix = "Set1_Label_Key" if set_number == 1 else "Set2_Label_Key"
	var key_label = get_node_or_null("%" + label_prefix + str(key_number))
	
	if key_label and key_label is TextureRect:
		key_label.visible = true


# ===== CYCLE SWITCH FUNCTIONS =====
func cycle_sets() -> void:
	if current_active_set == 1:
		current_active_set = 2
		enable_set2_keys()
	else:
		current_active_set = 1
		enable_set1_keys()
	
	print("🔑 KeyLabelManager cycled to Set %d" % current_active_set)


func get_current_active_set() -> int:
	return current_active_set


# 🆕 NEW: Show specific set
func show_set(set_number: int) -> void:
	if set_number == 1:
		enable_set1_keys()
	else:
		enable_set2_keys()


# 🆕 NEW: Hide specific set
func hide_set(set_number: int) -> void:
	if set_number == 1:
		for key in set1_choices_keys:
			call_deferred("_deferred_enable_rigidbody", key, false)
	else:
		for key in set2_choices_keys:
			call_deferred("_deferred_enable_rigidbody", key, false)


func enable_set1_keys() -> void:
	for key in set1_choices_keys:
		call_deferred("_deferred_enable_rigidbody", key, true)
	for key in set2_choices_keys:
		call_deferred("_deferred_enable_rigidbody", key, false)
	
	current_active_set = 1


func enable_set2_keys() -> void:
	for key in set1_choices_keys:
		call_deferred("_deferred_enable_rigidbody", key, false)
	for key in set2_choices_keys:
		call_deferred("_deferred_enable_rigidbody", key, true)
	
	current_active_set = 2


# ---------- HELPERS ----------
func _deferred_enable_rigidbody(node: RigidBody3D, enabled: bool) -> void:
	if node == null: return
	
	for shape in node.get_children():
		if shape is CollisionShape3D:
			shape.disabled = not enabled
	
	await get_tree().process_frame
	
	node.visible = enabled
	node.freeze = not enabled
	node.collision_layer = 1 if enabled else 0
	node.collision_mask = 1 if enabled else 0
	
	if enabled:
		node.sleeping = false
		var original_pos = node.global_position
		node.global_position += Vector3(0.001, 0, 0)
		await get_tree().physics_frame
		node.global_position = original_pos
