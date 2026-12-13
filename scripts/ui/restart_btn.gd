extends TouchScreenButton

@onready var settingsPanel = %SettingsPanel
@onready var settingsTexture = %settingsTexture
@onready var restartWarning = %restartWarning
@onready var confirmRestartBtn = %confirmRestartBtn
@onready var cancelRestartBtn = %cancelRestartBtn
@onready var Joystick =  %SettingsPanel
@onready var set1_choices_parent = %set1_choices
@onready var set2_choices_parent = %set2_choices
@onready var set1_questions_parent = %s1_set1_question
@onready var set2_questions_parent = %s1_set2_question
@onready var set1_words_parent = %Set1Words
@onready var set2_words_parent = %Set2Words
@onready var set1_affix_parent = %Set1Affix
@onready var set2_affix_parent = %Set2Affix
@onready var set1_key_parent = %Set1Key
@onready var set2_key_parent = %Set2Key
@onready var spawn_position = %Stage1_Level1_Spawn
@onready var players = [%player_naomi, %player_noah]

var current_set = 1
var current_stage = 1
var current_level = 1


func _on_confirm_restart_btn_pressed() -> void:
	if restartWarning:
		restartWarning.visible = false
	if settingsTexture:
		settingsTexture.visible = true
	if settingsPanel:
		settingsPanel.visible = false

	# 🟢 Proceed with restart logic
	restart_game_complete()
	

func _on_cancel_restart_btn_pressed() -> void:
	if restartWarning:
		restartWarning.visible = false
	if settingsTexture:
		settingsTexture.visible = true


func _ready():
	add_to_group("RespawnButton")

	restartWarning.visible = false
	if confirmRestartBtn:
		confirmRestartBtn.pressed.connect(_on_confirm_restart_btn_pressed)
	if cancelRestartBtn:
		cancelRestartBtn.pressed.connect(_on_cancel_restart_btn_pressed)

	for player in players:
		if player and player.has_signal("healthChanged"):
			player.healthChanged.connect(_on_player_health_changed.bind(player))

	await get_tree().process_frame
	restore_set_from_save()


func _on_player_health_changed(new_health: int, player: Node) -> void:
	if new_health <= 0:
		trigger_respawn()

func _on_pressed() -> void:
	if restartWarning:
		restartWarning.visible = true
	if settingsTexture:
		settingsTexture.visible = false
	get_tree().paused = false
	Popups.HideAllPopups()
	Joystick.enable_joystick_after_popup()
	

func restart_current_stage():
	var stage = GameSaveManager.load_current_stage()
	var level = 1

	current_stage = stage
	current_level = level
	GameSaveManager.save_current_level(level)
	GameSaveManager.save_game_data()

	for player in players:
		if player:
			var spawn: Node3D = get_level_1_spawn_for_stage(stage)
			if spawn:
				player.global_position = spawn.global_position
				print("Restarted %s at Stage %d, Level 1" % [player.name, stage])

	reset_player()
	resetPoints()
	reset_inventory_for_current_stage()
	reset_all_collectibles()

func restore_set_from_save():
	current_stage = GameSaveManager.load_current_stage()
	current_level = GameSaveManager.load_current_level()
	
	var saved_set = GameSaveManager.load_current_set()
	if saved_set != null and saved_set != 0:
		current_set = saved_set
	else:
		current_set = 1
	
	# Wait one frame to ensure save data is fully loaded
	await get_tree().process_frame
	
	if current_set == 1:
		open_set1()
	else:
		open_set2()

	show_inventory_panels_for_current_stage_and_set()

func clear_collected_items_for_stage(stage: int):
	# Remove collected items from save data for the current stage
	var items_to_remove = []
	
	for item_id in GameSaveManager.game_data.get("collected_items", {}).keys():
		match stage:
			1:
				if item_id.begins_with("set1_word_") or item_id.begins_with("set2_word_"):
					items_to_remove.append(item_id)
			2:
				if item_id.begins_with("set1_affix_") or item_id.begins_with("set2_affix_"):
					items_to_remove.append(item_id)
			3:
				if item_id.begins_with("set1_key_") or item_id.begins_with("set2_key_"):
					items_to_remove.append(item_id)
	
	# Remove them from save data
	for item_id in items_to_remove:
		GameSaveManager.game_data["collected_items"].erase(item_id)


# Add this to your restart button's restart_game_complete() function
# After the existing set switching logic

func restart_game_complete():
	current_stage = GameSaveManager.load_current_stage()
	current_level = 1
	
	# 🔹 Load the current set from save
	var saved_set = GameSaveManager.load_current_set()
	
	# 🔹 Toggle logic: Switch between Set 1 and Set 2
	if saved_set == 1:
		current_set = 2
	elif saved_set == 2:
		current_set = 1
	else:
		# Default to Set 1 if no valid save exists
		current_set = 1
	
	# ✅ Save the new set to persistent storage
	GameSaveManager.save_current_set(current_set)
	GameSaveManager.save_current_level(current_level)

	# ✅ Clear and reset data
	clear_collected_items_for_stage(current_stage)
	reset_portals_for_stage(current_stage)
	GameSaveManager.save_game_data()
	resetPoints()
	reset_all_collectibles()
	reset_stage3_questions()
	GameSaveManager.clear_portal_unlocks()
	Popups.HideAllPopups
	
	# 🔀 Clear shuffle data to force new random positions
	GameSaveManager.clear_shuffle_data(current_set)

	# ✅ Update the spawner to match the current set
	var spawner = get_tree().get_first_node_in_group("SetSpawnButton")
	if spawner:
		# Set the spawner's internal state to match the current set
		spawner.current_active_set = current_set
		
		# Spawn the appropriate set
		if current_set == 1:
			spawner._spawn_set1()
		else:
			spawner._spawn_set2()
	
	# ✅ Close both, then open the active one
	close_all_sets()
	if current_set == 1:
		open_set1()
	else:
		open_set2()
	
	# 🔁 Update KeyLabelManager
	var key_label_manager = get_tree().get_first_node_in_group("KeyLabelManager")
	if key_label_manager and key_label_manager.has_method("cycle_sets"):
		key_label_manager.cycle_sets()
	
	# ✅ Reset player
	for player in players:
		if player:
			var spawn: Node3D = get_level_1_spawn_for_stage(current_stage)
			if spawn:
				player.global_position = spawn.global_position
			player.currentHealth = player.maxHealth
			player.healthChanged.emit(player.currentHealth)
			player.velocity = Vector3.ZERO
			if player.has_method("reset_player_state"):
				player.reset_player_state()
			else:
				player.is_dying = false
				player.is_recovering = false
				player.is_invincible = false

func get_level_1_spawn_for_stage(stage: int) -> Node3D:
	match stage:
		1:
			return get_node_or_null("%Stage1_Level1_Spawn")
		2:
			return get_node_or_null("%Stage2_Level1_Spawn")
		3:
			return get_node_or_null("%Stage3_Level1_Spawn")
		_:
			return get_node_or_null("%Stage1_Level1_Spawn")

func trigger_respawn():
	print("=== TRIGGER RESPAWN ===")
	var any_player_dead = false
	for player in players:
		if player and player.currentHealth <= 0:
			any_player_dead = true
			break
	
	if any_player_dead:
		print("RESPAWN: A player died, triggering full restart")
		restart_game_complete()
	else:
		print("RESPAWN: Normal respawn")
		normal_respawn()

func reset_player():
	for player in players:
		if player:
			player.currentHealth = player.maxHealth
			player.healthChanged.emit(player.currentHealth)

			var spawn: Node3D = get_level_1_spawn_for_stage(current_stage)
			if spawn:
				player.global_position = spawn.global_position
				print("Reset %s at: Stage %d, Level 1" % [player.name, current_stage])
			elif spawn_position:
				player.global_position = spawn_position.global_position
				print("⚠ Spawn not found for %s, fallback to default SpawnPosition" % player.name)
			
			player.velocity = Vector3.ZERO

			if player.has_method("reset_player_state"):
				player.reset_player_state()
			else:
				player.is_dying = false
				player.is_recovering = false
				player.is_invincible = false
				player.velocity = Vector3.ZERO

				if player.heldObject != null and player.has_method("drop_held_object"):
					player.drop_held_object()

				if player.has_method("grabbable_objects"):
					player.grabbable_objects.clear()
					player.closest_grabbable_object = null

				if player.grab: player.grab.visible = false
				if player.drop: player.drop.visible = false

func cycle_sets():
	reset_all_collectibles()
# 🟢 Respawn collectibles at random spawn positions
	var spawn_parent = get_node_or_null("%SpawnMarkers")
	if spawn_parent:
		var spawn_markers = spawn_parent.get_children()

		if current_set == 1:
			spawn_collectibles_randomly(spawn_markers, set1_words_parent)
		else:
			spawn_collectibles_randomly(spawn_markers, set2_words_parent)

	if current_set == 1:
		close_set1()
		current_set = 2
		open_set2()
	else:
		close_set2()
		current_set = 1
		open_set1()

	GameSaveManager.save_current_set(current_set)
	
	# 🔄 Cycle the key label sets in KeyLabelManager
	var key_label_manager = get_tree().get_first_node_in_group("KeyLabelManager")
	if key_label_manager:
		if key_label_manager.has_method("cycle_sets"):
			key_label_manager.cycle_sets()
		
		print("✅ Cycled to Set %d - Key choices updated" % current_set)
		
		

func restart_game():
	restart_game_complete()

func normal_respawn():
	var saved_set = GameSaveManager.load_current_set()
	if saved_set != null and saved_set != 0:
		current_set = saved_set
	
	for player in players:
		if player:
			var spawn: Node3D = get_current_level_spawn()
			if spawn:
				player.global_position = spawn.global_position
			elif spawn_position:
				player.global_position = spawn_position.global_position
			
			player.velocity = Vector3.ZERO
			
			if player.has_method("reset_player_state"):
				player.reset_player_state()
	
	close_all_sets()
	
	if current_set == 1:
		call_deferred("open_set1")
		print("NORMAL_RESPAWN: Opening Set 1")
	else:
		call_deferred("open_set2")
		print("NORMAL_RESPAWN: Opening Set 2")

func get_current_level_spawn() -> Node3D:
	var spawn_name = "Stage%d_Level%d_Spawn" % [current_stage, current_level]
	return get_node_or_null("%" + spawn_name)

func resetPoints():
	print("Resetting points for current stage: ", current_stage)
	
	match current_stage:
		1:
			if GameManager.has_method("reset_stage1_progress"):
				GameManager.reset_stage1_progress()
			else:
				GameManager.s1_wordPoints = 0
				GameManager.s1_questionPoints = 0
				GameManager.s1_noCollectedWord = 0
				GameManager.s1_noCorrectAns = 0
		2:
			if GameManager.has_method("reset_stage2_progress"):
				GameManager.reset_stage2_progress()
			else:
				GameManager.s2_affixPoints = 0
				GameManager.s2_questionPoints = 0
				GameManager.s2_noCollectedAffix = 0
				GameManager.s2_noCorrectAns = 0
		3:
			if GameManager.has_method("reset_stage3_progress"):
				GameManager.reset_stage3_progress()
			else:
				GameManager.s3_keyPoints = 0
				GameManager.s3_questionPoints = 0
				GameManager.s3_noCollectedKey = 0
				GameManager.s3_noCorrectAns = 0
		_:
			if GameManager.has_method("reset_all_progress"):
				GameManager.reset_all_progress()
			else:
				GameManager.s1_wordPoints = 0
				GameManager.s2_affixPoints = 0
				GameManager.s3_keyPoints = 0
				GameManager.s1_questionPoints = 0
				GameManager.s2_questionPoints = 0
				GameManager.s3_questionPoints = 0
				GameManager.s1_noCollectedWord = 0
				GameManager.s2_noCollectedAffix = 0
				GameManager.s3_noCollectedKey = 0
				GameManager.s1_noCorrectAns = 0
				GameManager.s2_noCorrectAns = 0
				GameManager.s3_noCorrectAns = 0
	
	reset_ui_for_current_stage()
	reset_inventory_for_current_stage()


func reset_ui_for_current_stage():
	var game_ui = get_node_or_null("%GameUI")
	if not game_ui:
		return
	
	match current_stage:
		1:
			if game_ui.has_method("lock_stage1_level2"): game_ui.lock_stage1_level2()
			if game_ui.has_method("lock_stage1_level3"): game_ui.lock_stage1_level3()
		2:
			if game_ui.has_method("lock_stage2_level2"): game_ui.lock_stage2_level2()
			if game_ui.has_method("lock_stage2_level3"): game_ui.lock_stage2_level3()
		3:
			if game_ui.has_method("lock_stage3_level2"): game_ui.lock_stage3_level2()
			if game_ui.has_method("lock_stage3_level3"): game_ui.lock_stage3_level3()
		_:
			if game_ui.has_method("reset_unlock_states"):
				game_ui.reset_unlock_states()

func reset_inventory_for_current_stage():
	match current_stage:
		1:
			for i in range(1, 21):
				var inv1 = get_node_or_null("%set1_inv_word_blank" + str(i))
				if inv1: inv1.visible = true
				var inv2 = get_node_or_null("%set2_inv_word_blank" + str(i))
				if inv2: inv2.visible = true

				var word1 = get_node_or_null("%set1_inv_word" + str(i))
				if word1: word1.visible = false
				var word2 = get_node_or_null("%set2_inv_word" + str(i))
				if word2: word2.visible = false

		2:
			for i in range(1, 21):
				var inv1 = get_node_or_null("%set1_inv_affix_blank" + str(i))
				if inv1: inv1.visible = true
				var inv2 = get_node_or_null("%set2_inv_affix_blank" + str(i))
				if inv2: inv2.visible = true

				var affix1 = get_node_or_null("%set1_inv_affix" + str(i))
				if affix1: affix1.visible = false
				var affix2 = get_node_or_null("%set2_inv_affix" + str(i))
				if affix2: affix2.visible = false

		3:
			for i in range(1, 21):
				var inv1 = get_node_or_null("%set1_inv_key_blank" + str(i))
				if inv1: inv1.visible = true
				var inv2 = get_node_or_null("%set2_inv_key_blank" + str(i))
				if inv2: inv2.visible = true

				var key1 = get_node_or_null("%set1_inv_key" + str(i))
				if key1: key1.visible = false
				var key2 = get_node_or_null("%set2_inv_key" + str(i))
				if key2: key2.visible = false

		_:
			for i in range(1, 21):
				var inv1 = get_node_or_null("%set1_inv_word_blank" + str(i))
				if inv1: inv1.visible = true
				var inv2 = get_node_or_null("%set2_inv_word_blank" + str(i))
				if inv2: inv2.visible = true

				var word1 = get_node_or_null("%set1_inv_word" + str(i))
				if word1: word1.visible = false
				var word2 = get_node_or_null("%set2_inv_word" + str(i))
				if word2: word2.visible = false

func reset_all_collectibles():
	# Reset words
	var collectible_words = get_tree().get_nodes_in_group("CollectibleWords")
	for word in collectible_words:
		if word.has_method("unmark_as_collected"): 
			word.unmark_as_collected()
	
	# Reset affixes
	var collectible_affixes = get_tree().get_nodes_in_group("CollectibleAffixes")
	for affix in collectible_affixes:
		if affix.has_method("unmark_as_collected"): 
			affix.unmark_as_collected()
	
	# Reset keys
	var collectible_keys = get_tree().get_nodes_in_group("CollectibleKeys")
	for key in collectible_keys:
		if key.has_method("unmark_as_collected"): 
			key.unmark_as_collected()

func spawn_collectibles_randomly(spawn_markers: Array, collectible_parent: Node3D):
	# Hide all collectibles first
	for collectible in collectible_parent.get_children():
		collectible.visible = false
		collectible.monitoring = false
		collectible.collected = false

	# Shuffle available spawn positions
	spawn_markers.shuffle()

	# Pick collectibles up to the number of spawn markers
	for i in range(min(spawn_markers.size(), collectible_parent.get_child_count())):
		var collectible = collectible_parent.get_child(i)
		var spawn_marker = spawn_markers[i]
		if collectible and spawn_marker:
			collectible.global_position = spawn_marker.global_position
			collectible.visible = true
			collectible.monitoring = true

func reset_all_words():
	reset_all_collectibles()
	if current_stage == 3:
		await reset_stage3_questions()

func close_all_inventory_panels():
	var s1_panel_set1 = get_node_or_null("%s1_collected_inv_panel_set1")
	if s1_panel_set1: s1_panel_set1.visible = false
	var s1_panel_set2 = get_node_or_null("%s1_collected_inv_panel_set2")
	if s1_panel_set2: s1_panel_set2.visible = false
	
	var s2_panel_set1 = get_node_or_null("%s2_collected_inv_panel_set1")
	if s2_panel_set1: s2_panel_set1.visible = false
	var s2_panel_set2 = get_node_or_null("%s2_collected_inv_panel_set2")
	if s2_panel_set2: s2_panel_set2.visible = false
	
	var s3_panel_set1 = get_node_or_null("%s3_collected_inv_panel_set1")
	if s3_panel_set1: s3_panel_set1.visible = false
	var s3_panel_set2 = get_node_or_null("%s3_collected_inv_panel_set2")
	if s3_panel_set2: s3_panel_set2.visible = false

func show_inventory_panels_for_current_stage_and_set():
	close_all_inventory_panels()
	
	match current_stage:
		1:
			if current_set == 1:
				var panel = get_node_or_null("%s1_collected_inv_panel_set1")
				if panel: panel.visible = true
			else:
				var panel = get_node_or_null("%s1_collected_inv_panel_set2")
				if panel: panel.visible = true
		2:
			if current_set == 1:
				var panel = get_node_or_null("%s2_collected_inv_panel_set1")
				if panel: panel.visible = true
			else:
				var panel = get_node_or_null("%s2_collected_inv_panel_set2")
				if panel: panel.visible = true
		3:
			if current_set == 1:
				var panel = get_node_or_null("%s3_collected_inv_panel_set1")
				if panel: panel.visible = true
			else:
				var panel = get_node_or_null("%s3_collected_inv_panel_set2")
				if panel: panel.visible = true

func close_all_sets():
	close_set1()
	close_set2()

func close_set1():
	close_set1_words()
	close_set1_affixes()
	close_set1_keys()
	close_set1_choices()

func open_set1():
	close_set2()
	%SettingsPanel.visible = false
	open_set1_words()
	open_set1_affixes()
	open_set1_keys()
	open_set1_choices()
	show_inventory_panels_for_current_stage_and_set()


func close_set2():
	close_set2_words()
	close_set2_affixes()
	close_set2_keys()
	close_set2_choices()

func open_set2():
	close_set1()
	%SettingsPanel.visible = false
	open_set2_words()
	open_set2_affixes()
	open_set2_keys()
	open_set2_choices()
	show_inventory_panels_for_current_stage_and_set()
	
func _disable_node(node):
	if node is TouchScreenButton:
		node.disabled = true
	elif node is Area2D or node is Area3D:
		node.monitoring = false
		node.monitorable = false

func _enable_node(node):
	if node is TouchScreenButton:
		node.disabled = false
	elif node is Area2D or node is Area3D:
		node.monitoring = true
		node.monitorable = true

func open_set1_words():
	set1_words_parent.visible = true
	set1_words_parent.process_mode = Node.PROCESS_MODE_INHERIT

	for word in set1_words_parent.get_children():
		word.process_mode = Node.PROCESS_MODE_INHERIT
		
		# Check if this word is collected from save system
		if word.has_variable("item_id") and GameSaveManager.is_item_collected(word.item_id):
			word.collected = true  # Sync the instance variable
			word.visible = false
			word.monitoring = false
		elif word.has_variable("collected") and word.collected:
			word.visible = false
			word.monitoring = false
		else:
			word.collected = false
			word.visible = true
			word.monitoring = true

	set2_words_parent.visible = false
	set2_words_parent.process_mode = Node.PROCESS_MODE_DISABLED
	for word in set2_words_parent.get_children():
		word.visible = false
		word.process_mode = Node.PROCESS_MODE_DISABLED

func open_set2_words():
	set2_words_parent.visible = true
	set2_words_parent.process_mode = Node.PROCESS_MODE_INHERIT

	for word in set2_words_parent.get_children():
		word.process_mode = Node.PROCESS_MODE_INHERIT
		
		# Check if this word is collected from save system
		if word.has_variable("item_id") and GameSaveManager.is_item_collected(word.item_id):
			word.collected = true  # Sync the instance variable
			word.visible = false
			word.monitoring = false
		elif word.has_variable("collected") and word.collected:
			word.visible = false
			word.monitoring = false
		else:
			word.collected = false
			word.visible = true
			word.monitoring = true

	set1_words_parent.visible = false
	set1_words_parent.process_mode = Node.PROCESS_MODE_DISABLED
	for word in set1_words_parent.get_children():
		word.visible = false
		word.process_mode = Node.PROCESS_MODE_DISABLED

func close_set1_words():
	if set1_words_parent:
		set1_words_parent.visible = false
		set1_words_parent.process_mode = Node.PROCESS_MODE_DISABLED
		# Don't change word visibility here - preserve their collected state

func close_set2_words():
	if set2_words_parent:
		set2_words_parent.visible = false
		set2_words_parent.process_mode = Node.PROCESS_MODE_DISABLED
		# Don't change word visibility here - preserve their collected state
		
func open_set1_affixes():
	set1_affix_parent.visible = true
	set1_affix_parent.process_mode = Node.PROCESS_MODE_INHERIT

	for affix in set1_affix_parent.get_children():
		affix.process_mode = Node.PROCESS_MODE_INHERIT
		
		# Check if this affix is collected from save system
		if affix.has_variable("item_id") and GameSaveManager.is_item_collected(affix.item_id):
			affix.collected = true  # Sync the instance variable
			affix.visible = false
			affix.monitoring = false
		elif affix.has_variable("collected") and affix.collected:
			affix.visible = false
			affix.monitoring = false
		else:
			affix.collected = false
			affix.visible = true
			affix.monitoring = true

	set2_affix_parent.visible = false
	set2_affix_parent.process_mode = Node.PROCESS_MODE_DISABLED
	for affix in set2_affix_parent.get_children():
		affix.visible = false
		affix.process_mode = Node.PROCESS_MODE_DISABLED

func close_set1_affixes():
	if set1_affix_parent:
		set1_affix_parent.visible = false
		set1_affix_parent.process_mode = Node.PROCESS_MODE_DISABLED
		# Don't change affix visibility here - preserve their collected state

func open_set2_affixes():
	set2_affix_parent.visible = true
	set2_affix_parent.process_mode = Node.PROCESS_MODE_INHERIT

	for affix in set2_affix_parent.get_children():
		affix.process_mode = Node.PROCESS_MODE_INHERIT
		
		# Check if this affix is collected from save system
		if affix.has_variable("item_id") and GameSaveManager.is_item_collected(affix.item_id):
			affix.collected = true  # Sync the instance variable
			affix.visible = false
			affix.monitoring = false
		elif affix.has_variable("collected") and affix.collected:
			affix.visible = false
			affix.monitoring = false
		else:
			affix.collected = false
			affix.visible = true
			affix.monitoring = true

	set1_affix_parent.visible = false
	set1_affix_parent.process_mode = Node.PROCESS_MODE_DISABLED
	for affix in set1_affix_parent.get_children():
		affix.visible = false
		affix.process_mode = Node.PROCESS_MODE_DISABLED

func close_set2_affixes():
	if set2_affix_parent:
		set2_affix_parent.visible = false
		set2_affix_parent.process_mode = Node.PROCESS_MODE_DISABLED
		# Don't change affix visibility here - preserve their collected state

func open_set1_keys():
	set1_key_parent.visible = true
	set1_key_parent.process_mode = Node.PROCESS_MODE_INHERIT

	for key in set1_key_parent.get_children():
		key.process_mode = Node.PROCESS_MODE_INHERIT
		
		# Check if this key is collected from save system
		if key.has_variable("item_id") and GameSaveManager.is_item_collected(key.item_id):
			key.collected = true  # Sync the instance variable
			key.visible = false
			key.monitoring = false
		elif key.has_variable("collected") and key.collected:
			key.visible = false
			key.monitoring = false
		else:
			key.collected = false
			key.visible = true
			key.monitoring = true

	set2_key_parent.visible = false
	set2_key_parent.process_mode = Node.PROCESS_MODE_DISABLED
	for key in set2_key_parent.get_children():
		key.visible = false
		key.process_mode = Node.PROCESS_MODE_DISABLED

func close_set1_keys():
	if set1_key_parent:
		set1_key_parent.visible = false
		set1_key_parent.process_mode = Node.PROCESS_MODE_DISABLED
		# Don't change key visibility here - preserve their collected state

func open_set2_keys():
	set2_key_parent.visible = true
	set2_key_parent.process_mode = Node.PROCESS_MODE_INHERIT

	for key in set2_key_parent.get_children():
		key.process_mode = Node.PROCESS_MODE_INHERIT
		
		# Check if this key is collected from save system
		if key.has_variable("item_id") and GameSaveManager.is_item_collected(key.item_id):
			key.collected = true  # Sync the instance variable
			key.visible = false
			key.monitoring = false
		elif key.has_variable("collected") and key.collected:
			key.visible = false
			key.monitoring = false
		else:
			key.collected = false
			key.visible = true
			key.monitoring = true

	set1_key_parent.visible = false
	set1_key_parent.process_mode = Node.PROCESS_MODE_DISABLED
	for key in set1_key_parent.get_children():
		key.visible = false
		key.process_mode = Node.PROCESS_MODE_DISABLED

func close_set2_keys():
	if set2_key_parent:
		set2_key_parent.visible = false
		set2_key_parent.process_mode = Node.PROCESS_MODE_DISABLED
		# Don't change key visibility here - preserve their collected state

func _enable_rigidbody_children(parent_node: Node):
	for c in parent_node.get_children():
		if c is RigidBody3D:
			c.visible = true
			c.process_mode = Node.PROCESS_MODE_INHERIT
			c.freeze = false
			c.sleeping = false
			c.collision_layer = 1
			c.collision_mask = 1
			for shape in c.get_children():
				if shape is CollisionShape3D:
					shape.disabled = false

func _disable_rigidbody_children(parent_node: Node):
	for c in parent_node.get_children():
		if c is RigidBody3D:
			c.visible = false
			c.process_mode = Node.PROCESS_MODE_DISABLED
			c.sleeping = true
			c.collision_layer = 0
			c.collision_mask = 0
			for shape in c.get_children():
				if shape is CollisionShape3D:
					shape.disabled = true

func _enable_area3d_children(parent_node: Node):
	for c in parent_node.get_children():
		if c is Area3D:
			c.visible = true
			c.monitoring = true
			c.monitorable = true

func _disable_area3d_children(parent_node: Node):
	for c in parent_node.get_children():
		if c is Area3D:
			c.visible = false
			c.monitoring = false
			c.monitorable = false

func open_set1_choices():
	if set1_choices_parent:
		call_deferred("_enable_rigidbody_children", set1_choices_parent)
	if set1_questions_parent:
		call_deferred("_enable_area3d_children", set1_questions_parent)
	if set2_choices_parent:
		call_deferred("_disable_rigidbody_children", set2_choices_parent)
	if set2_questions_parent:
		call_deferred("_disable_area3d_children", set2_questions_parent)

func open_set2_choices():
	if set2_choices_parent:
		call_deferred("_enable_rigidbody_children", set2_choices_parent)
	if set2_questions_parent:
		call_deferred("_enable_area3d_children", set2_questions_parent)
	if set1_choices_parent:
		call_deferred("_disable_rigidbody_children", set1_choices_parent)
	if set1_questions_parent:
		call_deferred("_disable_area3d_children", set1_questions_parent)

func close_set1_choices():
	if set1_choices_parent:
		call_deferred("_disable_rigidbody_children", set1_choices_parent)
	if set1_questions_parent:
		call_deferred("_disable_area3d_children", set1_questions_parent)

func close_set2_choices():
	if set2_choices_parent:
		call_deferred("_disable_rigidbody_children", set2_choices_parent)
	if set2_questions_parent:
		call_deferred("_disable_area3d_children", set2_questions_parent)

func reset_portals_for_stage(stage: int) -> void:
	match stage:
		1:
			# ✅ Stage 1 — Reset portals and meshes
			var s1_portals = [
				%s1_level1_checkpoint,
				%s1_level2_checkpoint,
				%layer1_checkpoint,
				%layer2_checkpoint,
				%layer3_checkpoint,
				%layer5_checkpoint,
				%layer6_checkpoint,
				%layer7_checkpoint,
				%layer8_checkpoint,
				%layer9_checkpoint,
				%layer10_checkpoint
			]

			for portal in s1_portals:
				if portal and portal is Area3D:
					portal.visible = false
					portal.monitoring = false
					portal.monitorable = false
					if "is_unlocked" in portal:
						portal.is_unlocked = false
					if "activated" in portal:
						portal.activated = false

			var s1_meshes = [
				%meshOn1, %meshOn2, %meshOn3,
				%meshOn5, %meshOn6, %meshOn7,
				%meshOn8, %meshOn9, %meshOn10
			]

			for mesh in s1_meshes:
				if mesh and mesh is MeshInstance3D:
					mesh.visible = false


		2:
			# ✅ Stage 2 — Reset portals (disable & hide but ready to unlock again)
			var s2_portals = [
				%s2_level1_checkpoint,
				%s2_level2_checkpoint,
				%s2_level3_checkpoint,
				%s2_toLayer2,
				%s2_toLayer3,
				%s2_toLayer4,
				%s2_toLayer5,
				%s2_toLayer6,
				%s2_toLayer7
			]

			for portal in s2_portals:
				if portal and portal is Area3D:
					portal.visible = false
					portal.monitoring = false
					portal.monitorable = false
					if "is_unlocked" in portal:
						portal.is_unlocked = false
					if "activated" in portal:
						portal.activated = false

		3:
			# ✅ Stage 3 — Reset portals and meshes
			var s3_portals = [
				%s3_level1_checkpoint,
				%s3_level2_checkpoint,
				%s3_level3_checkpoint,
				%s3_toLayer2,
				%s3_toLayer3,
				%s3_toLayer4,
				%s3_toLayer5,
				%s3_toLayer6,
				%s3_toLayer7
			]

			for portal in s3_portals:
				if portal and portal is Area3D:
					portal.visible = false
					portal.monitoring = false
					portal.monitorable = false
					if "is_unlocked" in portal:
						portal.is_unlocked = false
					if "activated" in portal:
						portal.activated = false

func reset_stage3_questions():
	# Clear Stage 3 progress from save system
	GameSaveManager.clear_stage3_progress()
	
	# Drop any held objects
	for player in players:
		if player and player.has_method("drop_held_object"):
			if player.heldObject:
				player.drop_held_object()
	
	await get_tree().process_frame
	
	# Reset all chests (both sets)
	for i in range(1, 21):
		var chest_anim_path = "%chest" + str(i) + "/../../AnimationPlayer"
		var chest_anim = get_node_or_null(chest_anim_path)
		if chest_anim and chest_anim.has_animation("close"):
			chest_anim.play("close")
		
		var chest = get_node_or_null("%chest" + str(i))
		if chest:
			if "is_opened" in chest:
				chest.is_opened = false
			if "is_locked" in chest:
				chest.is_locked = true
		
		# Hide all chest labels and buttons for both sets
		var chest_label1 = get_node_or_null("%Set1_Label_Chest" + str(i))
		var chest_label2 = get_node_or_null("%Set2_Label_Chest" + str(i))
		var chest_btn = get_node_or_null("%chestBtn" + str(i))
		if chest_label1: chest_label1.visible = false
		if chest_label2: chest_label2.visible = false
		if chest_btn: chest_btn.visible = false
	
	# Get the current active set from KeyLabelManager
	var key_label_manager = get_tree().get_first_node_in_group("KeyLabelManager")
	var active_set = 1  # Default to Set 1
	if key_label_manager and key_label_manager.has_method("get_current_active_set"):
		active_set = key_label_manager.get_current_active_set()
		print("🔑 Active set from KeyLabelManager: ", active_set)
	
	# Reset Set1 keys
	for i in range(1, 21):
		var key = get_node_or_null("%set1_choices_key" + str(i))
		var spawn_point = get_node_or_null("%set1_choices_spawn_key" + str(i))
		
		if key and key is RigidBody3D and spawn_point:
			# Stop all physics
			key.freeze = true
			key.sleeping = true
			key.linear_velocity = Vector3.ZERO
			key.angular_velocity = Vector3.ZERO
			
			await get_tree().process_frame
			
			# Reset position
			key.global_position = spawn_point.global_position
			key.global_rotation = Vector3.ZERO
			
			await get_tree().process_frame
			
			# Clear "used" state (both local and save system)
			if key.has_meta("is_used"):
				key.remove_meta("is_used")
			if "is_used" in key:
				key.is_used = false
			
			# Enable/disable based on active set
			if active_set == 1:
				# Set 1 is active - enable this key
				key.freeze = false
				key.sleeping = false
				key.visible = true
				key.process_mode = Node.PROCESS_MODE_INHERIT
				key.collision_layer = 1
				key.collision_mask = 1
				
				for child in key.get_children():
					if child is CollisionShape3D:
						child.disabled = false
			else:
				# Set 1 is inactive - disable this key
				key.freeze = true
				key.visible = false
				key.process_mode = Node.PROCESS_MODE_DISABLED
				key.collision_layer = 0
				key.collision_mask = 0
				
				for child in key.get_children():
					if child is CollisionShape3D:
						child.disabled = true
	
	# Reset Set2 keys
	for i in range(1, 21):
		var key = get_node_or_null("%set2_choices_key" + str(i))
		var spawn_point = get_node_or_null("%set2_choices_spawn_key" + str(i))
		
		if key and key is RigidBody3D and spawn_point:
			# Stop all physics
			key.freeze = true
			key.sleeping = true
			key.linear_velocity = Vector3.ZERO
			key.angular_velocity = Vector3.ZERO
			
			await get_tree().process_frame
			
			# Reset position
			key.global_position = spawn_point.global_position
			key.global_rotation = Vector3.ZERO
			
			await get_tree().process_frame
			
			# Clear "used" state (both local and save system)
			if key.has_meta("is_used"):
				key.remove_meta("is_used")
			if "is_used" in key:
				key.is_used = false
			
			# Enable/disable based on active set
			if active_set == 2:
				# Set 2 is active - enable this key
				key.freeze = false
				key.sleeping = false
				key.visible = true
				key.process_mode = Node.PROCESS_MODE_INHERIT
				key.collision_layer = 1
				key.collision_mask = 1
				
				for child in key.get_children():
					if child is CollisionShape3D:
						child.disabled = false
			else:
				# Set 2 is inactive - disable this key
				key.freeze = true
				key.visible = false
				key.process_mode = Node.PROCESS_MODE_DISABLED
				key.collision_layer = 0
				key.collision_mask = 0
				
				for child in key.get_children():
					if child is CollisionShape3D:
						child.disabled = true
	
	print("✅ Stage 3 reset complete - Active Set: %d" % active_set)

func handle_spawn_item():
	# This function randomly respawns collectibles depending on the current set
	var spawn_parent = get_node_or_null("%SpawnMarkers")
	if spawn_parent == null:
		print("⚠ No SpawnMarkers found in scene.")
		return

	var spawn_markers = spawn_parent.get_children()
	spawn_markers.shuffle()

	match current_stage:
		1:
			if current_set == 1:
				spawn_collectibles_randomly(spawn_markers, set1_words_parent)
			else:
				spawn_collectibles_randomly(spawn_markers, set2_words_parent)
		2:
			if current_set == 1:
				spawn_collectibles_randomly(spawn_markers, set1_affix_parent)
			else:
				spawn_collectibles_randomly(spawn_markers, set2_affix_parent)
		3:
			if current_set == 1:
				spawn_collectibles_randomly(spawn_markers, set1_key_parent)
			else:
				spawn_collectibles_randomly(spawn_markers, set2_key_parent)

	print("🔁 handle_spawn_item(): Respawned collectibles for Stage %d Set %d" % [current_stage, current_set])
