extends Control


func _on_craft_btn_5_pressed() -> void:
	%L5_RootWord.visible = !%L5_RootWord.visible
	%craftBtn5.visible = !%craftBtn5.visible 

	await get_tree().create_timer(5.0).timeout
	%toQ1Btn5.visible = true


func _on_to_q_1_btn_5_pressed() -> void:
	%L5_Question.visible = !%L5_Question.visible
	%L5_RootWord.visible = false
