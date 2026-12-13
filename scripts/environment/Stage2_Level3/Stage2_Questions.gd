extends Control

@export var target_enemy: CharacterBody3D
@export var enemy_group_name: String = "enemies"

# Layer references - add these as node references in the inspector
@onready var layers = {
	1: {
		"root": %L1_RootWord_Set1,
		"question": %L1_Question_Set1,
		"craft_btn": %craftBtn1,
		"to_q_btn": %toQ1Btn_Set1,
	},
	2: {
		"root": %L2_RootWord,
		"question": %L2_Question,
		"craft_btn": %craftBtn2,
		"to_q_btn": %toQ1Btn2,
	},
	3: {
		"root": %L3_RootWord,
		"question": %L3_Question,
		"craft_btn": %craftBtn3,
		"to_q_btn": %toQ1Btn3,
	},
	4: {
		"root": %L4_RootWord,
		"question": %L4_Question,
		"craft_btn": %craftBtn4,
		"to_q_btn": %toQ1Btn4,
	},
	5: {
		"root": %L5_RootWord,
		"question": %L5_Question,
		"craft_btn": %craftBtn5,
		"to_q_btn": %toQ1Btn5,
	}
}

func _ready():
	# Connect all signals dynamically
	for layer_num in layers.keys():
		connect_layer_signals(layer_num)
		initialize_layer_visibility(layer_num)

func initialize_layer_visibility(layer: int):
	"""Hide all results, labels, and answers on start"""
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	
	# Hide all option labels
	for i in range(1, 3):
		var correct_label = get_node_or_null("%%%s_Correct_Opt%d_Label%s" % [prefix, i, suffix])
		var wrong_label = get_node_or_null("%%%s_Wrong_Opt%d_Label%s" % [prefix, i, suffix])
		if correct_label:
			correct_label.visible = false
		if wrong_label:
			wrong_label.visible = false
	
	# Hide all answer panels
	for i in range(1, 3):
		var correct_ans = get_node_or_null("%%%s_CorrectAns%d%s" % [prefix, i, suffix])
		var wrong_ans = get_node_or_null("%%%s_WrongAns%d%s" % [prefix, i, suffix])
		if correct_ans:
			correct_ans.visible = false
		if wrong_ans:
			wrong_ans.visible = false
	
	# Hide all result panels
	for i in range(1, 3):
		var correct_result = get_node_or_null("%%%s_Correct_Ans%d_Result%s" % [prefix, i, suffix])
		var wrong_result = get_node_or_null("%%%s_Wrong_Ans%d_Result%s" % [prefix, i, suffix])
		if correct_result:
			correct_result.visible = false
		if wrong_result:
			wrong_result.visible = false
	
	# Hide all next buttons
	for i in range(1, 3):
		var next_btn = get_node_or_null("%%%s_nextBtn%d%s" % [prefix, i, suffix])
		if next_btn:
			next_btn.visible = false

func connect_layer_signals(layer: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	
	# Connect craft button
	var craft_btn = get_node_or_null("%%craftBtn%d" % layer)
	if craft_btn:
		craft_btn.pressed.connect(_on_craft_btn_pressed.bind(layer))
	
	# Connect to question button
	var to_q_btn = get_node_or_null("%%toQ1Btn%d" % layer if layer > 1 else "%toQ1Btn_Set1")
	if to_q_btn:
		to_q_btn.pressed.connect(_on_to_question_btn_pressed.bind(layer))
	
	# Connect option buttons
	for i in range(1, 3):
		var correct_opt = get_node_or_null("%%%s_Correct_Opt%d" % [prefix, i] if layer > 1 else "%L1_Correct_Opt%d_Set1" % i)
		if correct_opt:
			correct_opt.pressed.connect(_on_correct_opt_pressed.bind(layer, i))
		
		var wrong_opt = get_node_or_null("%%%s_Wrong_Opt%d" % [prefix, i] if layer > 1 else "%L1_Wrong_Opt%d_Set1" % i)
		if wrong_opt:
			wrong_opt.pressed.connect(_on_wrong_opt_pressed.bind(layer, i))
	
	# Connect answer buttons
	for i in range(1, 3):
		var correct_ans = get_node_or_null("%%%s_CorrectAns%d" % [prefix, i] if layer > 1 else "%L1_CorrectAns%d_Set1" % i)
		if correct_ans:
			correct_ans.pressed.connect(_on_correct_ans_pressed.bind(layer, i))
		
		var wrong_ans = get_node_or_null("%%%s_WrongAns%d" % [prefix, i] if layer > 1 else "%L1_WrongAns%d_Set1" % i)
		if wrong_ans:
			wrong_ans.pressed.connect(_on_wrong_ans_pressed.bind(layer, i))
	
	# Connect next buttons
	for i in range(1, 3):
		var next_btn = get_node_or_null("%%%s_nextBtn%d" % [prefix, i] if layer > 1 else "%nextBtn%d_Set1" % i)
		if next_btn:
			next_btn.pressed.connect(_on_next_btn_pressed.bind(layer, i))

# Craft button handler
func _on_craft_btn_pressed(layer: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var root = get_node_or_null("%%%s_RootWord" % prefix if layer > 1 else "%L1_RootWord_Set1")
	var craft_btn = get_node_or_null("%%craftBtn%d" % layer)
	
	if root:
		root.visible = !root.visible
	if craft_btn:
		craft_btn.visible = !craft_btn.visible
	
	await get_tree().create_timer(5.0).timeout
	
	var to_q_btn = get_node_or_null("%%toQ1Btn%d" % layer if layer > 1 else "%toQ1Btn_Set1")
	if to_q_btn:
		to_q_btn.visible = true

# To Question button handler
func _on_to_question_btn_pressed(layer: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	var question = get_node_or_null("%%%s_Question%s" % [prefix, suffix])
	var root = get_node_or_null("%%%s_RootWord" % prefix if layer > 1 else "%L1_RootWord_Set1")
	
	# Show question and hide root
	if question:
		question.visible = true
	if root:
		root.visible = false
	
	# IMPORTANT: Hide all results, labels, and answer panels when showing question
	for i in range(1, 3):
		var correct_label = get_node_or_null("%%%s_Correct_Opt%d_Label%s" % [prefix, i, suffix])
		var wrong_label = get_node_or_null("%%%s_Wrong_Opt%d_Label%s" % [prefix, i, suffix])
		var correct_ans = get_node_or_null("%%%s_CorrectAns%d%s" % [prefix, i, suffix])
		var wrong_ans = get_node_or_null("%%%s_WrongAns%d%s" % [prefix, i, suffix])
		var correct_result = get_node_or_null("%%%s_Correct_Ans%d_Result%s" % [prefix, i, suffix])
		var wrong_result = get_node_or_null("%%%s_Wrong_Ans%d_Result%s" % [prefix, i, suffix])
		var next_btn = get_node_or_null("%%%s_nextBtn%d%s" % [prefix, i, suffix])
		
		if correct_label:
			correct_label.visible = false
		if wrong_label:
			wrong_label.visible = false
		if correct_ans:
			correct_ans.visible = false
		if wrong_ans:
			wrong_ans.visible = false
		if correct_result:
			correct_result.visible = false
		if wrong_result:
			wrong_result.visible = false
		if next_btn:
			next_btn.visible = false

# Correct option pressed
func _on_correct_opt_pressed(layer: int, option: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	
	# Hide all labels
	for i in range(1, 3):
		var correct_label = get_node_or_null("%%%s_Correct_Opt%d_Label%s" % [prefix, i, suffix])
		var wrong_label = get_node_or_null("%%%s_Wrong_Opt%d_Label%s" % [prefix, i, suffix])
		if correct_label:
			correct_label.visible = (i == option)
		if wrong_label:
			wrong_label.visible = false
	
	# Show only the selected correct answer, hide all others
	for i in range(1, 3):
		var correct_ans = get_node_or_null("%%%s_CorrectAns%d%s" % [prefix, i, suffix])
		var wrong_ans = get_node_or_null("%%%s_WrongAns%d%s" % [prefix, i, suffix])
		if correct_ans:
			correct_ans.visible = (i == option)
		if wrong_ans:
			wrong_ans.visible = false

# Wrong option pressed
func _on_wrong_opt_pressed(layer: int, option: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	
	# Hide all labels
	for i in range(1, 3):
		var correct_label = get_node_or_null("%%%s_Correct_Opt%d_Label%s" % [prefix, i, suffix])
		var wrong_label = get_node_or_null("%%%s_Wrong_Opt%d_Label%s" % [prefix, i, suffix])
		if correct_label:
			correct_label.visible = false
		if wrong_label:
			wrong_label.visible = (i == option)
	
	# Show only the selected wrong answer, hide all others
	for i in range(1, 3):
		var correct_ans = get_node_or_null("%%%s_CorrectAns%d%s" % [prefix, i, suffix])
		var wrong_ans = get_node_or_null("%%%s_WrongAns%d%s" % [prefix, i, suffix])
		if correct_ans:
			correct_ans.visible = false
		if wrong_ans:
			wrong_ans.visible = (i == option)

# Correct answer pressed
func _on_correct_ans_pressed(layer: int, answer: int):
	GameManager.add_s2_questionPoints()
	GameManager.add_s2_noCorrectAns()
	
	# Calculate inventory slot number
	var slot_num = (layer - 1) * 2 + answer
	var blank_inv = get_node_or_null("%%set1_answered_inv_affix_blank%d" % slot_num)
	var filled_inv = get_node_or_null("%%set1_answered_inv_affix%d" % slot_num)
	
	if blank_inv:
		blank_inv.visible = false
	if filled_inv:
		filled_inv.visible = true
	
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	
	var question = get_node_or_null("%%%s_Question%s" % [prefix, suffix])
	var correct_opt = get_node_or_null("%%%s_Correct_Opt%d%s" % [prefix, answer, suffix])
	var result = get_node_or_null("%%%s_Correct_Ans%d_Result%s" % [prefix, answer, suffix])
	
	if question:
		question.visible = false
	if correct_opt:
		correct_opt.visible = false
	if result:
		result.visible = true
	
	await get_tree().create_timer(5.0).timeout
	
	var next_btn = get_node_or_null("%%%s_nextBtn%d%s" % [prefix, answer, suffix])
	if next_btn:
		next_btn.visible = true

# Wrong answer pressed
func _on_wrong_ans_pressed(layer: int, answer: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	
	var question = get_node_or_null("%%%s_Question%s" % [prefix, suffix])
	var result = get_node_or_null("%%%s_Wrong_Ans%d_Result%s" % [prefix, answer, suffix])
	var wrong_label = get_node_or_null("%%%s_Wrong_Opt%d_Label%s" % [prefix, answer, suffix])
	
	if question:
		question.visible = false
	if result:
		result.visible = true
	if wrong_label:
		wrong_label.visible = false
	
	# Damage all players
	var players = get_all_players()
	for player in players:
		if player:
			player.currentHealth -= 1
			if player.currentHealth < 0:
				player.currentHealth = 0
			player.healthChanged.emit(player.currentHealth)
	
	check_player_health()
	
	await get_tree().create_timer(2.0).timeout
	
	if question:
		question.visible = true
	if result:
		result.visible = false
	
	var wrong_opt = get_node_or_null("%%%s_Wrong_Opt%d%s" % [prefix, answer, suffix])
	var wrong_ans = get_node_or_null("%%%s_WrongAns%d%s" % [prefix, answer, suffix])
	
	if wrong_opt:
		wrong_opt.visible = false
	if wrong_ans:
		wrong_ans.visible = false

# Next button pressed
func _on_next_btn_pressed(layer: int, button: int):
	var prefix = "L%d" % layer if layer > 1 else "L1"
	var suffix = "_Set1" if layer == 1 else ""
	
	var question = get_node_or_null("%%%s_Question%s" % [prefix, suffix])
	var result = get_node_or_null("%%%s_Correct_Ans%d_Result%s" % [prefix, button, suffix])
	var correct_ans = get_node_or_null("%%%s_CorrectAns%d%s" % [prefix, button, suffix])
	var correct_label = get_node_or_null("%%%s_Correct_Opt%d_Label%s" % [prefix, button, suffix])
	var next_btn = get_node_or_null("%%%s_nextBtn%d%s" % [prefix, button, suffix])
	
	if question:
		question.visible = true
	if result:
		result.visible = false
	if correct_ans:
		correct_ans.visible = false
	if correct_label:
		correct_label.visible = false
	if next_btn:
		next_btn.visible = false

# Helper functions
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
