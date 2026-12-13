extends Area3D

@onready var popup_manager = get_node("%Popups")

func _on_body_entered(body):
	if not body.is_in_group("Player"):
		return
	
	%Level3_Controls.visible = true
	popup_manager.ShowSet2_Question(1)
	print("🎮 Player entered area — handling timer...")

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
