extends Control


func _on_craft_btn_4_pressed() -> void:
	%L4_RootWord.visible = !%L4_RootWord.visible
	%craftBtn4.visible = !%craftBtn4.visible 

	await get_tree().create_timer(5.0).timeout
	%toQ1Btn4.visible = true


func _on_to_q_1_btn_4_pressed() -> void:
	%L4_Question.visible = !%L4_Question.visible
	%L4_RootWord.visible = false
