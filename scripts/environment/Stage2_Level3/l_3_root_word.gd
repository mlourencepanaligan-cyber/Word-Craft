extends Control

func _on_craft_btn_3_pressed() -> void:
	%L3_RootWord.visible = !%L3_RootWord.visible
	%craftBtn3.visible = !%craftBtn3.visible 

	await get_tree().create_timer(5.0).timeout
	%toQ1Btn3.visible = true


func _on_to_q_1_btn_3_pressed() -> void:
	%L3_Question.visible = !%L3_Question.visible
	%L3_RootWord.visible = false
