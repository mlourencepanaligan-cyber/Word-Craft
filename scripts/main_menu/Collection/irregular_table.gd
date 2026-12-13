extends Control

# ----------------------------------------------------------------
# 🔹 IRREGULAR VERBS TABLE (10 rows)
# ----------------------------------------------------------------
@onready var table_labels = {
	1: {"past": %Table2_Past_Row1, "present": %Table2_Present_Row1, "future": %Table2_Future_Row1},
	2: {"past": %Table2_Past_Row2, "present": %Table2_Present_Row2, "future": %Table2_Future_Row2},
	3: {"past": %Table2_Past_Row3, "present": %Table2_Present_Row3, "future": %Table2_Future_Row3},
	4: {"past": %Table2_Past_Row4, "present": %Table2_Present_Row4, "future": %Table2_Future_Row4},
	5: {"past": %Table2_Past_Row5, "present": %Table2_Present_Row5, "future": %Table2_Future_Row5},
	6: {"past": %Table2_Past_Row6, "present": %Table2_Present_Row6, "future": %Table2_Future_Row6},
	7: {"past": %Table2_Past_Row7, "present": %Table2_Present_Row7, "future": %Table2_Future_Row7},
	8: {"past": %Table2_Past_Row8, "present": %Table2_Present_Row8, "future": %Table2_Future_Row8},
	9: {"past": %Table2_Past_Row9, "present": %Table2_Present_Row9, "future": %Table2_Future_Row9},
	10: {"past": %Table2_Past_Row10, "present": %Table2_Present_Row10, "future": %Table2_Future_Row10}
}

var row_index := 1

func _ready():
	refresh_table()

# ----------------------------------------------------------------
# 🔹 CLEAR ALL LABELS
# ----------------------------------------------------------------
func clear_labels():
	for row in table_labels.values():
		row["past"].text = ""
		row["present"].text = ""
		row["future"].text = ""

# ----------------------------------------------------------------
# 🔹 LOAD IRREGULAR WORDS FROM BOTH SETS
# ----------------------------------------------------------------
func load_irregular_words():
	if not GameSaveManager or not GameSaveManager.has_loaded_slot():
		return

	row_index = 1
	var collected_items = GameSaveManager.game_data.get("collected_items", {})
	var collected_words = []

	for item_id in collected_items.keys():
		if item_id.begins_with("set1_word_") or item_id.begins_with("set2_word_"):
			var word_number = int(item_id.substr(10))
			collected_words.append({"id": item_id, "num": word_number})

	collected_words.sort_custom(func(a, b): return a["num"] < b["num"])

	for entry in collected_words:
		if row_index > 10:
			push_warning("Irregular table full.")
			return
		add_word(entry["id"], entry["num"])

# ----------------------------------------------------------------
# 🔹 ADD WORD IF IRREGULAR
# ----------------------------------------------------------------
func add_word(item_id: String, word_number: int):
	var set_ref
	if item_id.begins_with("set1_"):
		set_ref = WordData.SET1_WORDS
	else:
		set_ref = WordData.SET2_WORDS

	if not set_ref.has(word_number):
		return

	var data = set_ref[word_number]
	if data.get("type", "regular") != "regular":
		return

	var row = table_labels[row_index]
	row["past"].text = data.get("past", "")
	row["present"].text = data.get("present", "")
	row["future"].text = data.get("future", "")
	row_index += 1
	update_table_filled()



func refresh_table():
	clear_labels()
	load_irregular_words()

signal table_filled_changed(filled_rows: int)

func update_table_filled():
	var count = 0
	for row in table_labels.values():
		if row["past"].text != "" or row["present"].text != "" or row["future"].text != "":
			count += 1
	emit_signal("table_filled_changed", count)
