extends Control

@export var target_enemy: CharacterBody3D
@export var enemy_group_name: String = "enemies"

func get_all_players() -> Array:
	return get_tree().get_nodes_in_group("Player")

func check_player_health():
	var players = get_all_players()
	for player in players:
		if player and player.currentHealth <= 0:
			if player.has_method("hide_game_over_panel"):
				player.hide_game_over_panel()
			
			if player.has_method("show_game_over_panel"):
				player.show_game_over_panel()
			
			await get_tree().create_timer(2.5).timeout
			if player.has_method("gameOver"):
				player.gameOver()

func kill_enemy():
	await get_tree().create_timer(5.0).timeout
	
	var players = get_all_players()
	for player in players:
		if player and player.has_method("get") and "animation" in player:
			var player_animation = player.animation
			if player_animation and player_animation.has_animation("Cheer"):
				player_animation.play("Cheer")
	
	if target_enemy and target_enemy.has_method("die"):
		target_enemy.die()
		return

func _on_back_btn_pressed() -> void:
	%L5_Question1.visible = !%L5_Question1.visible
	%L5_RootWord1.visible = !%L5_RootWord1.visible

func _on_l_5_correct_opt_1_pressed() -> void:
	%L5_Correct_Opt1_Label.visible = !%L5_Correct_Opt1_Label.visible
	%L5_Correct_Opt2_Label.visible = false
	%L5_Wrong_Opt1_Label.visible = false
	%L5_Wrong_Opt2_Label.visible = false
	
	%L5_CorrectAns1.visible = !%L5_CorrectAns1.visible
	%L5_CorrectAns2.visible = false
	%L5_WrongAns1.visible = false
	%L5_WrongAns2.visible = false

func _on_l_5_correct_opt_2_pressed() -> void:
	%L5_Correct_Opt1_Label.visible = false
	%L5_Correct_Opt2_Label.visible = !%L5_Correct_Opt2_Label.visible
	%L5_Wrong_Opt1_Label.visible = false
	%L5_Wrong_Opt2_Label.visible = false
	
	%L5_CorrectAns1.visible = false
	%L5_CorrectAns2.visible = !%L5_CorrectAns2.visible
	%L5_WrongAns1.visible = false
	%L5_WrongAns2.visible = false

func _on_l_5_wrong_opt_1_pressed() -> void:
	%L5_Correct_Opt1_Label.visible = false
	%L5_Correct_Opt2_Label.visible = false
	%L5_Wrong_Opt1_Label.visible = !%L5_Wrong_Opt1_Label.visible
	%L5_Wrong_Opt2_Label.visible = false
	
	%L5_WrongAns1.visible = !%L5_WrongAns1.visible
	%L5_WrongAns2.visible = false
	%L5_CorrectAns1.visible = false
	%L5_CorrectAns2.visible = false

func _on_l_5_wrong_opt_2_pressed() -> void:
	%L5_Correct_Opt1_Label.visible = false
	%L5_Correct_Opt2_Label.visible = false
	%L5_Wrong_Opt1_Label.visible = false
	%L5_Wrong_Opt2_Label.visible = !%L5_Wrong_Opt2_Label.visible
	
	%L5_WrongAns1.visible = false
	%L5_WrongAns2.visible = !%L5_WrongAns2.visible
	%L5_CorrectAns1.visible = false
	%L5_CorrectAns2.visible = false

func _on_l_5_correct_ans_1_pressed() -> void:
	GameManager.add_s2_questionPoints()
	GameManager.add_s2_noCorrectAns()
	
	%set1_answered_inv_affix_blank9.visible = false
	%set1_answered_inv_affix9.visible = true
	
	%L5_Question.visible = false
	%L5_Correct_Opt1.visible = false
	%L5_Correct_Ans1_Result.visible = true
	await get_tree().create_timer(5.0).timeout
	%L5_nextBtn1.visible = true

func _on_l_5_correct_ans_2_pressed() -> void:
	GameManager.add_s2_questionPoints()
	GameManager.add_s2_noCorrectAns()
	
	%set1_answered_inv_affix_blank10.visible = false
	%set1_answered_inv_affix10.visible = true
	
	%L5_Question.visible = false
	%L5_Correct_Opt2.visible = false
	%L5_Correct_Ans2_Result.visible = true
	await get_tree().create_timer(5.0).timeout
	%L5_nextBtn2.visible = true

func _on_l_5_wrong_ans_1_pressed() -> void:
	%L5_Question.visible = false
	%L5_Wrong_Ans1_Result.visible = true
	%L5_Wrong_Opt1_Label.visible = false
	
	var players = get_all_players()
	for player in players:
		if player:
			player.currentHealth -= 1
			if player.currentHealth < 0:
				player.currentHealth = 0
			player.healthChanged.emit(player.currentHealth)
	
	check_player_health()
	
	await get_tree().create_timer(2.0).timeout
	%L5_Question.visible = true
	%L5_Wrong_Ans1_Result.visible = false
	%L5_Wrong_Opt1.visible = false
	%L5_WrongAns1.visible = false

func _on_l_5_wrong_ans_2_pressed() -> void:
	%L5_Question.visible = false
	%L5_Wrong_Ans2_Result.visible = true
	%L5_Wrong_Opt2_Label.visible = false
	
	var players = get_all_players()
	for player in players:
		if player:
			player.currentHealth -= 1
			if player.currentHealth < 0:
				player.currentHealth = 0
			player.healthChanged.emit(player.currentHealth)
	
	check_player_health()
	
	await get_tree().create_timer(2.0).timeout
	%L5_Question.visible = true
	%L5_Wrong_Ans2_Result.visible = false
	%L5_Wrong_Opt2.visible = false
	%L5_WrongAns2.visible = false

func _on_next_btn_1_pressed() -> void:
	%L5_Question.visible = true
	%L5_Correct_Ans1_Result.visible = false
	%L5_CorrectAns1.visible = false
	%L5_Correct_Opt1_Label.visible = false

func _on_l_5_next_btn_2_pressed() -> void:
	%L5_Question.visible = true
	%L5_Correct_Ans2_Result.visible = false
	%L5_CorrectAns2.visible = false
	%L5_Correct_Opt2_Label.visible = false
