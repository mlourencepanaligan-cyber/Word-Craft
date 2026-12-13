extends Control

# Utility function to show only the target node and hide all others
func show_only(target: Control) -> void:
	for child in get_children():
		if child is Control:
			child.visible = (child == target)

	# ✅ Bring target to front like a popup
	if target:
		target.raise()  # moves it to the top visually
		target.z_index = 100  # ensures it's rendered above others

# ---------------------------------------------------------------
# 🔹 SECTION 1 BUTTONS
# ---------------------------------------------------------------
func _on_collection_view_btn_s_1_pressed() -> void:
	show_only(%MenuTable_S1)

func _on_regular_btn_pressed() -> void:
	await get_tree().process_frame
	%RegularTable.refresh_collection()
	show_only(%RegularTable)


func _on_irreg_btn_pressed() -> void:
	await get_tree().process_frame
	%RegularTable.refresh_collection()
	show_only(%IrregularTable)
	
func _on_back_table_btn_1_pressed() -> void:
	show_only(%MenuTable_S1)

func _on_back_table_btn_2_pressed() -> void:
	show_only(%MenuTable_S1)

# ---------------------------------------------------------------
# 🔹 SECTION 2 BUTTONS
# ---------------------------------------------------------------
func _on_collection_view_btn_s_2_pressed() -> void:
	await get_tree().process_frame
	%AffixTable.refresh_collection()
	show_only(%AffixTable)

func _on_collected_affix_btn_pressed() -> void:
	show_only(%S2_Table_1)

func _on_created_new_word_btn_pressed() -> void:
	show_only(%S2_Table_2)

func _on_back_table_btn_3_pressed() -> void:
	show_only(%MenuTable_S2)

func _on_back_table_btn_4_pressed() -> void:
	show_only(%MenuTable_S2)

# ---------------------------------------------------------------
# 🔹 SECTION 3 BUTTONS
# ---------------------------------------------------------------
func _on_collection_view_btn_s_3_pressed() -> void:
	show_only(%MenuTable_S3)

func _on_synonyms_btn_pressed() -> void:
	await get_tree().process_frame
	%SynonymsTable.refresh_collection()
	show_only(%SynonymsTable)

func _on_antonyms_btn_pressed() -> void:
	await get_tree().process_frame
	%SynonymsTable.refresh_collection()
	show_only(%AntonymsTable)

func _on_back_table_btn_5_pressed() -> void:
	show_only(%MenuTable_S3)

func _on_back_table_btn_6_pressed() -> void:
	show_only(%MenuTable_S3)

# ---------------------------------------------------------------
# 🔹 MAIN BACK BUTTON
# ---------------------------------------------------------------
func _on_back_btn_pressed() -> void:
	show_only(%Collection_Menu)

func _on_exit_collection_btn_pressed() -> void:
	%Collection.visible = false
	%Start_Game.visible = true
