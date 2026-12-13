extends TouchScreenButton

# =============================
# 🔹 SET 1 ITEMS
# =============================
@onready var set1_items = [
	%set1_word_item1, %set1_word_item2, %set1_word_item3, %set1_word_item4, %set1_word_item5,
	%set1_word_item6, %set1_word_item7, %set1_word_item8, %set1_word_item9, %set1_word_item10,
	%set1_word_item11, %set1_word_item12, %set1_word_item13, %set1_word_item14, %set1_word_item15,
	%set1_word_item16, %set1_word_item17, %set1_word_item18, %set1_word_item19, %set1_word_item20
]

# =============================
# 🔹 SET 2 ITEMS
# =============================
@onready var set2_items = [
	%set2_word_item1, %set2_word_item2, %set2_word_item3, %set2_word_item4, %set2_word_item5,
	%set2_word_item6, %set2_word_item7, %set2_word_item8, %set2_word_item9, %set2_word_item10,
	%set2_word_item11, %set2_word_item12, %set2_word_item13, %set2_word_item14, %set2_word_item15,
	%set2_word_item16, %set2_word_item17, %set2_word_item18, %set2_word_item19, %set2_word_item20
]

# =============================
# 🔹 SET 1 AFFIX ITEMS
# =============================
@onready var set1_affix_items = [
	%set1_affix_item1, %set1_affix_item2, %set1_affix_item3, %set1_affix_item4, %set1_affix_item5,
	%set1_affix_item6, %set1_affix_item7, %set1_affix_item8, %set1_affix_item9, %set1_affix_item10,
	%set1_affix_item11, %set1_affix_item12, %set1_affix_item13, %set1_affix_item14, %set1_affix_item15,
	%set1_affix_item16, %set1_affix_item17, %set1_affix_item18, %set1_affix_item19, %set1_affix_item20
]

# =============================
# 🔹 SET 2 AFFIX ITEMS
# =============================
@onready var set2_affix_items = [
	%set2_affix_item1, %set2_affix_item2, %set2_affix_item3, %set2_affix_item4, %set2_affix_item5,
	%set2_affix_item6, %set2_affix_item7, %set2_affix_item8, %set2_affix_item9, %set2_affix_item10,
	%set2_affix_item11, %set2_affix_item12, %set2_affix_item13, %set2_affix_item14, %set2_affix_item15,
	%set2_affix_item16, %set2_affix_item17, %set2_affix_item18, %set2_affix_item19, %set2_affix_item20
]

# =============================
# 🔹 SET 1 KEY ITEMS
# =============================
@onready var set1_key_items = [
	%set1_key_item1, %set1_key_item2, %set1_key_item3, %set1_key_item4, %set1_key_item5,
	%set1_key_item6, %set1_key_item7, %set1_key_item8, %set1_key_item9, %set1_key_item10,
	%set1_key_item11, %set1_key_item12, %set1_key_item13, %set1_key_item14, %set1_key_item15,
	%set1_key_item16, %set1_key_item17, %set1_key_item18, %set1_key_item19, %set1_key_item20
]

# =============================
# 🔹 SET 2 KEY ITEMS
# =============================
@onready var set2_key_items = [
	%set2_key_item1, %set2_key_item2, %set2_key_item3, %set2_key_item4, %set2_key_item5,
	%set2_key_item6, %set2_key_item7, %set2_key_item8, %set2_key_item9, %set2_key_item10,
	%set2_key_item11, %set2_key_item12, %set2_key_item13, %set2_key_item14, %set2_key_item15,
	%set2_key_item16, %set2_key_item17, %set2_key_item18, %set2_key_item19, %set2_key_item20
]


# =============================
# 🔹 SPAWN MARKERS
# =============================
@onready var set1_spawns = [
	%set1_word_spawn1, %set1_word_spawn2, %set1_word_spawn3, %set1_word_spawn4, %set1_word_spawn5,
	%set1_word_spawn6, %set1_word_spawn7, %set1_word_spawn8, %set1_word_spawn9, %set1_word_spawn10,
	%set1_word_spawn11, %set1_word_spawn12, %set1_word_spawn13, %set1_word_spawn14, %set1_word_spawn15,
	%set1_word_spawn16, %set1_word_spawn17, %set1_word_spawn18, %set1_word_spawn19, %set1_word_spawn20
]

@onready var set2_spawns = [
	%set2_word_spawn1, %set2_word_spawn2, %set2_word_spawn3, %set2_word_spawn4, %set2_word_spawn5,
	%set2_word_spawn6, %set2_word_spawn7, %set2_word_spawn8, %set2_word_spawn9, %set2_word_spawn10,
	%set2_word_spawn11, %set2_word_spawn12, %set2_word_spawn13, %set2_word_spawn14, %set2_word_spawn15,
	%set2_word_spawn16, %set2_word_spawn17, %set2_word_spawn18, %set2_word_spawn19, %set2_word_spawn20
]

# =============================
# 🔹 AFFIX SPAWN MARKERS
# =============================
@onready var set1_affix_spawns = [
	%set1_affix_spawn1, %set1_affix_spawn2, %set1_affix_spawn3, %set1_affix_spawn4, %set1_affix_spawn5,
	%set1_affix_spawn6, %set1_affix_spawn7, %set1_affix_spawn8, %set1_affix_spawn9, %set1_affix_spawn10,
	%set1_affix_spawn11, %set1_affix_spawn12, %set1_affix_spawn13, %set1_affix_spawn14, %set1_affix_spawn15,
	%set1_affix_spawn16, %set1_affix_spawn17, %set1_affix_spawn18, %set1_affix_spawn19, %set1_affix_spawn20
]

@onready var set2_affix_spawns = [
	%set2_affix_spawn1, %set2_affix_spawn2, %set2_affix_spawn3, %set2_affix_spawn4, %set2_affix_spawn5,
	%set2_affix_spawn6, %set2_affix_spawn7, %set2_affix_spawn8, %set2_affix_spawn9, %set2_affix_spawn10,
	%set2_affix_spawn11, %set2_affix_spawn12, %set2_affix_spawn13, %set2_affix_spawn14, %set2_affix_spawn15,
	%set2_affix_spawn16, %set2_affix_spawn17, %set2_affix_spawn18, %set2_affix_spawn19, %set2_affix_spawn20
]

# =============================
# 🔹 KEY SPAWN MARKERS
# =============================
@onready var set1_key_spawns = [
	%set1_key_spawn1, %set1_key_spawn2, %set1_key_spawn3, %set1_key_spawn4, %set1_key_spawn5,
	%set1_key_spawn6, %set1_key_spawn7, %set1_key_spawn8, %set1_key_spawn9, %set1_key_spawn10,
	%set1_key_spawn11, %set1_key_spawn12, %set1_key_spawn13, %set1_key_spawn14, %set1_key_spawn15,
	%set1_key_spawn16, %set1_key_spawn17, %set1_key_spawn18, %set1_key_spawn19, %set1_key_spawn20
]

@onready var set2_key_spawns = [
	%set2_key_spawn1, %set2_key_spawn2, %set2_key_spawn3, %set2_key_spawn4, %set2_key_spawn5,
	%set2_key_spawn6, %set2_key_spawn7, %set2_key_spawn8, %set2_key_spawn9, %set2_key_spawn10,
	%set2_key_spawn11, %set2_key_spawn12, %set2_key_spawn13, %set2_key_spawn14, %set2_key_spawn15,
	%set2_key_spawn16, %set2_key_spawn17, %set2_key_spawn18, %set2_key_spawn19, %set2_key_spawn20
]

# =============================
# 🔹 SETTINGS
# =============================
@export var set_number := 1  # 1 = Set 1 Button, 2 = Set 2 Button
var current_active_set := 1   # tracks which set is currently active

# =============================
# 🔹 READY FUNCTION
# =============================
func _ready() -> void:
	add_to_group("SetSpawnButton")
	print("✅ SetSpawnButton added to group successfully!")
	current_active_set = 1  # Start with Set 1 active by default

# =============================
# 🔹 MAIN BUTTON PRESSED
# =============================
func _on_pressed() -> void:
	if set_number == 1:
		_spawn_set1()
	elif set_number == 2:
		_spawn_set2()
	else:
		push_warning("⚠ Invalid set number!")

# =============================
# 🔹 TOGGLE FUNCTION (for Restart)
# =============================
func toggle_sets() -> void:
	if current_active_set == 1:
		_spawn_set2()
		current_active_set = 2
	else:
		_spawn_set1()
		current_active_set = 1

# =============================
# 🔹 FORCE NEW SHUFFLE (for Restart)
# =============================
func force_new_shuffle() -> void:
	# Clear saved shuffle for current set
	GameSaveManager.clear_shuffle_data(current_active_set)
	
	# Respawn with new random positions
	if current_active_set == 1:
		_random_spawn_items(set1_items, set1_spawns)
		_random_spawn_items(set1_affix_items, set1_affix_spawns)
		_random_spawn_items(set1_key_items, set1_key_spawns)
	else:
		_random_spawn_items(set2_items, set2_spawns)
		_random_spawn_items(set2_affix_items, set2_affix_spawns)
		_random_spawn_items(set2_key_items, set2_key_spawns)
	
	# Save the new shuffle
	await get_tree().process_frame
	save_shuffle_state()
	
	print("🔀 Forced new shuffle for Set %d" % current_active_set)

# =============================
# 🔹 SPAWN SET 1
# =============================
func _spawn_set1() -> void:
	print("▶ Spawning Set 1 items...")
	
	# Disable Set 2 items
	_disable_set_items(set2_items)
	_disable_set_items(set2_affix_items)
	_disable_set_items(set2_key_items)
	
	# Enable Set 1 items
	_enable_set_items(set1_items)
	_enable_set_items(set1_affix_items)
	_enable_set_items(set1_key_items)
	
	# Try to load saved shuffle first
	if not load_and_spawn_from_markers():
		# If no saved shuffle, spawn randomly and save marker indices
		_random_spawn_items(set1_items, set1_spawns)
		_random_spawn_items(set1_affix_items, set1_affix_spawns)
		_random_spawn_items(set1_key_items, set1_key_spawns)
		
		# Save the marker indices
		await get_tree().process_frame
		save_marker_indices()
	
	print("✅ Done spawning for Set 1")

# =============================
# 🔹 SPAWN SET 2
# =============================
func _spawn_set2() -> void:
	print("▶ Spawning Set 2 items...")
	
	# Disable Set 1 items
	_disable_set_items(set1_items)
	_disable_set_items(set1_affix_items)
	_disable_set_items(set1_key_items)
	
	# Enable Set 2 items
	_enable_set_items(set2_items)
	_enable_set_items(set2_affix_items)
	_enable_set_items(set2_key_items)
	
	# Try to load saved shuffle first
	if not load_and_spawn_from_markers():
		# If no saved shuffle, spawn randomly and save marker indices
		_random_spawn_items(set2_items, set2_spawns)
		_random_spawn_items(set2_affix_items, set2_affix_spawns)
		_random_spawn_items(set2_key_items, set2_key_spawns)
		
		# Save the marker indices
		await get_tree().process_frame
		save_marker_indices()
	
	print("✅ Done spawning for Set 2")

# =============================
# 🔹 RANDOM SPAWN LOGIC
# =============================
var last_word_marker_indices = []
var last_affix_marker_indices = []
var last_key_marker_indices = []

func _random_spawn_items(items: Array, markers: Array) -> void:
	await get_tree().process_frame
	var valid_items = items.filter(func(i): return i != null)
	var valid_markers = markers.filter(func(m): return m != null)

	if valid_items.is_empty() or valid_markers.is_empty():
		push_warning("⚠ No valid items or markers found!")
		return

	# Create shuffled indices
	var marker_indices = range(valid_markers.size())
	marker_indices.shuffle()
	
	# Track which marker each item used
	var used_indices = []
	
	for i in range(valid_items.size()):
		var marker_idx = marker_indices[i % marker_indices.size()]
		var marker = valid_markers[marker_idx]
		_relocate_item(valid_items[i], marker)
		used_indices.append(marker_idx)
	
	# Store the indices based on item type
	if items == set1_items or items == set2_items:
		last_word_marker_indices = used_indices
	elif items == set1_affix_items or items == set2_affix_items:
		last_affix_marker_indices = used_indices
	elif items == set1_key_items or items == set2_key_items:
		last_key_marker_indices = used_indices

# =============================
# 🔹 SAVE MARKER INDICES
# =============================
func save_marker_indices() -> void:
	print("💾 Saving marker indices for Set %d - Words: %d, Affixes: %d, Keys: %d" % [current_active_set, last_word_marker_indices.size(), last_affix_marker_indices.size(), last_key_marker_indices.size()])
	
	GameSaveManager.save_last_shuffle_markers(
		current_active_set,
		last_word_marker_indices,
		last_affix_marker_indices,
		last_key_marker_indices
	)

# =============================
# 🔹 LOAD AND SPAWN FROM MARKERS
# =============================
func load_and_spawn_from_markers() -> bool:
	var shuffle_data = GameSaveManager.load_last_shuffle_markers(current_active_set)
	
	if shuffle_data.is_empty():
		print("⚠️ No saved marker indices found for Set %d" % current_active_set)
		return false
	
	var word_indices = shuffle_data.get("word_marker_indices", [])
	var affix_indices = shuffle_data.get("affix_marker_indices", [])
	var key_indices = shuffle_data.get("key_marker_indices", [])
	
	print("📂 Loading markers for Set %d - Words: %d, Affixes: %d, Keys: %d" % [current_active_set, word_indices.size(), affix_indices.size(), key_indices.size()])
	
	# Spawn items at their saved marker positions
	if current_active_set == 1:
		_spawn_items_at_marker_indices(set1_items, set1_spawns, word_indices)
		_spawn_items_at_marker_indices(set1_affix_items, set1_affix_spawns, affix_indices)
		_spawn_items_at_marker_indices(set1_key_items, set1_key_spawns, key_indices)
	else:
		_spawn_items_at_marker_indices(set2_items, set2_spawns, word_indices)
		_spawn_items_at_marker_indices(set2_affix_items, set2_affix_spawns, affix_indices)
		_spawn_items_at_marker_indices(set2_key_items, set2_key_spawns, key_indices)
	
	print("✅ Restored items to saved markers for Set %d" % current_active_set)
	return true

# =============================
# 🔹 SPAWN ITEMS AT SPECIFIC MARKER INDICES
# =============================
func _spawn_items_at_marker_indices(items: Array, markers: Array, marker_indices: Array) -> void:
	await get_tree().process_frame
	var valid_items = items.filter(func(i): return i != null)
	var valid_markers = markers.filter(func(m): return m != null)
	
	if valid_items.is_empty() or valid_markers.is_empty():
		return
	
	for i in range(min(valid_items.size(), marker_indices.size())):
		var marker_idx = marker_indices[i]
		if marker_idx >= 0 and marker_idx < valid_markers.size():
			_relocate_item(valid_items[i], valid_markers[marker_idx])

# =============================
# 🔹 SAVE CURRENT SHUFFLE STATE
# =============================
func save_shuffle_state() -> void:
	var word_positions = []
	var affix_positions = []
	var key_positions = []
	
	# Save positions based on current active set
	if current_active_set == 1:
		for item in set1_items:
			if item and item is Node3D:
				word_positions.append(item.global_position)
		for item in set1_affix_items:
			if item and item is Node3D:
				affix_positions.append(item.global_position)
		for item in set1_key_items:
			if item and item is Node3D:
				key_positions.append(item.global_position)
	else:
		for item in set2_items:
			if item and item is Node3D:
				word_positions.append(item.global_position)
		for item in set2_affix_items:
			if item and item is Node3D:
				affix_positions.append(item.global_position)
		for item in set2_key_items:
			if item and item is Node3D:
				key_positions.append(item.global_position)
	
	print("💾 Saving shuffle for Set %d - Words: %d, Affixes: %d, Keys: %d" % [current_active_set, word_positions.size(), affix_positions.size(), key_positions.size()])
	
	GameSaveManager.save_last_shuffle(current_active_set, word_positions, affix_positions, key_positions)

# =============================
# 🔹 LOAD AND RESTORE SHUFFLE STATE
# =============================
func load_shuffle_state() -> bool:
	var shuffle_data = GameSaveManager.load_last_shuffle(current_active_set)
	
	if shuffle_data.is_empty():
		print("⚠️ No saved shuffle found for Set %d - will spawn randomly" % current_active_set)
		return false
	
	var word_positions = shuffle_data.get("word_positions", [])
	var affix_positions = shuffle_data.get("affix_positions", [])
	var key_positions = shuffle_data.get("key_positions", [])
	
	print("📂 Loading shuffle for Set %d - Words: %d, Affixes: %d, Keys: %d" % [current_active_set, word_positions.size(), affix_positions.size(), key_positions.size()])
	
	# Restore positions based on current active set
	if current_active_set == 1:
		_restore_positions(set1_items, word_positions)
		_restore_positions(set1_affix_items, affix_positions)
		_restore_positions(set1_key_items, key_positions)
	else:
		_restore_positions(set2_items, word_positions)
		_restore_positions(set2_affix_items, affix_positions)
		_restore_positions(set2_key_items, key_positions)
	
	print("✅ Restored shuffle state for Set %d" % current_active_set)
	return true

# =============================
# 🔹 RESTORE ITEM POSITIONS
# =============================
func _restore_positions(items: Array, positions: Array) -> void:
	for i in range(min(items.size(), positions.size())):
		if items[i] and items[i] is Node3D:
			items[i].global_position = positions[i]
			# Also ensure the item is visible and enabled
			items[i].visible = true
			items[i].set_process_mode(Node.PROCESS_MODE_INHERIT)
			
			# Enable collision if it's an Area3D
			if items[i] is Area3D:
				items[i].monitoring = true
				items[i].monitorable = true
				for c in items[i].get_children():
					if c is CollisionShape3D:
						c.disabled = false

# =============================
# 🔹 RELOCATE FUNCTION
# =============================
func _relocate_item(item: Node, marker: Node) -> void:
	if item is Node3D and marker is Node3D:
		item.global_transform = marker.global_transform
	item.visible = true
	item.set_process_mode(Node.PROCESS_MODE_INHERIT)

	if item is Area3D:
		item.monitoring = true
		item.monitorable = true
		for c in item.get_children():
			if c is CollisionShape3D:
				c.disabled = false

# =============================
# 🔹 ENABLE / DISABLE ITEMS
# =============================
func _disable_set_items(items: Array) -> void:
	for item in items:
		if item:
			item.visible = false
			item.set_process_mode(Node.PROCESS_MODE_DISABLED)
			if item is Area3D:
				item.monitoring = false
				item.monitorable = false
				for c in item.get_children():
					if c is CollisionShape3D:
						c.disabled = true

func _enable_set_items(items: Array) -> void:
	for item in items:
		if item:
			item.visible = true
			item.set_process_mode(Node.PROCESS_MODE_INHERIT)
			if item is Area3D:
				item.monitoring = true
				item.monitorable = true
				for c in item.get_children():
					if c is CollisionShape3D:
						c.disabled = false
