extends Control

func _on_to_q_1_btn_pressed() -> void:
	%L1_Question.visible = !%L1_Question.visible
	%L1_RootWord.visible = false

func _on_craft_btn_1_pressed() -> void:
	%L1_RootWord.visible = !%L1_RootWord.visible
	%craftBtn1.visible = !%craftBtn1.visible 

	%toQ1Btn.visible = true
