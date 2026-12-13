extends Control

signal profile_selected(profile: Dictionary)

@onready var default_spawn = %Stage1_Level1_Spawn
@onready var leaderboard_panel = %LeaderBoard
@onready var top1_label = %Top1
@onready var top2_label = %Top2
@onready var top3_label = %Top3

@onready var slot_selection = %Slot_Selection
@onready var slot_1 = %Slot_1
@onready var slot_2 = %Slot_2
@onready var slot_3 = %Slot_3
@onready var slot_4 = %Slot_4
@onready var create_profile = %Create_Profile
@onready var noah_btn = %NoahBtn
@onready var naomi_btn = %NaomiBtn
@onready var username_input = %LineEdit
@onready var confirm_btn = %confirmBtn
@onready var load_profile = %Load_Profile
@onready var load_btn = %loadBtn
@onready var delete_btn = %deleteBtn
@onready var start_game = %Start_Game
@onready var in_game_ui = %InGameUI

@onready var player_naomi = %player_naomi
@onready var player_noah = %player_noah
@onready var heart_container = %heartsContainer

var active_player: Node = null
var selected_character: String = ""
var current_slot: int = -1
var selected_slot_for_load: int = -1


func _ready() -> void:
	in_game_ui.visible = false

	if in_game_ui and in_game_ui is Control:
		in_game_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_mouse_filter_recursive(in_game_ui, Control.MOUSE_FILTER_IGNORE)
	
	if player_naomi:
		player_naomi.set_process_mode(Node.PROCESS_MODE_DISABLED)
		player_naomi.visible = false
	
	if player_noah:
		player_noah.set_process_mode(Node.PROCESS_MODE_DISABLED)
		player_noah.visible = false
	
	update_slot_display()
	reset_character_selection()


func set_mouse_filter_recursive(node: Node, filter: int) -> void:
	if node is Control:
		node.mouse_filter = filter
	for child in node.get_children():
		set_mouse_filter_recursive(child, filter)


func _on_slot_1_pressed() -> void: _on_slot_pressed(1)
func _on_slot_2_pressed() -> void: _on_slot_pressed(2)
func _on_slot_3_pressed() -> void: _on_slot_pressed(3)
func _on_slot_4_pressed() -> void: _on_slot_pressed(4)

func _on_slot_pressed(slot_index: int) -> void:
	current_slot = slot_index

	if GameSaveManager.has_profile(slot_index):
		show_load_profile()

		var profile = GameSaveManager.get_full_profile(slot_index)
		if not profile.is_empty():
			profile_selected.emit(profile)
	else:
		show_create_profile()

func save_current_profile_progress() -> void:
	var current_slot = GameSaveManager.get_current_slot()
	if current_slot > 0:
		GameSaveManager.save_gamemanager_data()
		GameSaveManager.save_game_data(current_slot)

func show_create_profile() -> void:
	create_profile.visible = true
	load_profile.visible = false
	reset_character_selection()

func show_load_profile() -> void:
	load_profile.visible = true
	create_profile.visible = false
	selected_slot_for_load = current_slot
	display_profile_info()


func _on_noah_btn_pressed() -> void:
	selected_character = "noah"
	noah_btn.modulate = Color.GREEN
	naomi_btn.modulate = Color.WHITE

func _on_naomi_btn_pressed() -> void:
	selected_character = "naomi"
	naomi_btn.modulate = Color.GREEN
	noah_btn.modulate = Color.WHITE

func reset_character_selection() -> void:
	noah_btn.modulate = Color.WHITE
	naomi_btn.modulate = Color.WHITE
	selected_character = ""
	username_input.text = ""

func _on_confirm_btn_pressed() -> void:
	var username = username_input.text.strip_edges()
	var validation_error = _validate_username(username)
	if validation_error != "":
		_show_popup(validation_error)
		return
	if selected_character == "":
		_show_popup("Please select a character before creating a profile.")
		return
	
	for node in get_tree().get_nodes_in_group("CollectibleWords"):
		if node.has_method("unmark_as_collected"):
			node.unmark_as_collected()
			
	for node in get_tree().get_nodes_in_group("CollectibleAffixes"):
		if node.has_method("unmark_as_collected"):
			node.unmark_as_collected()
			
	for node in get_tree().get_nodes_in_group("CollectibleKeys"):
		if node.has_method("unmark_as_collected"):
			node.unmark_as_collected()
	
	GameSaveManager.save_profile(current_slot, username, selected_character)
	GameSaveManager.save_current_slot(current_slot)
	
	GameManager.reset_gamemanager_for_new_profile()
	GameSaveManager.set_force_new_save()
	GameSaveManager.save_current_set(1)
	GameSaveManager.save_game_data(current_slot)
	GameSaveManager.init_stage3_for_new_profile(current_slot)
	GameSaveManager.save_current_stage(1)
	GameSaveManager.save_current_level(1)
	GameSaveManager.init_cutscenes_for_new_profile(current_slot)
	
	var spawner = get_tree().get_first_node_in_group("SetSpawnButton")
	if spawner:
		spawner.current_active_set = 1
		spawner._spawn_set1()
	
	GameSaveManager.init_all_portal_states(current_slot)
	
	update_slot_display()
	
	await get_tree().process_frame
	
	_close_all_portals_in_scene()
	
	await get_tree().process_frame
	
	await _initialize_sets_for_new_profile()
	
	start_game.visible = false
	create_profile.visible = false
	in_game_ui.visible = true
	
	var main_scene = get_tree().get_first_node_in_group("Main")
	if main_scene:
		default_spawn = main_scene.get_node_or_null("Stage1_IntenseIsland/Levels/level1_platformer/Stage1_Level1_Spawn")
	
	if selected_character == "noah":
		set_active_player(player_noah)
	else:
		set_active_player(player_naomi)
		
	if active_player and default_spawn:
		active_player.global_position = default_spawn.global_position
		active_player.visible = true
		active_player.set_process_mode(Node.PROCESS_MODE_ALWAYS)
		
	hide_selection_screen()
	
	var s3_manager = get_tree().get_first_node_in_group("Stage3Manager")
	if s3_manager and s3_manager.has_method("refresh_chest_states"):
		s3_manager.call_deferred("refresh_chest_states")
	
	await get_tree().process_frame
	_play_stage1_cutscene()

func _play_stage1_cutscene() -> void:
	var cutscene_manager = get_tree().get_first_node_in_group("CutsceneManager")
	if not cutscene_manager:
		push_error("CutsceneManager not found")
		return
	if active_player:
		active_player.set_process_mode(Node.PROCESS_MODE_DISABLED)
	if not cutscene_manager.cutscene_finished.is_connected(_on_stage1_cutscene_finished):
		cutscene_manager.cutscene_finished.connect(_on_stage1_cutscene_finished)
	if not cutscene_manager.cutscene_skipped.is_connected(_on_stage1_cutscene_finished):
		cutscene_manager.cutscene_skipped.connect(_on_stage1_cutscene_finished)
	cutscene_manager.play_cutscene("stage1")

func _on_stage1_cutscene_finished() -> void:
	if active_player:
		active_player.set_process_mode(Node.PROCESS_MODE_ALWAYS)
	var cutscene_manager = get_tree().get_first_node_in_group("CutsceneManager")
	if cutscene_manager:
		if cutscene_manager.cutscene_finished.is_connected(_on_stage1_cutscene_finished):
			cutscene_manager.cutscene_finished.disconnect(_on_stage1_cutscene_finished)
		if cutscene_manager.cutscene_skipped.is_connected(_on_stage1_cutscene_finished):
			cutscene_manager.cutscene_skipped.disconnect(_on_stage1_cutscene_finished)

func _initialize_sets_for_new_profile():
	await get_tree().process_frame

	var key_label_manager = get_tree().get_first_node_in_group("KeyLabelManager")
	if key_label_manager:
		key_label_manager.current_active_set = 1
		await get_tree().process_frame

	for i in range(1, 21):
		var set1_key = get_node_or_null("%set1_choices_key" + str(i))
		if set1_key and is_instance_valid(set1_key) and set1_key is RigidBody3D:
			set1_key.visible = true
			set1_key.process_mode = Node.PROCESS_MODE_INHERIT
			set1_key.freeze = false
			set1_key.collision_layer = 1
			set1_key.collision_mask = 1
			
			for child in set1_key.get_children():
				if child is CollisionShape3D:
					child.disabled = false

		var set2_key = get_node_or_null("%set2_choices_key" + str(i))
		if set2_key and is_instance_valid(set2_key) and set2_key is RigidBody3D:
			set2_key.visible = false
			set2_key.process_mode = Node.PROCESS_MODE_DISABLED
			set2_key.freeze = true
			set2_key.collision_layer = 0
			set2_key.collision_mask = 0
			
			for child in set2_key.get_children():
				if child is CollisionShape3D:
					child.disabled = true

	await get_tree().process_frame

	for btn in get_tree().get_nodes_in_group("RespawnButton"):
		if btn and is_instance_valid(btn):
			btn.current_set = 1
			btn.current_stage = 1
			btn.current_level = 1
			btn.close_all_sets()
			
			btn.open_set1_words()
			btn.open_set1_affixes()
			btn.open_set1_keys()
			btn.open_set1_choices()
			btn.show_inventory_panels_for_current_stage_and_set()

	await get_tree().process_frame

func _validate_username(username: String) -> String:
	if username == "":
		return "Username cannot be empty."

	if username.length() < 3:
		return "Username must be at least 3 characters long."
	if username.length() > 20:
		return "Username must not exceed 20 characters."

	var regex = RegEx.new()
	regex.compile("^[A-Za-z0-9_-]+$")
	if not regex.search(username):
		return "Username can only contain letters, numbers, underscores, and hyphens."

	var banned_words = ["tite", "admin", "moderator", "gm", "dev", "support"]
	for word in banned_words:
		if word.to_lower() in username.to_lower():
			return "That username is not allowed."

	return ""

func _reset_respawn_buttons():
	for btn in get_tree().get_nodes_in_group("RespawnButton"):
		if btn and is_instance_valid(btn) and btn.has_method("restore_set_from_save"):
			btn.current_set = 1
			btn.restore_set_from_save()

func _on_load_btn_pressed() -> void:
	if selected_slot_for_load == -1:
		push_warning("No slot selected to load.")
		return
	
	var profile = GameSaveManager.load_profile(selected_slot_for_load)
	if profile.is_empty() or not profile.has("username"):
		push_warning("Invalid or empty profile data.")
		return
	
	GameSaveManager.save_current_slot(selected_slot_for_load)
	GameSaveManager.load_game_data(selected_slot_for_load)
	
	# 🔹 Load the saved set number from the selected slot
	var saved_set = GameSaveManager.load_current_set()
	var loaded_set = saved_set if saved_set > 0 else 1
	
	update_slot_display()
	start_game.visible = false
	load_profile.visible = false
	in_game_ui.visible = true
	
	# 🔹 Set active character
	if profile.get("character", "") == "noah":
		set_active_player(player_noah)
	elif profile.get("character", "") == "naomi":
		set_active_player(player_naomi)
	else:
		push_warning("Unknown character in profile: %s" % str(profile.get("character", "")))
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	_close_all_portals_in_scene()
	
	await get_tree().process_frame
	
	_restore_portal_states_from_save()
	
	# 🔹 CRITICAL: Spawn the correct set with saved shuffle positions
	var spawner = get_tree().get_first_node_in_group("SetSpawnButton")
	if spawner:
		# Set the spawner's internal state to match loaded set
		spawner.current_active_set = loaded_set
		
		# Spawn the appropriate set (will load saved shuffle automatically)
		if loaded_set == 1:
			await spawner._spawn_set1()
		else:
			await spawner._spawn_set2()
		
		print("✅ Loaded Set %d with saved shuffle positions for Slot %d" % [loaded_set, selected_slot_for_load])
	else:
		push_warning("⚠️ SetSpawnButton not found! Items will not spawn correctly.")
	
	# 🧩 Timer loading logic removed — now handled in Area3D
	
	call_deferred("_sync_key_label_manager_on_load")
	
	call_deferred("_reset_respawn_buttons_from_loaded_slot")
	
	await get_tree().process_frame
	call_deferred("_refresh_stage3_state_on_load")
	
	hide_selection_screen()
	
	var game_data = GameSaveManager.game_data
	profile["stage"] = GameSaveManager.load_current_stage()
	profile["level"] = GameSaveManager.load_current_level()
	profile["points"] = int(game_data.get("game_manager_data", {}).get("total_points", 0))
	
	profile_selected.emit(profile)
	
	print("📂 Game loaded successfully - Slot: %d, Set: %d, Stage: %d, Level: %d" % [selected_slot_for_load, loaded_set, profile["stage"], profile["level"]])

func _close_all_portals_in_scene() -> void:
	var portals_to_close = [
		%s1_level1_checkpoint,
		%s1_level2_checkpoint,
		%s2_level1_checkpoint,
		%s2_level2_checkpoint,
		%s3_level1_checkpoint,
		%s3_level2_checkpoint,
		%s2_toLayer2,
		%s2_toLayer3,
		%s2_toLayer4,
		%s2_toLayer5,
		%s2_toLayer6,
		%s3_toLayer2,
		%s3_toLayer3,
		%s3_toLayer4,
		%s3_toLayer5,
		%s3_toLayer6
	]
	
	for portal in portals_to_close:
		if portal and portal is Area3D:
			portal.visible = false
			portal.monitoring = false
			portal.monitorable = false
			if "is_unlocked" in portal:
				portal.is_unlocked = false
			if "activated" in portal:
				portal.activated = false

func _restore_portal_states_from_save() -> void:
	var portal_data = GameSaveManager.load_portal_unlocks()
	var s1_unlocked = portal_data["s1"]
	var s2_unlocked = portal_data["s2"]
	var s3_unlocked = portal_data["s3"]
	
	if s1_unlocked[0] and %s1_level1_checkpoint:
		%s1_level1_checkpoint.visible = true
		%s1_level1_checkpoint.monitoring = true
		if %s1_level1_checkpoint.has_method("unlock"):
			%s1_level1_checkpoint.unlock()
	
	if s1_unlocked[1] and %s1_level2_checkpoint:
		%s1_level2_checkpoint.visible = true
		%s1_level2_checkpoint.monitoring = true
		if %s1_level2_checkpoint.has_method("unlock"):
			%s1_level2_checkpoint.unlock()
	
	if s2_unlocked[0] and %s2_level1_checkpoint:
		%s2_level1_checkpoint.visible = true
		%s2_level1_checkpoint.monitoring = true
		if %s2_level1_checkpoint.has_method("unlock"):
			%s2_level1_checkpoint.unlock()
	
	if s2_unlocked[1] and %s2_level2_checkpoint:
		%s2_level2_checkpoint.visible = true
		%s2_level2_checkpoint.monitoring = true
		if %s2_level2_checkpoint.has_method("unlock"):
			%s2_level2_checkpoint.unlock()
	
	if s3_unlocked[0] and %s3_level1_checkpoint:
		%s3_level1_checkpoint.visible = true
		%s3_level1_checkpoint.monitoring = true
		if %s3_level1_checkpoint.has_method("unlock"):
			%s3_level1_checkpoint.unlock()
	
	if s3_unlocked[1] and %s3_level2_checkpoint:
		%s3_level2_checkpoint.visible = true
		%s3_level2_checkpoint.monitoring = true
		if %s3_level2_checkpoint.has_method("unlock"):
			%s3_level2_checkpoint.unlock()

func _sync_key_label_manager_on_load():
	var saved_set = GameSaveManager.load_current_set()
	var key_label_manager = get_tree().get_first_node_in_group("KeyLabelManager")
	
	if key_label_manager:
		key_label_manager.hide_set(1)
		key_label_manager.hide_set(2)
		
		if saved_set == 2:
			key_label_manager.current_active_set = 2
			key_label_manager.show_set(2)
		else:
			key_label_manager.current_active_set = 1
			key_label_manager.show_set(1)

func _refresh_stage3_state_on_load():
	var s3_manager = get_tree().get_first_node_in_group("Stage3Manager")
	if s3_manager and s3_manager.has_method("refresh_chest_states"):
		s3_manager.refresh_chest_states()
	
	var saved_set = GameSaveManager.load_current_set()
	var saved_stage = GameSaveManager.load_current_stage()
	
	if saved_stage == 3:
		_restore_stage3_keys_on_load(saved_set)

func _restore_stage3_keys_on_load(active_set: int):
	await get_tree().process_frame
	
	for i in range(1, 21):
		var key = get_node_or_null("%set1_choices_key" + str(i))
		var spawn_point = get_node_or_null("%set1_choices_spawn_key" + str(i))
		
		if key and key is RigidBody3D and spawn_point:
			var is_used = GameSaveManager.is_key_used(i, 1)
			
			key.freeze = true
			key.global_position = spawn_point.global_position
			key.global_rotation = Vector3.ZERO
			key.linear_velocity = Vector3.ZERO
			key.angular_velocity = Vector3.ZERO
			
			await get_tree().physics_frame
			
			if is_used:
				key.visible = false
				key.freeze = true
				key.process_mode = Node.PROCESS_MODE_DISABLED
				key.collision_layer = 0
				key.collision_mask = 0
				key.sleeping = true
				
				if "is_used" in key:
					key.is_used = true
				key.set_meta("is_used", true)
				
				for child in key.get_children():
					if child is CollisionShape3D:
						child.disabled = true
			else:
				if "is_used" in key:
					key.is_used = false
				if key.has_meta("is_used"):
					key.remove_meta("is_used")
				
				if active_set == 1:
					key.visible = true
					key.freeze = false
					key.process_mode = Node.PROCESS_MODE_INHERIT
					key.collision_layer = 1
					key.collision_mask = 1
					key.sleeping = false
					
					for child in key.get_children():
						if child is CollisionShape3D:
							child.disabled = false
				else:
					key.visible = false
					key.freeze = true
					key.process_mode = Node.PROCESS_MODE_DISABLED
					key.collision_layer = 0
					key.collision_mask = 0
					
					for child in key.get_children():
						if child is CollisionShape3D:
							child.disabled = true
	
	for i in range(1, 21):
		var key = get_node_or_null("%set2_choices_key" + str(i))
		var spawn_point = get_node_or_null("%set2_choices_spawn_key" + str(i))
		
		if key and key is RigidBody3D and spawn_point:
			var is_used = GameSaveManager.is_key_used(i, 2)
			
			key.freeze = true
			key.global_position = spawn_point.global_position
			key.global_rotation = Vector3.ZERO
			key.linear_velocity = Vector3.ZERO
			key.angular_velocity = Vector3.ZERO
			
			await get_tree().physics_frame
			
			if is_used:
				key.visible = false
				key.freeze = true
				key.process_mode = Node.PROCESS_MODE_DISABLED
				key.collision_layer = 0
				key.collision_mask = 0
				key.sleeping = true
				
				if "is_used" in key:
					key.is_used = true
				key.set_meta("is_used", true)
				
				for child in key.get_children():
					if child is CollisionShape3D:
						child.disabled = true
			else:
				if "is_used" in key:
					key.is_used = false
				if key.has_meta("is_used"):
					key.remove_meta("is_used")
				
				if active_set == 2:
					key.visible = true
					key.freeze = false
					key.process_mode = Node.PROCESS_MODE_INHERIT
					key.collision_layer = 1
					key.collision_mask = 1
					key.sleeping = false
					
					for child in key.get_children():
						if child is CollisionShape3D:
							child.disabled = false
				else:
					key.visible = false
					key.freeze = true
					key.process_mode = Node.PROCESS_MODE_DISABLED
					key.collision_layer = 0
					key.collision_mask = 0
					
					for child in key.get_children():
						if child is CollisionShape3D:
							child.disabled = true

func _reset_respawn_buttons_from_loaded_slot():
	for btn in get_tree().get_nodes_in_group("RespawnButton"):
		if btn and is_instance_valid(btn) and btn.has_method("restore_set_from_save"):
			btn.restore_set_from_save()


func _on_delete_btn_pressed() -> void:
	if selected_slot_for_load == -1:
		return
	GameSaveManager.delete_profile(selected_slot_for_load)
	load_profile.visible = false
	slot_selection.visible = true
	selected_slot_for_load = -1
	update_slot_display()

func set_active_player(player: Node) -> void:
	if player_naomi:
		player_naomi.set_process_mode(Node.PROCESS_MODE_DISABLED)
		player_naomi.visible = false
		if player_naomi.has_signal("healthChanged"):
			if player_naomi.healthChanged.is_connected(_on_player_health_changed):
				player_naomi.healthChanged.disconnect(_on_player_health_changed)

	if player_noah:
		player_noah.set_process_mode(Node.PROCESS_MODE_DISABLED)
		player_noah.visible = false
		if player_noah.has_signal("healthChanged"):
			if player_noah.healthChanged.is_connected(_on_player_health_changed):
				player_noah.healthChanged.disconnect(_on_player_health_changed)

	active_player = player
	active_player.visible = true
	active_player.set_process_mode(Node.PROCESS_MODE_INHERIT)

	var new_camera = active_player.get_node_or_null("Gimbal/Camera3D")
	if new_camera:
		new_camera.current = true

	load_player_health()

	if active_player.has_signal("healthChanged"):
		active_player.healthChanged.connect(_on_player_health_changed.bind(active_player))

	restore_checkpoint()


func load_player_health():
	var health_data = GameSaveManager.load_player_health()
	if not active_player or not heart_container:
		return

	active_player.maxHealth = health_data.maxHealth
	active_player.currentHealth = health_data.currentHealth

	var current_heart_count = heart_container.get_child_count()
	if current_heart_count != health_data.maxHealth:
		heart_container.setMaxHearts(health_data.maxHealth)

	heart_container.updateHearts(health_data.currentHealth)


func _on_player_health_changed(new_health: int, player: Node):
	if player and heart_container:
		heart_container.updateHearts(new_health)
		GameSaveManager.save_player_health(player.currentHealth, player.maxHealth)


func restore_checkpoint():
	var stage: int = GameSaveManager.load_current_stage()
	var level: int = GameSaveManager.load_current_level()
	var main_node = get_tree().get_first_node_in_group("Main")
	if not main_node:
		return
	var checkpoint: Node3D = main_node.get_checkpoint_spawn(stage, level)
	if active_player:
		if checkpoint:
			active_player.global_position = checkpoint.global_position
		elif main_node.default_spawn:
			active_player.global_position = main_node.default_spawn.global_position


func hide_selection_screen(): visible = false; set_process_mode(Node.PROCESS_MODE_DISABLED)
func show_selection_screen():
	visible = true
	set_process_mode(Node.PROCESS_MODE_INHERIT)

	slot_selection.visible = true
	create_profile.visible = false
	load_profile.visible = false
	start_game.visible = false
	in_game_ui.visible = false
	reset_character_selection()
	update_slot_display()


func update_slot_display():
	var slots = [slot_1, slot_2, slot_3, slot_4]
	for i in range(4):
		var slot_num = i + 1
		if GameSaveManager.has_profile(slot_num):
			var profile = GameSaveManager.load_profile(slot_num)
			if profile and profile.has("username") and profile.has("character"):
				slots[i].text = "%s (%s)" % [profile["username"], profile["character"].capitalize()]
			else:
				slots[i].text = "Corrupted Slot"
		else:
			slots[i].text = "Empty Slot"


func display_profile_info():
	if selected_slot_for_load == -1:
		return
	var profile = GameSaveManager.load_profile(selected_slot_for_load)
	if not profile or not profile.has("username"):
		return
	load_btn.text = "Load %s (%s)" % [profile["username"], profile["character"].capitalize()]
	delete_btn.text = "Delete %s" % profile["username"]

func _on_upload_btn_pressed() -> void:
	start_game.visible = false
	leaderboard_panel.visible = true
	var firebase = get_node_or_null("/root/GameFirebaseManager")
	if not firebase:
		return
	if not firebase.is_connected_to_internet:
		firebase.check_internet_connection()
		return
	firebase.upload_all_saves()
	await firebase.firebase_upload_done
	await leaderboard_panel.refresh_leaderboard()


func _sort_by_points(a: Dictionary, b: Dictionary) -> bool:
	return a["total_points"] > b["total_points"]


func _display_top(scores: Array) -> void:
	var top_labels = [top1_label, top2_label, top3_label]
	for i in range(min(3, scores.size())):
		var entry = scores[i]
		top_labels[i].text = "%d. %s (%s) - %d pts" % [
			i + 1,
			entry["username"],
			entry["character"].capitalize(),
			entry["total_points"]
		]
	for i in range(scores.size(), 3):
		top_labels[i].text = "-"


func _show_popup(message: String) -> void:
	var popup := Control.new()
	popup.name = "SmoothPopup"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(popup)

	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(400, 100)
	panel.modulate = Color(1, 1, 1, 0)
	panel.scale = Vector2(0.9, 0.9)
	panel.position = Vector2(220, 110)
	popup.add_child(panel)

	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 20)
	label.add_theme_color_override("font_color", Color(1, 1, 1))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("outline_size", 2)
	label.anchor_left = 0
	label.anchor_top = 0
	label.anchor_right = 1
	label.anchor_bottom = 1
	panel.add_child(label)

	var shadow := ColorRect.new()
	shadow.color = Color(0, 0, 0, 0.25)
	shadow.size = panel.custom_minimum_size
	shadow.position = Vector2(4, 4)
	panel.add_child(shadow)
	panel.move_child(shadow, 0)

	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
	tween.tween_property(panel, "scale", Vector2(1, 1), 0.25).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(2.5)
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_property(panel, "scale", Vector2(0.9, 0.9), 0.3)
	tween.tween_callback(Callable(popup, "queue_free"))


func _on_exit_btn_pressed() -> void:
	%Main_Menu_Buttons.visible = true
	%Start_Game.visible = false
