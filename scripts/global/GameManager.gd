extends Node

# Stage 1 variables
var s1_wordPoints = 0
var s1_noCollectedWord = 0
var s1_questionPoints = 0 
var s1_noCorrectAns = 0

# Stage 2 variables
var s2_affixPoints = 0
var s2_noCollectedAffix = 0
var s2_questionPoints = 0 
var s2_noCorrectAns = 0

# Stage 3 variables
var s3_keyPoints = 0
var s3_noCollectedKey = 0
var s3_questionPoints = 0   
var s3_noCorrectAns = 0

# Bonus tracking
var reset_count = 0
var bonus_points = 0

# Reference to SaveSystem (will be set when found)
var save_system_ref = null

func _ready():
	# Find SaveSystem in the scene tree
	find_save_system()

func find_save_system():
	# Method 1: If SaveSystem is autoload
	if has_node("/root/SaveSystem"):
		save_system_ref = get_node("/root/SaveSystem")
		print("SaveSystem found via autoload")
		return
	
	# Method 2: Find in current scene
	save_system_ref = get_tree().get_first_node_in_group("save_system")
	if save_system_ref:
		print("SaveSystem found in scene")
		return
	
	# Method 3: Search the entire tree
	save_system_ref = find_node_recursive(get_tree().root, "SaveSystem")
	if save_system_ref:
		print("SaveSystem found in tree")
		return
	
	print("Warning: SaveSystem not found!")

func find_node_recursive(node: Node, target_name: String) -> Node:
	if node.name == target_name:
		return node
	
	for child in node.get_children():
		var result = find_node_recursive(child, target_name)
		if result:
			return result
	
	return null

# Helper function to auto-save after changes
func auto_save():
	if save_system_ref and save_system_ref.has_method("save_game_data"):
		save_system_ref.save_game_data()
	else:
		print("Warning: Cannot auto-save, SaveSystem reference not found")

# ======================
# Stage 1 functions
# ======================
func add_wordPoints():
	s1_wordPoints += 10
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s1_noCollectedWord():
	s1_noCollectedWord += 1
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s1_questionPoints():
	s1_questionPoints += 15
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s1_noCorrectAns():
	var was_below_10 = s1_noCorrectAns < 10
	s1_noCorrectAns += 1

	# Award bonus once when reaching 10/10
	if was_below_10 and s1_noCorrectAns == 10:
		var stage_bonus = 0
		if reset_count == 0:
			stage_bonus = 60
		else:
			stage_bonus = 30
		
		bonus_points += stage_bonus
		print("🎉 Stage 1 Complete! +%d bonus (Total: %d)" % [stage_bonus, bonus_points])

		var timer_label = get_tree().get_first_node_in_group("TimerLabel")
		if timer_label:
			if timer_label:
				if timer_label.has_method("_show_bonus_award_popup"):
					timer_label._show_bonus_award_popup(stage_bonus)
				if timer_label.has_method("award_time_bonus"):
					timer_label.award_time_bonus()   # ⏱️ convert remaining time to bonus points
				if timer_label.has_method("stop_and_reset_timer"):
					timer_label.stop_and_reset_timer()


	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()


# Notification for bonus award
func _show_bonus_awarded_notification(points: int):
	if points <= 0:
		return
	
	# Find the timer label to show notification
	var timer_label = get_tree().get_first_node_in_group("TimerLabel")
	if timer_label and timer_label.has_method("_show_bonus_award_popup"):
		timer_label._show_bonus_award_popup(points)

# ======================
# Stage 2 functions
# ======================
func add_affixPoints():
	s2_affixPoints += 15
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s2_noCollectedAffix():
	s2_noCollectedAffix += 1
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s2_questionPoints():
	s2_questionPoints += 20
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s2_noCorrectAns():
	var was_below_10 = s2_noCorrectAns < 10
	s2_noCorrectAns += 1

	if was_below_10 and s2_noCorrectAns == 10:
		var stage_bonus = 0
		if reset_count == 0:
			stage_bonus = 60
		else:
			stage_bonus = 30
		
		bonus_points += stage_bonus
		print("🎉 Stage 2 Complete! +%d bonus (Total: %d)" % [stage_bonus, bonus_points])

		var timer_label = get_tree().get_first_node_in_group("TimerLabel")
		if timer_label:
			if timer_label.has_method("_show_bonus_award_popup"):
				timer_label._show_bonus_award_popup(stage_bonus)
			if timer_label.has_method("award_time_bonus"):
				timer_label.award_time_bonus()  
			if timer_label.has_method("stop_and_reset_timer"):
				timer_label.stop_and_reset_timer()

	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

# ======================
# Stage 3 functions
# ======================
func add_keyPoints():
	s3_keyPoints += 20
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s3_noCollectedKey():
	s3_noCollectedKey += 1
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s3_questionPoints():
	s3_questionPoints += 25
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func add_s3_noCorrectAns():
	var was_below_20 = s3_noCorrectAns < 20
	s3_noCorrectAns += 1

	if was_below_20 and s3_noCorrectAns == 20:
		var stage_bonus = 0
		if reset_count == 0:
			stage_bonus = 60
		else:
			stage_bonus = 30
		
		bonus_points += stage_bonus
		print("🎉 Stage 3 Complete! +%d bonus (Total: %d)" % [stage_bonus, bonus_points])

		var timer_label = get_tree().get_first_node_in_group("TimerLabel")
		if timer_label:
			if timer_label.has_method("_show_bonus_award_popup"):
				timer_label._show_bonus_award_popup(stage_bonus)
			if timer_label.has_method("award_time_bonus"):
				timer_label.award_time_bonus()
			if timer_label.has_method("stop_and_reset_timer"):
				timer_label.stop_and_reset_timer()

	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()


# ======================
# Reset functions
# ======================
func reset_stage1_progress():
	s1_wordPoints = 0
	s1_questionPoints = 0
	s1_noCollectedWord = 0
	s1_noCorrectAns = 0
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func reset_stage2_progress():
	s2_affixPoints = 0
	s2_questionPoints = 0
	s2_noCollectedAffix = 0
	s2_noCorrectAns = 0
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func reset_stage3_progress():
	s3_keyPoints = 0
	s3_questionPoints = 0
	s3_noCollectedKey = 0
	s3_noCorrectAns = 0
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func reset_all_progress():
	reset_stage1_progress()
	reset_stage2_progress()
	reset_stage3_progress()

	# Handle bonus logic
	reset_count += 1
	if reset_count == 1:
		bonus_points = 30
	elif reset_count == 2:
		bonus_points = 0
	else:
		bonus_points = 0  # No bonus from 3rd reset onwards
	
	print("Reset Count: ", reset_count, " | Bonus Points: ", bonus_points)
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

# ======================
# Utility functions
# ======================
func get_total_points() -> int:
	return s1_wordPoints + s2_affixPoints + s3_keyPoints + s1_questionPoints + s2_questionPoints + s3_questionPoints + bonus_points

func print_progress():
	print("=== GAME PROGRESS ===")
	print("Stage 1 - Words: ", s1_noCollectedWord, " | Word Points: ", s1_wordPoints, " | Q Points: ", s1_questionPoints, " | Correct: ", s1_noCorrectAns)
	print("Stage 2 - Affix: ", s2_noCollectedAffix, " | Affix Points: ", s2_affixPoints, " | Q Points: ", s2_questionPoints, " | Correct: ", s2_noCorrectAns)
	print("Stage 3 - Keys: ", s3_noCollectedKey, " | Key Points: ", s3_keyPoints, " | Q Points: ", s3_questionPoints, " | Correct: ", s3_noCorrectAns)
	print("Bonus Points: ", bonus_points)
	print("Total Points: ", get_total_points())
	print("===================")

func set_save_system(save_system):
	save_system_ref = save_system
	print("SaveSystem reference set manually")

func add_multiple_points(stage: int, word_pts: int = 0, question_pts: int = 0, collected: int = 0, correct: int = 0):
	match stage:
		1:
			s1_wordPoints += word_pts
			s1_questionPoints += question_pts
			s1_noCollectedWord += collected
			s1_noCorrectAns += correct
		2:
			s2_affixPoints += word_pts
			s2_questionPoints += question_pts
			s2_noCollectedAffix += collected
			s2_noCorrectAns += correct
		3:
			s3_keyPoints += word_pts
			s3_questionPoints += question_pts
			s3_noCollectedKey += collected
			s3_noCorrectAns += correct
	
	if typeof(GameSaveManager) != TYPE_NIL:
		GameSaveManager.save_game_data()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if typeof(GameSaveManager) != TYPE_NIL:
			GameSaveManager.save_game_data()

# ---------------------------------------------------------
# Called by GameSaveManager when a new profile is created
# ---------------------------------------------------------
func reset_gamemanager_for_new_profile() -> void:
	# -----------------------------
	# Stage 1 reset
	# -----------------------------
	s1_wordPoints = 0
	s1_noCollectedWord = 0
	s1_questionPoints = 0
	s1_noCorrectAns = 0

	# -----------------------------
	# Stage 2 reset
	# -----------------------------
	s2_affixPoints = 0
	s2_noCollectedAffix = 0
	s2_questionPoints = 0
	s2_noCorrectAns = 0

	# -----------------------------
	# Stage 3 reset
	# -----------------------------
	s3_keyPoints = 0
	s3_noCollectedKey = 0
	s3_questionPoints = 0
	s3_noCorrectAns = 0

	# -----------------------------
	# Bonus & reset tracking
	# -----------------------------
	reset_count = 0
	bonus_points = 0

	# -----------------------------
	# Optionally auto-save the reset state
	# -----------------------------
	if save_system_ref and save_system_ref.has_method("save_game_data"):
		save_system_ref.save_game_data()
