extends Control

@onready var s3_spawn = %s3_spawns_level1

func _ready() -> void:
	add_to_group("Stage3Manager")
	
	await get_tree().process_frame

	for i in range(1, 21):
		var is_opened_set1 = GameSaveManager.is_chest_opened(i, 1)
		var is_opened_set2 = GameSaveManager.is_chest_opened(i, 2)
		var chest_anim_path = "%chest" + str(i) + "/../../AnimationPlayer"
		var chest_anim = get_node_or_null(chest_anim_path)
		
		if chest_anim:
			if (is_opened_set1 or is_opened_set2) and chest_anim.has_animation("open"):
				chest_anim.play("open")
			elif chest_anim.has_animation("close"):
				chest_anim.play("close")

	for i in range(1, 21):
		var chest_label_set1 = get_node_or_null("%Set1_Label_Chest" + str(i))
		var chest_label_set2 = get_node_or_null("%Set2_Label_Chest" + str(i))
		var chest_btn = get_node_or_null("%chestBtn" + str(i))
		if chest_label_set1: chest_label_set1.visible = false
		if chest_label_set2: chest_label_set2.visible = false
		if chest_btn: chest_btn.visible = false

	_restore_key_states_on_load()


func _restore_key_states_on_load() -> void:
	for i in range(1, 21):
		var key_id = "set1_choices_key" + str(i)
		var key_node = get_node_or_null("%" + key_id)
		
		if key_node and key_node is RigidBody3D:
			var is_used = GameSaveManager.is_key_used(i, 1)
			
			if is_used:
				key_node.visible = false
				key_node.freeze = true
				key_node.process_mode = Node.PROCESS_MODE_DISABLED
				key_node.collision_layer = 0
				key_node.collision_mask = 0
				
				if key_node.has_meta("is_used"):
					key_node.set_meta("is_used", true)
				if "is_used" in key_node:
					key_node.is_used = true
				
				for child in key_node.get_children():
					if child is CollisionShape3D:
						child.disabled = true
	
	for i in range(1, 21):
		var key_id = "set2_choices_key" + str(i)
		var key_node = get_node_or_null("%" + key_id)
		
		if key_node and key_node is RigidBody3D:
			var is_used = GameSaveManager.is_key_used(i, 2)
			
			if is_used:
				key_node.visible = false
				key_node.freeze = true
				key_node.process_mode = Node.PROCESS_MODE_DISABLED
				key_node.collision_layer = 0
				key_node.collision_mask = 0
				
				if key_node.has_meta("is_used"):
					key_node.set_meta("is_used", true)
				if "is_used" in key_node:
					key_node.is_used = true
				
				for child in key_node.get_children():
					if child is CollisionShape3D:
						child.disabled = true


func _on_chest_btn_1_pressed(): handle_chest_interaction(1)
func _on_chest_btn_2_pressed(): handle_chest_interaction(2)
func _on_chest_btn_3_pressed(): handle_chest_interaction(3)
func _on_chest_btn_4_pressed(): handle_chest_interaction(4)
func _on_chest_btn_5_pressed(): handle_chest_interaction(5)
func _on_chest_btn_6_pressed(): handle_chest_interaction(6)
func _on_chest_btn_7_pressed(): handle_chest_interaction(7)
func _on_chest_btn_8_pressed(): handle_chest_interaction(8)
func _on_chest_btn_9_pressed(): handle_chest_interaction(9)
func _on_chest_btn_10_pressed(): handle_chest_interaction(10)
func _on_chest_btn_11_pressed(): handle_chest_interaction(11)
func _on_chest_btn_12_pressed(): handle_chest_interaction(12)
func _on_chest_btn_13_pressed(): handle_chest_interaction(13)
func _on_chest_btn_14_pressed(): handle_chest_interaction(14)
func _on_chest_btn_15_pressed(): handle_chest_interaction(15)
func _on_chest_btn_16_pressed(): handle_chest_interaction(16)
func _on_chest_btn_17_pressed(): handle_chest_interaction(17)
func _on_chest_btn_18_pressed(): handle_chest_interaction(18)
func _on_chest_btn_19_pressed(): handle_chest_interaction(19)
func _on_chest_btn_20_pressed(): handle_chest_interaction(20)

func handle_chest_interaction(chest_number: int) -> void:
	var chest_btn = get_node_or_null("%chestBtn" + str(chest_number))
	var chest_anim_path = "%chest" + str(chest_number) + "/../../AnimationPlayer"
	
	if not (chest_btn and chest_btn.visible):
		return

	for player in get_tree().get_nodes_in_group("Player"):
		if not (player and is_instance_valid(player)):
			continue

		if player.heldObject and is_instance_valid(player.heldObject):
			var held_key_name = player.heldObject.name
			
			var key_set = 0
			if held_key_name.begins_with("set1_choices_key"):
				key_set = 1
			elif held_key_name.begins_with("set2_choices_key"):
				key_set = 2
			
			if key_set == 0:
				continue
			
			var key_number_str = held_key_name.replace("set" + str(key_set) + "_choices_key", "")
			var held_key_number = int(key_number_str)
			
			var chest_label = get_node_or_null("%Set" + str(key_set) + "_Label_Chest" + str(chest_number))
			
			if not (chest_label and chest_label.visible):
				continue
			
			if held_key_number == chest_number:
				var chest_anim = get_node_or_null(chest_anim_path)
				if chest_anim and chest_anim.has_animation("open"):
					chest_anim.play("open")

				GameManager.add_s3_questionPoints()
				GameManager.add_s3_noCorrectAns()

				var used_key = player.heldObject
				
				if "is_used" in used_key:
					used_key.is_used = true
				used_key.set_meta("is_used", true)
				
				GameSaveManager.save_stage3_key_used(held_key_number, key_set)
				GameSaveManager.save_stage3_chest_state(chest_number, true, key_set)
				
				used_key.visible = false
				used_key.freeze = true
				used_key.process_mode = Node.PROCESS_MODE_DISABLED
				used_key.collision_layer = 0
				used_key.collision_mask = 0
				
				for child in used_key.get_children():
					if child is CollisionShape3D:
						child.disabled = true
				
				var current_slot = GameSaveManager.get_current_slot()
				GameSaveManager.save_game_data(current_slot)
				
				player.heldObject = null
				player.update_button_visibility()

				chest_label.visible = false
				chest_btn.visible = false

				var chest_area = get_node_or_null("%chest" + str(chest_number))
				if chest_area and chest_area is Area3D:
					chest_area.monitoring = false

				var progress_manager = get_node_or_null("../ProgressManager")
				if not progress_manager:
					progress_manager = get_node_or_null("/root/ProgressManager")
				if progress_manager and progress_manager.has_method("add_key_chest_match"):
					progress_manager.add_key_chest_match()

				return
			
			else:
				if not player.is_invincible:
					player.is_invincible = true
					player.currentHealth -= 1
					player.healthChanged.emit(player.currentHealth)

					if player.currentHealth <= 0:
						player.is_dying = true
						var restart_button = get_tree().get_first_node_in_group("RespawnButton")
						if restart_button and restart_button.has_method("restart_game_complete"):
							restart_button.restart_game_complete()
					else:
						player.is_recovering = true
						player.velocity = Vector3.ZERO
						player.animation.play("Lie_StandUp")
						await player.animation.animation_finished
						player.is_recovering = false
						await get_tree().create_timer(player.hit_cooldown_duration).timeout
						player.is_invincible = false
				return

func reset_all_chests():
	for i in range(1, 21):
		var chest_anim_path = "%chest" + str(i) + "/../../AnimationPlayer"
		var chest_anim = get_node_or_null(chest_anim_path)
		if chest_anim and chest_anim.has_animation("close"):
			chest_anim.play("close")
		
		var chest_label_set1 = get_node_or_null("%Set1_Label_Chest" + str(i))
		var chest_label_set2 = get_node_or_null("%Set2_Label_Chest" + str(i))
		var chest_btn = get_node_or_null("%chestBtn" + str(i))
		if chest_label_set1: chest_label_set1.visible = false
		if chest_label_set2: chest_label_set2.visible = false
		if chest_btn: chest_btn.visible = false
		
		var chest_area = get_node_or_null("%chest" + str(i))
		if chest_area and chest_area is Area3D:
			chest_area.monitoring = true

func refresh_chest_states() -> void:
	await get_tree().process_frame

	for i in range(1, 21):
		var is_opened_set1 = GameSaveManager.is_chest_opened(i, 1)
		var is_opened_set2 = GameSaveManager.is_chest_opened(i, 2)
		var chest_anim_path = "%chest" + str(i) + "/../../AnimationPlayer"
		var chest_anim = get_node_or_null(chest_anim_path)
		
		if chest_anim:
			if (is_opened_set1 or is_opened_set2) and chest_anim.has_animation("open"):
				chest_anim.play("open")
			elif chest_anim.has_animation("close"):
				chest_anim.play("close")
		
		var chest_area = get_node_or_null("%chest" + str(i))
		if chest_area and chest_area is Area3D:
			if (is_opened_set1 or is_opened_set2):
				chest_area.monitoring = false
			else:
				chest_area.monitoring = true

	for i in range(1, 21):
		var chest_label_set1 = get_node_or_null("%Set1_Label_Chest" + str(i))
		var chest_label_set2 = get_node_or_null("%Set2_Label_Chest" + str(i))
		var chest_btn = get_node_or_null("%chestBtn" + str(i))
		if chest_label_set1: chest_label_set1.visible = false
		if chest_label_set2: chest_label_set2.visible = false
		if chest_btn: chest_btn.visible = false

	await get_tree().process_frame
	_restore_key_states_on_load()
