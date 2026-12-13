extends Node2D

@onready var popup_manager = get_node("%Popups")

func _on_exit_inv_btn_pressed() -> void:
	for i in range(1, 21):
		popup_manager.HideSet1_Affix_Inv(i)
		popup_manager.HideSet2_Affix_Inv(i)
		Popups.HideSet1_Key_Inv(i)
		Popups.HideSet2_Key_Inv(i)
