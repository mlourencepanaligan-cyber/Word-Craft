extends Control

func _on_craft_btn_2_pressed() -> void:
	%L2_RootWord.visible = !%L2_RootWord.visible
	%craftBtn2.visible = !%craftBtn2.visible 

	await get_tree().create_timer(5.0).timeout
	%toQ1Btn2.visible = true

func _on_to_q_1_btn_2_pressed() -> void:
	%L2_Question.visible = !%L2_Question.visible
	%L2_RootWord.visible = false
