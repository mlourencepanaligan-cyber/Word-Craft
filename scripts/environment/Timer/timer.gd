extends Label

# -----------------------------
# Timer State
# -----------------------------
var time_left: float = 480.0
var countdown_seconds: float = 480.0  # Default 8 minutes
var timer_active: bool = false
var timer_completed: bool = false
var previous_bonus: int = 0  # Track previous bonus for display

@onready var Stage1_Level3_Spawn = %Stage1_Level3_Spawn  
@onready var Stage2_Level3_Spawn = %Stage2_Level3_Spawn 
@onready var Stage3_Level3_Spawn = %Stage3_Level3_Spawn 

# -----------------------------
# Process Countdown
# -----------------------------
func _process(delta: float) -> void:
	if timer_active:
		time_left -= delta
		if time_left <= 0:
			time_left = 0
			timer_active = false
			_time_up()
		update_label()
		
		# Optional: save every 5 seconds
		if int(time_left) % 5 == 0:
			save_timer_state()

# -----------------------------
# Update Label
# -----------------------------
func update_label() -> void:
	var minutes = int(time_left) / 60
	var seconds = int(time_left) % 60
	var time_text = str(minutes).pad_zeros(2) + ":" + str(seconds).pad_zeros(2)
	
	text = time_text 

# -----------------------------
# Start / Resume Timer
# -----------------------------
func start_timer(seconds: float = -1.0) -> void:
	if timer_completed:
		print("⏱️ Timer already completed - not restarting")
		update_label()
		return
	
	if seconds > 0:
		time_left = seconds
	timer_active = true
	previous_bonus = GameManager.bonus_points
	update_label()
	save_timer_state()
	print("▶️ Timer started: %.1fs" % time_left)

func pause_timer() -> void:
	timer_active = false
	print("⏸️ Timer paused at %.1fs" % time_left)

func stop_timer() -> void:
	timer_active = false
	time_left = countdown_seconds
	timer_completed = true
	update_label()
	save_timer_state()
	print("⏹️ Timer stopped and marked completed")

func show_time(value: float) -> void:
	time_left = value
	timer_active = false
	update_label()
	print("⏱️ Timer displayed at %.1fs (paused)" % time_left)

func set_time_left(value: float) -> void:
	time_left = value
	update_label()

# -----------------------------
# Save / Load Timer State
# -----------------------------
func save_timer_state(slot: int = -1) -> void:
	if slot == -1:
		slot = GameSaveManager.get_current_slot()
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_timer_state(time_left, timer_active, timer_completed, slot)
		print("⏱️ Timer saved for slot %d: %.1fs remaining, active: %s" % [slot, time_left, timer_active])

func load_timer_state(slot: int = -1) -> bool:
	if slot == -1:
		slot = GameSaveManager.get_current_slot()
	if GameSaveManager.has_saved_timer_state(slot):
		var data = GameSaveManager.load_timer_state(slot)
		time_left = data.get("time_left", 480.0)
		timer_active = data.get("timer_active", false)
		timer_completed = data.get("timer_completed", false)
		countdown_seconds = data.get("countdown_seconds", 480.0)
		update_label()
		print("⏱️ Timer loaded from slot %d: %.1fs, active: %s, completed: %s" % [slot, time_left, timer_active, timer_completed])
		return true
	return false

# -----------------------------
# Handle Time-Up Logic (FIXED)
# -----------------------------
# -----------------------------
# Handle Time-Up Logic (Auto Respawn + Reset Timer + +30 Bonus)
# -----------------------------
func _time_up() -> void:
	save_timer_state()  # Save completion
	var players = get_tree().get_nodes_in_group("Player")
	if players.is_empty():
		push_warning("No players found in 'Player' group.")
		return

	# Get current stage
	var current_stage = 1
	if typeof(GameSaveManager) != TYPE_NIL and GameSaveManager.has_method("load_current_stage"):
		current_stage = GameSaveManager.load_current_stage()
	
	var spawn_position: Node3D = null
	match current_stage:
		1: spawn_position = Stage1_Level3_Spawn
		2: spawn_position = Stage2_Level3_Spawn
		3: spawn_position = Stage3_Level3_Spawn

	if not spawn_position:
		push_warning("⚠️ No valid spawn point found for stage %d" % current_stage)
		return

	# Respawn logic
	for player in players:
		if not player:
			continue
		player.global_position = spawn_position.global_position
		player.velocity = Vector3.ZERO
		if player.has_method("reset_player_state"):
			player.reset_player_state()
		else:
			player.is_dying = false
			player.is_recovering = false
			player.is_invincible = false
	
	# ✅ Reset timer to 8 minutes
	time_left = 480.0
	countdown_seconds = 480.0
	timer_active = true
	timer_completed = false

	# ✅ Give +30 bonus points
	GameManager.bonus_points += 30

	# ✅ Save updates
	update_label()
	save_timer_state()
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

	# ✅ Optional popup feedback
	_show_bonus_award_popup(30)

	print("⏰ Timer ended — respawned at Stage %d Level 3, timer reset to 8 mins, +30 bonus points!" % current_stage)


# -----------------------------
# Bonus Logic
# -----------------------------
func register_timer_reset() -> void:
	var old_bonus = GameManager.bonus_points
	GameManager.reset_count += 1
	match GameManager.reset_count:
		1: GameManager.bonus_points = 30
		2: GameManager.bonus_points = 10
		_: GameManager.bonus_points = 0
	
	if GameManager.bonus_points < old_bonus:
		_show_bonus_drop_popup(old_bonus, GameManager.bonus_points)
	previous_bonus = GameManager.bonus_points
	update_label()
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()
	save_timer_state()

# -----------------------------
# Reset Timer / Stage Completion
# -----------------------------
func stop_and_reset_timer() -> void:
	timer_active = false
	timer_completed = true
	time_left = countdown_seconds
	update_label()
	save_timer_state()
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()
	print("⏱️ Timer stopped and completed")

func reset_timer_for_new_stage() -> void:
	timer_active = false
	timer_completed = false
	time_left = countdown_seconds
	update_label()
	save_timer_state()
	print("⏱️ Timer reset for new stage")

# -----------------------------
# Popup notification for bonus DROP (when timer resets)
# -----------------------------
func _show_bonus_drop_popup(old_value: int, new_value: int) -> void:
	var message = ""
	if new_value > 0:
		message = "Bonus Points Dropped!\n%d → %d" % [old_value, new_value]
	else:
		message = "Bonus Points Lost!\n%d → 0" % old_value
	
	var popup := Control.new()
	popup.name = "BonusDropPopup"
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

func resume_or_show_saved(slot: int):
	if typeof(GameSaveManager) == TYPE_NIL:
		print("⚠️ GameSaveManager not available")
		return
	
	if GameSaveManager.has_saved_timer_state(slot):
		var saved_data = GameSaveManager.load_timer_state(slot)
		time_left = saved_data.get("time_left", 480.0)
		countdown_seconds = saved_data.get("countdown_seconds", 480.0)
		timer_completed = saved_data.get("timer_completed", false)
		update_label()
		
		if saved_data.get("timer_active", false) and not timer_completed:
			timer_active = true
			print("▶️ Timer resumed at %.1f seconds" % time_left)
		else:
			timer_active = false
			print("⏸️ Timer paused at %.1f seconds" % time_left)
	else:
		# No saved timer, start fresh
		time_left = 480.0
		countdown_seconds = 480.0
		timer_completed = false
		timer_active = true
		update_label()
		print("⏱️ No saved timer found — starting fresh 480s timer")

# -----------------------------
# Convert remaining time to bonus points
# -----------------------------
func award_time_bonus() -> void:
	if time_left <= 0:
		return
	
	# Convert remaining time to points (1 second = 1 point)
	var time_bonus = int(time_left)
	GameManager.bonus_points += time_bonus
	
	# Optional popup for visual feedback
	_show_bonus_award_popup(time_bonus)
	
	print("⏱️ Time Bonus Awarded: +%d (Remaining: %.1fs)" % [time_bonus, time_left])
	
	# Save updates
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

# -----------------------------
# Popup notification for bonus AWARD (when stage completes)
# -----------------------------
func _show_bonus_award_popup(points: int) -> void:
	var message = "🎉 Stage Complete!\n+%d Bonus Points!" % points
	
	var popup := Control.new()
	popup.name = "BonusAwardPopup"
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(popup)
	
	var panel := Panel.new()
	panel.custom_minimum_size = Vector2(450, 120)
	panel.modulate = Color(1, 1, 1, 0)
	panel.scale = Vector2(0.8, 0.8)
	panel.position = Vector2(200, 100)
	popup.add_child(panel)
	
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color(1, 0.843, 0))  # Gold
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("outline_size", 3)
	label.anchor_left = 0
	label.anchor_top = 0
	label.anchor_right = 1
	label.anchor_bottom = 1
	panel.add_child(label)
	
	var shadow := ColorRect.new()
	shadow.color = Color(0, 0, 0, 0.3)
	shadow.size = panel.custom_minimum_size
	shadow.position = Vector2(5, 5)
	panel.add_child(shadow)
	panel.move_child(shadow, 0)
	
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(panel, "scale", Vector2(1.1, 1.1), 0.3).set_trans(Tween.TRANS_BOUNCE)
	tween.tween_interval(3.0)
	tween.tween_property(panel, "modulate:a", 0.0, 0.4)
	tween.tween_property(panel, "scale", Vector2(0.8, 0.8), 0.4)
	tween.tween_callback(Callable(popup, "queue_free"))

# -----------------------------
# Refresh spawn based on current stage and level
# -----------------------------
func refresh_spawn_on_timer_end() -> void:
	var stage = GameSaveManager.load_current_stage()
	var level = GameSaveManager.load_current_level()
	var spawn_position: Node3D = null

	match stage:
		1:
			if level == 3 and is_instance_valid(Stage1_Level3_Spawn):
				spawn_position = Stage1_Level3_Spawn
		2:
			if level == 3 and is_instance_valid(Stage2_Level3_Spawn):
				spawn_position = Stage2_Level3_Spawn
		3:
			if level == 3 and is_instance_valid(Stage3_Level3_Spawn):
				spawn_position = Stage3_Level3_Spawn

	if spawn_position:
		var players = get_tree().get_nodes_in_group("Player")
		for player in players:
			if player:
				player.global_position = spawn_position.global_position
				player.velocity = Vector3.ZERO
				if player.has_method("reset_player_state"):
					player.reset_player_state()
		print("✅ Player respawned at Level 3 spawn for Stage %d" % stage)
	else:
		push_warning("⚠️ No valid Level 3 spawn found for Stage %d" % stage)
