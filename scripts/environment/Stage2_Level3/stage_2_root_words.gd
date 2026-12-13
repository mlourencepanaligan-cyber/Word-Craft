extends Control


func _on_craft_btn_pressed() -> void:
	%craftBtn.visible = !%craftBtn.visible 
	%L1_RootWord1.visible = !%L1_RootWord1.visible

	await get_tree().create_timer(5.0).timeout
	%toQ1Btn.visible = true



func _on_to_q_1_btn_pressed() -> void:
	%L1_Question1.visible = !%L1_Question1.visible
	%L1_RootWord1.visible = false
