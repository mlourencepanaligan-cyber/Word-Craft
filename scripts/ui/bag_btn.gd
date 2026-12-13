extends TouchScreenButton

func _on_pressed() -> void:
	%InventoryPanel.visible = !%InventoryPanel.visible
	for i in range(1, 22):
		Popups.call("HideSet1_Word_Inv" + str(i))
		Popups.call("HideSet2_Word_Inv" + str(i))
		Popups.call("HideSet1_Affix_Inv" + str(i))
		Popups.call("HideSet2_Affix_Inv" + str(i))
		Popups.call("HideSet1_Key_Inv" + str(i))
		Popups.call("HideSet2_Key_Inv" + str(i))
		
		get_node("%set1_level3_affix_inv" + str(i)).visible = false
