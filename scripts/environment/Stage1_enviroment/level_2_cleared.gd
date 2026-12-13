extends BaseCheckpoint

@onready var enemy_unique_name = %s1_enemy1
@onready var popup_manager = get_node("%Popups")
@onready var timer_label := get_node("%Timer")
var popup_shown = false

func _ready():
	stage = 1
	level = 3
	super._ready()

func on_checkpoint_reached(body: Node3D):
	
	# Hide Set1 Questions 1–5
	for i in range(1, 11):
		var question = get_node_or_null("%Question" + str(i))
		if question:
			question.visible = false
	
	# Hide Set2 Questions 1–5
	for i in range(1, 11):
		var set2_question = get_node_or_null("%Set2_Question" + str(i))
		if set2_question:
			set2_question.visible = false
	
	# Reset panels
	%LabelTexture.update_label_visibility()
	
	# Reset the timer
	if timer_label and timer_label.has_method("start_timer"):
		timer_label.time_left = timer_label.countdown_seconds
		timer_label.update_label()
	
	# Activate enemy patrol
	if enemy_unique_name:
		enemy_unique_name.should_patrol = true
	
	# Show collected/answered panels
	if has_set1_words():
		%s1_answered_inv_panel_set1.visible = true
		%s1_answered_inv_panel_set2.visible = false
		%s1_collected_inv_panel_set1.visible = false
	elif has_set2_words():
		%s1_answered_inv_panel_set2.visible = true
		%s1_answered_inv_panel_set1.visible = false
		%s1_collected_inv_panel_set2.visible = false
		
		var timer_label = get_tree().get_first_node_in_group("TimerLabel")
		if timer_label and timer_label.has_method("refresh_spawn_on_timer_end"):
			timer_label.refresh_spawn_on_timer_end()

func has_set1_words() -> bool:
	for i in range(1, 21):
		var word = get_node_or_null("%set1_inv_word" + str(i))
		if word and word.visible:
			return true
	return false

func has_set2_words() -> bool:
	for i in range(1, 21):
		var word = get_node_or_null("%set2_inv_word" + str(i))
		if word and word.visible:
			return true
	return false
