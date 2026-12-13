extends Control

# Table 1 - Regular Verbs (10 rows)
@onready var table1_labels = {
	1: {"past": %s1_Table1_Past_Row1, "present": %s1_Table1_Present_Row1, "future": %s1_Table1_Future_Row1},
	2: {"past": %s1_Table1_Past_Row2, "present": %s1_Table1_Present_Row2, "future": %s1_Table1_Future_Row2},
	3: {"past": %s1_Table1_Past_Row3, "present": %s1_Table1_Present_Row3, "future": %s1_Table1_Future_Row3},
	4: {"past": %s1_Table1_Past_Row4, "present": %s1_Table1_Present_Row4, "future": %s1_Table1_Future_Row4},
	5: {"past": %s1_Table1_Past_Row5, "present": %s1_Table1_Present_Row5, "future": %s1_Table1_Future_Row5},
	6: {"past": %s1_Table1_Past_Row6, "present": %s1_Table1_Present_Row6, "future": %s1_Table1_Future_Row6},
	7: {"past": %s1_Table1_Past_Row7, "present": %s1_Table1_Present_Row7, "future": %s1_Table1_Future_Row7},
	8: {"past": %s1_Table1_Past_Row8, "present": %s1_Table1_Present_Row8, "future": %s1_Table1_Future_Row8},
	9: {"past": %s1_Table1_Past_Row9, "present": %s1_Table1_Present_Row9, "future": %s1_Table1_Future_Row9},
	10: {"past": %s1_Table1_Past_Row10, "present": %s1_Table1_Present_Row10, "future": %s1_Table1_Future_Row10}
}

# Table 2 - Irregular Verbs (10 rows)
@onready var table2_labels = {
	1: {"past": %s1_Table2_Past_Row1, "present": %s1_Table2_Present_Row1, "future": %s1_Table2_Future_Row1},
	2: {"past": %s1_Table2_Past_Row2, "present": %s1_Table2_Present_Row2, "future": %s1_Table2_Future_Row2},
	3: {"past": %s1_Table2_Past_Row3, "present": %s1_Table2_Present_Row3, "future": %s1_Table2_Future_Row3},
	4: {"past": %s1_Table2_Past_Row4, "present": %s1_Table2_Present_Row4, "future": %s1_Table2_Future_Row4},
	5: {"past": %s1_Table2_Past_Row5, "present": %s1_Table2_Present_Row5, "future": %s1_Table2_Future_Row5},
	6: {"past": %s1_Table2_Past_Row6, "present": %s1_Table2_Present_Row6, "future": %s1_Table2_Future_Row6},
	7: {"past": %s1_Table2_Past_Row7, "present": %s1_Table2_Present_Row7, "future": %s1_Table2_Future_Row7},
	8: {"past": %s1_Table2_Past_Row8, "present": %s1_Table2_Present_Row8, "future": %s1_Table2_Future_Row8},
	9: {"past": %s1_Table2_Past_Row9, "present": %s1_Table2_Present_Row9, "future": %s1_Table2_Future_Row9},
	10: {"past": %s1_Table2_Past_Row10, "present": %s1_Table2_Present_Row10, "future": %s1_Table2_Future_Row10}
}

# Track current row indices for each table
var regular_row_index := 1
var irregular_row_index := 1

func _ready():
	clear_all_labels()
	load_collected_words()
	apply_label_alignment()

func clear_all_labels():
	for row in table1_labels.values():
		row["past"].text = ""
		row["present"].text = ""
		row["future"].text = ""
	for row in table2_labels.values():
		row["past"].text = ""
		row["present"].text = ""
		row["future"].text = ""

func load_collected_words():
	if not GameSaveManager or not GameSaveManager.has_loaded_slot():
		return

	regular_row_index = 1
	irregular_row_index = 1
	var collected_items = GameSaveManager.game_data.get("collected_items", {})
	var collected_words = []

	for item_id in collected_items.keys():
		var set_ref: Dictionary
		var word_number := -1

		if item_id.begins_with("set1_word_"):
			set_ref = WordData.SET1_WORDS
			word_number = int(item_id.substr(10))
		elif item_id.begins_with("set2_word_"):
			set_ref = WordData.SET2_WORDS
			word_number = int(item_id.substr(10))
		else:
			continue

		if word_number >= 1 and set_ref.has(word_number):
			collected_words.append({"set": set_ref, "number": word_number})

	# Sort to keep consistent order
	collected_words.sort_custom(func(a, b): return a["number"] < b["number"])

	for entry in collected_words:
		add_word_to_table(entry["set"], entry["number"])

func add_word_to_table(set_ref: Dictionary, word_number: int):
	if not set_ref.has(word_number):
		push_error("Word number %d not found in set_ref" % word_number)
		return

	var word_data = set_ref[word_number]
	var word_type = word_data.get("type", "regular")

	if word_type == "regular":
		if regular_row_index > 10:
			push_warning("Regular table is full!")
			return
		var row = table1_labels[regular_row_index]
		row["past"].text = word_data.get("past", "")
		row["present"].text = word_data.get("present", "")
		row["future"].text = word_data.get("future", "")
		regular_row_index += 1
	elif word_type == "irregular":
		if irregular_row_index > 10:
			push_warning("Irregular table is full!")
			return
		var row = table2_labels[irregular_row_index]
		row["past"].text = word_data.get("past", "")
		row["present"].text = word_data.get("present", "")
		row["future"].text = word_data.get("future", "")
		irregular_row_index += 1

func refresh_collection():
	clear_all_labels()
	load_collected_words()

# 🧩 Fix column alignment for all labels
func apply_label_alignment():
	var fixed_width := 180
	for row in table1_labels.values():
		for label in row.values():
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.custom_minimum_size.x = fixed_width
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			label.clip_text = true  # prevents text from overflowing
	for row in table2_labels.values():
		for label in row.values():
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.custom_minimum_size.x = fixed_width
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			label.clip_text = true
