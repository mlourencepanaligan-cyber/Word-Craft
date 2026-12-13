extends TouchScreenButton

func _on_pressed() -> void:
	%set2_affix_craft_P1_L1.visible = true
	%set2_craftBtn1.visible = false
	await get_tree().create_timer(5.0).timeout
	$"../../Set2_Affix_Question/Layer1/set2_affix_craft_P1_L1/toQ1Btn".visible = true
