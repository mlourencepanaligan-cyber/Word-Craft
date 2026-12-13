extends Control

func _on_exit_btn_pressed() -> void:
	for i in range(1, 21): 
		get_node("%set1_level3_affix_inv" + str(i)).visible = false
