extends Control
# Enemy references - add these properties
@export var target_enemy: CharacterBody3D  # Assign this in the inspector
@export var enemy_group_name: String = "enemies"  # Alternative way to find enemy

@onready var player := get_tree().get_first_node_in_group("Player")

func check_player_health():
	if player and player.currentHealth <= 0:
		# Hide the game over panel first if it's showing
		if player.has_method("hide_game_over_panel"):
			player.hide_game_over_panel()
		
		# Show game over panel and trigger game over
		if player.has_method("show_game_over_panel"):
			player.show_game_over_panel()
		
		# Wait a bit then restart
		await get_tree().create_timer(2.5).timeout
		if player.has_method("gameOver"):
			player.gameOver()

func kill_enemy():
	await get_tree().create_timer(5.0).timeout

	if player and player.has_method("get") and "animation" in player:
		var player_animation = player.animation
		if player_animation and player_animation.has_animation("Cheer"):
			player_animation.play("Cheer")
			print("Player is cheering!")

	if target_enemy and target_enemy.has_method("die"):
		target_enemy.die()
		return
#BTN

func _on_back_btn_set_2_pressed() -> void:
	%L1_Question1_Set2.visible = !%L1_Question1_Set2.visible
	%L1_RootWord1_Set2.visible = !%L1_RootWord1_Set2.visible

#______________


#Options

func _on_l_1_correct_opt_1_set_2_pressed() -> void:
	%L1_Correct_Opt1_Label_Set2.visible = !%L1_Correct_Opt1_Label_Set2.visible
	%L1_Correct_Opt2_Label_Set2.visible = false
	%L1_Wrong_Opt1_Label_Set2.visible = false
	%L1_Wrong_Opt2_Label_Set2.visible = false

	%L1_CorrectAns1_Set2.visible = !%L1_CorrectAns1_Set2.visible
	%L1_CorrectAns2_Set2.visible = false
	%L1_WrongAns1_Set2.visible = false
	%L1_WrongAns2_Set2.visible = false
	

func _on_l_1_correct_opt_2_set_2_pressed() -> void:
	%L1_Correct_Opt1_Label_Set2.visible = false
	%L1_Correct_Opt2_Label_Set2.visible = !%L1_Correct_Opt2_Label_Set2.visible
	%L1_Wrong_Opt1_Label_Set2.visible = false
	%L1_Wrong_Opt2_Label_Set2.visible = false

	%L1_CorrectAns1_Set2.visible = false
	%L1_CorrectAns2_Set2.visible = !%L1_CorrectAns2_Set2.visible
	%L1_WrongAns1_Set2.visible = false
	%L1_WrongAns2_Set2.visible = false

func _on_l_1_wrong_opt_1_set_2_pressed() -> void:
	%L1_Correct_Opt1_Label_Set2.visible = false
	%L1_Correct_Opt2_Label_Set2.visible = false
	%L1_Wrong_Opt1_Label_Set2.visible = !%L1_Wrong_Opt1_Label_Set2.visible
	%L1_Wrong_Opt2_Label_Set2.visible = false

	%L1_WrongAns1_Set2.visible = !%L1_WrongAns1_Set2.visible
	%L1_WrongAns2_Set2.visible = false
	%L1_CorrectAns1_Set2.visible = false
	%L1_CorrectAns2_Set2.visible = false

func _on_l_1_wrong_opt_2_set_2_pressed() -> void:
	%L1_Correct_Opt1_Label_Set2.visible = false
	%L1_Correct_Opt2_Label_Set2.visible = false
	%L1_Wrong_Opt1_Label_Set2.visible = false
	%L1_Wrong_Opt2_Label_Set2.visible = !%L1_Wrong_Opt2_Label_Set2.visible

	%L1_WrongAns1_Set2.visible = false
	%L1_WrongAns2_Set2.visible = !%L1_WrongAns2_Set2.visible
	%L1_CorrectAns1_Set2.visible = false
	%L1_CorrectAns2_Set2.visible = false
	
#__________________


#Answer Result
func _on_l_1_correct_ans_1_set_2_pressed() -> void:
	GameManager.add_s2_questionPoints()
	GameManager.add_s2_noCorrectAns()
	
	%set1_answered_inv_affix_blank1_Set2.visible = false
	%set1_answered_inv_affix1_Set2.visible = true
	
	%L1_Question_Set2.visible = false
	%L1_Correct_Opt1_Set2.visible = false
	%L1_Correct_Ans1_Result_Set2.visible = true
	await get_tree().create_timer(5.0).timeout
	%nextBtn1_Set2.visible = true

func _on_l_1_correct_ans_2_set_2_pressed() -> void:
	GameManager.add_s2_questionPoints()
	GameManager.add_s2_noCorrectAns()
	
	%set1_answered_inv_affix_blank2_Set2.visible = false
	%set1_answered_inv_affix2_Set2.visible = true
	
	%L1_Question_Set2.visible = false
	%L1_Correct_Opt2_Set2.visible = false
	%L1_Correct_Ans2_Result_Set2.visible = true
	await get_tree().create_timer(5.0).timeout
	%nextBtn2_Set2.visible = true

func _on_l_1_wrong_ans_1_set_2_pressed() -> void:
	%L1_Question_Set2.visible = false
	%L1_Wrong_Ans1_Result_Set2.visible = true
	%L1_Wrong_Opt1_Label_Set2.visible = false
	
	if player:
		player.currentHealth -= 1
		if player.currentHealth < 0:
			player.currentHealth = 0
		player.healthChanged.emit(player.currentHealth)
		
	check_player_health()
	
	await get_tree().create_timer(2.0).timeout
	%L1_Question_Set2.visible = true
	%L1_Wrong_Ans1_Result_Set2.visible = false
	%L1_Wrong_Opt1_Set2.visible = false
	%L1_WrongAns1_Set2.visible = false

func _on_l_1_wrong_ans_2_set_2_pressed() -> void:
	%L1_Question_Set2.visible = false
	%L1_Wrong_Ans2_Result_Set2.visible = true
	%L1_Wrong_Opt2_Label_Set2.visible = false
	
	if player:
		player.currentHealth -= 1
		if player.currentHealth < 0:
			player.currentHealth = 0
		player.healthChanged.emit(player.currentHealth)
		
	check_player_health()

	await get_tree().create_timer(2.0).timeout
	%L1_Question_Set2.visible = true
	%L1_Wrong_Ans2_Result_Set2.visible = false
	%L1_Wrong_Opt2_Set2.visible = false
	%L1_WrongAns2_Set2.visible = false

#nextBtn

func _on_next_btn_1_set_2_pressed() -> void:
	%L1_Question_Set2.visible = true
	%L1_Correct_Ans1_Result_Set2.visible = false
	%L1_CorrectAns1_Set2.visible = false
	%L1_Correct_Opt1_Label_Set2.visible = false

func _on_next_btn_2_set_2_pressed() -> void:
	%L1_Question_Set2.visible = true
	%L1_Correct_Ans2_Result_Set2.visible = false
	%L1_CorrectAns2_Set2.visible = false
	%L1_Correct_Opt2_Label_Set2.visible = false
