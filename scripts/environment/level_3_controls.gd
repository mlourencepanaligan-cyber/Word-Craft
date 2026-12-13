extends Control

func _on_craft_btn_1_pressed() -> void:
	%L1_RootWord.visible = true
	%craftBtn1.visible = false


func _on_craft_btn_2_pressed() -> void:
	%L2_RootWord.visible = true
	%craftBtn2.visible = false


func _on_craft_btn_3_pressed() -> void:
	%L3_RootWord.visible = true
	%craftBtn3.visible = false


func _on_craft_btn_4_pressed() -> void:
	%L4_RootWord.visible = true
	%craftBtn4.visible = false


func _on_craft_btn_5_pressed() -> void:
	%L5_RootWord.visible = true
	%craftBtn5.visible = false


func _on_set_2_craft_btn_1_pressed() -> void:
	%L1_RootWord_Set2.visible = !%L1_RootWord_Set2.visible
	%Set2_craftBtn1.visible = !%Set2_craftBtn1.visible 
	%toQ1Btn_Set2.visible = true


func _on_set_2_craft_btn_2_pressed() -> void:
	pass # Replace with function body.


func _on_set_2_craft_btn_3_pressed() -> void:
	pass # Replace with function body.


func _on_set_2_craft_btn_4_pressed() -> void:
	pass # Replace with function body.


func _on_set_2_craft_btn_5_pressed() -> void:
	pass # Replace with function body.
