extends Node2D

@onready var popup_manager = get_node("%Popups")
func _on_set_1_word_inv_exit_pressed() -> void:
	for i in range(1, 21):
		popup_manager.HideSet1_Word_Inv(i)
		popup_manager.HideSet2_Word_Inv(i)


func _on_set_2_word_inv_exit_pressed() -> void:
	for i in range(1, 21):
		popup_manager.HideSet2_Word_Inv(i)
		popup_manager.HideSet2_Word_Inv(i)
