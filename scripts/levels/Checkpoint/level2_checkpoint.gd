extends Area3D

@onready var spawn_position = %Stage1_Level3_Spawn



func _on_body_entered(body):
	if body.is_in_group("Player"):
		body.global_position = spawn_position.global_position
		%Timer_Panel.visible = true
		
		# Check which set has collected words
		if has_set1_words():
			%s1_answered_inv_panel_set1.visible = true
			%s1_answered_inv_panel_set2.visible = false
			%s1_collected_inv_panel_set1.visible = false
		elif has_set2_words():
			%s1_answered_inv_panel_set2.visible = true
			%s1_answered_inv_panel_set1.visible = false
			%s1_collected_inv_panel_set2.visible = false

func _ready():
	%s1_level2_checkpoint.monitoring = false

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
