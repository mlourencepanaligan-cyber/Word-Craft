extends Control

@onready var popup_manager = get_node("%Popups")

func _ready():
	# Connect to popup visibility changes
	popup_manager.visibility_changed.connect(_on_popup_visibility_changed)

	# 🔹 Restore Set1 Words
	for i in range(1, 21):
		var item_id = "set1_word_" + str(i)
		if GameSaveManager.is_item_collected(item_id):
			var blank = get_node_or_null("%set1_inv_word_blank" + str(i))
			var btn = get_node_or_null("%set1_inv_word" + str(i))
			if blank: blank.visible = false
			if btn: btn.visible = true

	# 🔹 Restore Set2 Words
	for i in range(1, 21):
		var item_id = "set2_word_" + str(i)
		if GameSaveManager.is_item_collected(item_id):
			var blank = get_node_or_null("%set2_inv_word_blank" + str(i))
			var btn = get_node_or_null("%set2_inv_word" + str(i))
			if blank: blank.visible = false
			if btn: btn.visible = true

	# 🔹 Restore Set1 Affixes
	for i in range(1, 21):
		var item_id = "set1_affix_" + str(i)
		if GameSaveManager.is_item_collected(item_id):
			var blank = get_node_or_null("%set1_inv_affix_blank" + str(i))
			var btn = get_node_or_null("%set1_inv_affix" + str(i))
			if blank: blank.visible = false
			if btn: btn.visible = true

	# 🔹 Restore Set2 Affixes
	for i in range(1, 21):
		var item_id = "set2_affix_" + str(i)
		if GameSaveManager.is_item_collected(item_id):
			var blank = get_node_or_null("%set2_inv_affix_blank" + str(i))
			var btn = get_node_or_null("%set2_inv_affix" + str(i))
			if blank: blank.visible = false
			if btn: btn.visible = true

	# 🔹 Restore Set1 Keys
	for i in range(1, 21):
		var item_id = "set1_key_" + str(i)
		if GameSaveManager.is_item_collected(item_id):
			var blank = get_node_or_null("%set1_inv_key_blank" + str(i))
			var btn = get_node_or_null("%set1_inv_key" + str(i))
			if blank: blank.visible = false
			if btn: btn.visible = true


# === NEW FUNCTION ===
func _on_popup_visibility_changed():
	var disable = popup_manager.visible

	# Disable/enable Set1 Words
	for i in range(1, 21):
		var btn1 = get_node_or_null("%set1_inv_word" + str(i))
		if btn1: btn1.disabled = disable
		var btn2 = get_node_or_null("%set2_inv_word" + str(i))
		if btn2: btn2.disabled = disable
		var aff1 = get_node_or_null("%set1_inv_affix" + str(i))
		if aff1: aff1.disabled = disable
		var aff2 = get_node_or_null("%set2_inv_affix" + str(i))
		if aff2: aff2.disabled = disable
		var key1 = get_node_or_null("%set1_inv_key" + str(i))
		if key1: key1.disabled = disable


# === YOUR EXISTING FUNCTIONS ===
func _on_set_1_inv_word_1_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(1)

func _on_set_1_inv_word_2_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(2)

func _on_set_1_inv_word_3_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(3)

func _on_set_1_inv_word_4_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(4)

func _on_set_1_inv_word_5_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(5)

func _on_set_1_inv_word_6_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(6)

func _on_set_1_inv_word_7_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(7)

func _on_set_1_inv_word_8_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(8)

func _on_set_1_inv_word_9_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(9)

func _on_set_1_inv_word_10_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(10)

func _on_set_1_inv_word_11_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(11)

func _on_set_1_inv_word_12_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(12)

func _on_set_1_inv_word_13_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(13)

func _on_set_1_inv_word_14_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(14)

func _on_set_1_inv_word_15_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(15)

func _on_set_1_inv_word_16_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(16)

func _on_set_1_inv_word_17_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(17)

func _on_set_1_inv_word_18_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(18)

func _on_set_1_inv_word_19_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(19)

func _on_set_1_inv_word_20_pressed() -> void:
	popup_manager.ShowSet1_Word_Inv(20)


#SET2
func _on_set_2_inv_word_1_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(1)

func _on_set_2_inv_word_2_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(2)

func _on_set_2_inv_word_3_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(3)

func _on_set_2_inv_word_4_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(4)

func _on_set_2_inv_word_5_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(5)

func _on_set_2_inv_word_6_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(6)

func _on_set_2_inv_word_7_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(7)

func _on_set_2_inv_word_8_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(8)

func _on_set_2_inv_word_9_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(9)

func _on_set_2_inv_word_10_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(10)

func _on_set_2_inv_word_11_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(11)

func _on_set_2_inv_word_12_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(12)

func _on_set_2_inv_word_13_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(13)

func _on_set_2_inv_word_14_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(14)

func _on_set_2_inv_word_15_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(15)

func _on_set_2_inv_word_16_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(16)

func _on_set_2_inv_word_17_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(17)

func _on_set_2_inv_word_18_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(18)

func _on_set_2_inv_word_19_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(19)

func _on_set_2_inv_word_20_pressed() -> void:
	popup_manager.ShowSet2_Word_Inv(20)


func _on_set_1_inv_affix_1_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(1)

func _on_set_1_inv_affix_2_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(2)

func _on_set_1_inv_affix_3_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(3)

func _on_set_1_inv_affix_4_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(4)

func _on_set_1_inv_affix_5_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(5)

func _on_set_1_inv_affix_6_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(6)

func _on_set_1_inv_affix_7_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(7)

func _on_set_1_inv_affix_8_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(8)

func _on_set_1_inv_affix_9_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(9)

func _on_set_1_inv_affix_10_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(10)

func _on_set_1_inv_affix_11_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(11)

func _on_set_1_inv_affix_12_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(12)

func _on_set_1_inv_affix_13_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(13)

func _on_set_1_inv_affix_14_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(14)

func _on_set_1_inv_affix_15_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(15)

func _on_set_1_inv_affix_16_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(16)

func _on_set_1_inv_affix_17_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(17)

func _on_set_1_inv_affix_18_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(18)

func _on_set_1_inv_affix_19_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(19)

func _on_set_1_inv_affix_20_pressed() -> void:
	popup_manager.ShowSet1_Affix_Inv(20)

# … (keep all your other _on_set_* functions the same as before) …

# Exit Inventory
func _on_exit_inv_btn_pressed() -> void:
	%InventoryPanel.visible = false
	for i in range(1, 21): 
		popup_manager.HideSet1_Word_Inv(i)
		popup_manager.HideSet2_Word_Inv(i)
		popup_manager.HideSet1_Affix_Inv(i)
		popup_manager.HideSet2_Affix_Inv(i)
