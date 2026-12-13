extends BaseCheckpoint

@onready var enemy_unique_name = %s2_enemy1
@onready var checkpoint_spawn = %Stage2_Level3_Spawn
@onready var timer_label := get_node("%Timer")

func _ready():
	stage = 2
	level = 3
	super._ready()

func on_checkpoint_reached(body: Node3D):
	# Panel updates
	%LabelTexture.update_label_visibility()
	
	# 🕒 Timer Management - Resume or Load Saved State
	print("🎮 Checkpoint reached — handling timer...")
	
	# Get the TimerLabel node (fallback if not assigned)
	var timer_label = get_tree().get_first_node_in_group("TimerLabel")
	if not timer_label:
		push_warning("⚠️ TimerLabel not found in scene or not in group 'TimerLabel'!")
		return

	var current_slot = GameSaveManager.get_current_slot()
	timer_label.resume_or_show_saved(current_slot)


	# ✅ Load saved timer for this slot if it exists
	if GameSaveManager.has_saved_timer_state(current_slot):
		print("⏱️ Found saved timer for slot ", current_slot)
		var saved_data = GameSaveManager.load_timer_state(current_slot)
		
		# Apply loaded time
		timer_label.time_left = saved_data.get("time_left", 480.0)
		timer_label.countdown_seconds = saved_data.get("countdown_seconds", 480.0)
		timer_label.timer_completed = saved_data.get("timer_completed", false)
		timer_label.update_label()

		# Resume only if it was active
		if saved_data.get("timer_active", false) and not timer_label.timer_completed:
			timer_label.timer_active = true
			print("▶️ Timer resumed at %.1f seconds" % timer_label.time_left)
		else:
			timer_label.timer_active = false
			print("⏸️ Timer paused at %.1f seconds" % timer_label.time_left)
	else:
		# No saved timer — start fresh
		print("⏱️ No saved timer for slot ", current_slot, " — starting new 480s timer")
		timer_label.start_timer(480.0)


		if timer_label and timer_label.has_method("refresh_spawn_on_timer_end"):
			timer_label.refresh_spawn_on_timer_end()
	
	# Activate enemy patrol
	if enemy_unique_name:
		enemy_unique_name.should_patrol = true
	
	# 🔹 Show collected/answered panels based on set
	if has_set1_affixes():
		%s2_answered_inv_panel_set1.visible = true
		%s2_answered_inv_panel_set2.visible = false
		%s2_collected_inv_panel_set1.visible = false
	elif has_set2_affixes():
		%s2_answered_inv_panel_set2.visible = true
		%s2_answered_inv_panel_set1.visible = false
		%s2_collected_inv_panel_set2.visible = false
	
	# Update respawn position
	var original_spawn = get_node_or_null("%Stage1_Level1_Spawn")
	if original_spawn and checkpoint_spawn:
		original_spawn.global_position = checkpoint_spawn.global_position

# -------------------------------------------------------
# 🔹 Checks for collected affixes (Set 1 and Set 2)
# -------------------------------------------------------
func has_set1_affixes() -> bool:
	for i in range(1, 21):
		var affix = get_node_or_null("%set1_inv_affix" + str(i))
		if affix and affix.visible:
			return true
	return false

func has_set2_affixes() -> bool:
	for i in range(1, 21):
		var affix = get_node_or_null("%set2_inv_affix" + str(i))
		if affix and affix.visible:
			return true
	return false
